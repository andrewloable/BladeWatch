// Package view is the public viewer API the share page polls. It reveals nothing about the car
// (no name, no ids beyond the share's own) and answers every missing share the same way, so a
// visitor cannot learn whether an id ever existed.
package view

import (
	"database/sql"
	"net/http"
	"strconv"
	"time"

	"bladewatch/share/internal/httpx"
	"bladewatch/share/internal/ratelimit"
	"bladewatch/share/internal/share"
	"bladewatch/share/internal/store"
)

// Deps are what the handler needs.
type Deps struct {
	Store *store.Store
	Now   func() time.Time
	Limit *ratelimit.Limiter
}

// MaxPointsPerResponse caps one response: a 7-day trip at the car's track rate (5 s, 20 m) fits.
const MaxPointsPerResponse = 20_000

// Register adds GET /api/v1/view/{id} to the PUBLIC mux.
func Register(mux *http.ServeMux, d Deps) {
	mux.HandleFunc("GET /api/v1/view/{id}", d.get)
}

type point struct {
	Seq int64   `json:"seq"`
	TMs int64   `json:"tMs"`
	Lat float64 `json:"lat"`
	Lon float64 `json:"lon"`
}

type last struct {
	TMs      int64   `json:"tMs"`
	Lat      float64 `json:"lat"`
	Lon      float64 `json:"lon"`
	SpeedKmh float64 `json:"speedKmh"`
}

type response struct {
	Points        []point `json:"points"`
	Last          *last   `json:"last"`
	DistanceKm    float64 `json:"distanceKm"`
	TripStartedAt int64   `json:"tripStartedAt"`
	LastUpdateAt  int64   `json:"lastUpdateAt"`
	ServerTime    int64   `json:"serverTime"`
}

func (d Deps) get(w http.ResponseWriter, r *http.Request) {
	h := w.Header()
	h.Set("Cache-Control", "no-store")
	h.Set("X-Robots-Tag", "noindex")
	h.Set("Referrer-Policy", "no-referrer")
	if !d.Limit.Allow(httpx.ClientIP(r)) {
		httpx.Error(w, http.StatusTooManyRequests, "rate_limited")
		return
	}
	since, _ := strconv.ParseInt(r.URL.Query().Get("since"), 10, 64)
	if since < 0 {
		since = 0
	}
	now := d.Now()
	var out response
	var speed float64
	// Expired-but-not-yet-swept counts as gone: the janitor runs once a minute.
	err := d.Store.DB.QueryRowContext(r.Context(), `
		SELECT trip_started_at, last_update_at, distance_km, speed_kmh FROM shares
		WHERE id = ? AND last_update_at >= ? AND created_at >= ?`,
		r.PathValue("id"), now.Add(-share.IdleTTL).UnixMilli(), now.Add(-share.MaxAge).UnixMilli()).
		Scan(&out.TripStartedAt, &out.LastUpdateAt, &out.DistanceKm, &speed)
	if err == sql.ErrNoRows {
		httpx.Error(w, http.StatusNotFound, "not_found")
		return
	}
	if err != nil {
		httpx.Error(w, http.StatusInternalServerError, "internal")
		return
	}
	rows, err := d.Store.DB.QueryContext(r.Context(),
		`SELECT seq, t_ms, lat, lon FROM points WHERE share_id = ? AND seq > ? ORDER BY seq DESC LIMIT ?`,
		r.PathValue("id"), since, MaxPointsPerResponse)
	if err != nil {
		httpx.Error(w, http.StatusInternalServerError, "internal")
		return
	}
	defer rows.Close()
	out.Points = []point{}
	for rows.Next() {
		var p point
		if err := rows.Scan(&p.Seq, &p.TMs, &p.Lat, &p.Lon); err != nil {
			httpx.Error(w, http.StatusInternalServerError, "internal")
			return
		}
		out.Points = append(out.Points, p)
	}
	// Newest first from the query (so the cap keeps the newest); oldest first in the response.
	for i, j := 0, len(out.Points)-1; i < j; i, j = i+1, j-1 {
		out.Points[i], out.Points[j] = out.Points[j], out.Points[i]
	}
	var l last
	err = d.Store.DB.QueryRowContext(r.Context(),
		`SELECT t_ms, lat, lon FROM points WHERE share_id = ? ORDER BY seq DESC LIMIT 1`, r.PathValue("id")).
		Scan(&l.TMs, &l.Lat, &l.Lon)
	if err == nil {
		l.SpeedKmh = speed
		out.Last = &l
	}
	out.ServerTime = now.UnixMilli()
	httpx.JSON(w, http.StatusOK, out)
}
