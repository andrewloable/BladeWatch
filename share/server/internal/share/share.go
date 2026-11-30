// Package share is the life of one share: the car creates it, uploads its trip's points into it
// and deletes it; the owner can list and end shares on the admin page; the janitor deletes what the
// car could not (it went offline as the trip ended). Deleting a share always deletes its points.
package share

import (
	"context"
	"database/sql"
	"log"
	"net/http"
	"time"

	"bladewatch/share/internal/carauth"
	"bladewatch/share/internal/httpx"
	"bladewatch/share/internal/secret"
	"bladewatch/share/internal/store"
)

// Deps are what the handlers need.
type Deps struct {
	Store         *store.Store
	Now           func() time.Time
	PublicBaseURL string
}

const (
	// MaxPoints is the largest batch the car may send (API.md).
	MaxPoints = 500
	// IdleTTL deletes a share with no update for this long.
	IdleTTL = 24 * time.Hour
	// MaxAge deletes any share this old: a manual trip ends itself after 7 days.
	MaxAge = 8 * 24 * time.Hour
)

// RegisterCar adds the car's share routes to the PUBLIC mux, behind the car token.
func RegisterCar(mux *http.ServeMux, cars carauth.Deps, d Deps) {
	mux.HandleFunc("POST /api/v1/car/shares", cars.Require(d.create))
	mux.HandleFunc("POST /api/v1/car/shares/{id}/points", cars.Require(d.points))
	mux.HandleFunc("DELETE /api/v1/car/shares/{id}", cars.Require(d.delete))
}

// RegisterAdmin adds the owner's share list and end to the ADMIN mux, behind the session.
func RegisterAdmin(mux *http.ServeMux, requireSession func(http.HandlerFunc) http.HandlerFunc, d Deps) {
	mux.HandleFunc("GET /admin/api/shares", requireSession(d.list))
	mux.HandleFunc("POST /admin/api/shares/{id}/end", requireSession(d.end))
}

func (d Deps) create(w http.ResponseWriter, r *http.Request, car carauth.Car) {
	var body struct {
		TripStartedAt int64 `json:"tripStartedAt"`
	}
	if !httpx.ReadJSON(w, r, &body) {
		return
	}
	now := d.Now().UnixMilli()
	if body.TripStartedAt <= 0 || body.TripStartedAt > now+int64(time.Hour/time.Millisecond) {
		httpx.Error(w, http.StatusBadRequest, "bad_request")
		return
	}
	id := secret.Token(16)
	err := inTx(r.Context(), d.Store, func(tx *sql.Tx) error {
		// One share per car: a new one (sharing again) replaces the old URL.
		if _, err := tx.Exec(`DELETE FROM shares WHERE car_id = ?`, car.ID); err != nil {
			return err
		}
		_, err := tx.Exec(`INSERT INTO shares (id, car_id, created_at, trip_started_at, last_update_at) VALUES (?, ?, ?, ?, ?)`,
			id, car.ID, now, body.TripStartedAt, now)
		return err
	})
	if err != nil {
		httpx.Error(w, http.StatusInternalServerError, "internal")
		return
	}
	httpx.JSON(w, http.StatusCreated, map[string]string{"id": id, "url": d.PublicBaseURL + "/s/" + id})
}

type point struct {
	Seq      int64   `json:"seq"`
	TMs      int64   `json:"tMs"`
	Lat      float64 `json:"lat"`
	Lon      float64 `json:"lon"`
	SpeedKmh float64 `json:"speedKmh"`
}

func (d Deps) points(w http.ResponseWriter, r *http.Request, car carauth.Car) {
	var body struct {
		Points     []point `json:"points"`
		DistanceKm float64 `json:"distanceKm"`
		SpeedKmh   float64 `json:"speedKmh"`
	}
	if !httpx.ReadJSON(w, r, &body) {
		return
	}
	if len(body.Points) > MaxPoints {
		httpx.Error(w, http.StatusBadRequest, "too_many_points")
		return
	}
	if body.DistanceKm < 0 || body.SpeedKmh < 0 {
		httpx.Error(w, http.StatusBadRequest, "bad_request")
		return
	}
	for _, p := range body.Points {
		if p.Seq <= 0 || p.TMs <= 0 || p.Lat < -90 || p.Lat > 90 || p.Lon < -180 || p.Lon > 180 || p.SpeedKmh < 0 {
			httpx.Error(w, http.StatusBadRequest, "bad_point")
			return
		}
	}
	id := r.PathValue("id")
	var lastSeq int64
	err := inTx(r.Context(), d.Store, func(tx *sql.Tx) error {
		var owner int64
		if err := tx.QueryRow(`SELECT car_id FROM shares WHERE id = ?`, id).Scan(&owner); err != nil || owner != car.ID {
			return errNotFound
		}
		for _, p := range body.Points {
			// A seq the server already holds is a retried batch: ignored.
			if _, err := tx.Exec(`INSERT OR IGNORE INTO points (share_id, seq, t_ms, lat, lon, speed_kmh) VALUES (?, ?, ?, ?, ?, ?)`,
				id, p.Seq, p.TMs, p.Lat, p.Lon, p.SpeedKmh); err != nil {
				return err
			}
		}
		if _, err := tx.Exec(`UPDATE shares SET last_update_at = ?, distance_km = ?, speed_kmh = ? WHERE id = ?`,
			d.Now().UnixMilli(), body.DistanceKm, body.SpeedKmh, id); err != nil {
			return err
		}
		return tx.QueryRow(`SELECT COALESCE(MAX(seq), 0) FROM points WHERE share_id = ?`, id).Scan(&lastSeq)
	})
	switch {
	case err == errNotFound:
		httpx.Error(w, http.StatusNotFound, "not_found")
	case err != nil:
		httpx.Error(w, http.StatusInternalServerError, "internal")
	default:
		httpx.JSON(w, http.StatusOK, map[string]int64{"lastSeq": lastSeq})
	}
}

func (d Deps) delete(w http.ResponseWriter, r *http.Request, car carauth.Car) {
	res, err := d.Store.DB.ExecContext(r.Context(), `DELETE FROM shares WHERE id = ? AND car_id = ?`, r.PathValue("id"), car.ID)
	if err != nil {
		httpx.Error(w, http.StatusInternalServerError, "internal")
		return
	}
	if n, _ := res.RowsAffected(); n != 1 {
		httpx.Error(w, http.StatusNotFound, "not_found")
		return
	}
	w.WriteHeader(http.StatusNoContent)
}

type shareRow struct {
	ID           string `json:"id"`
	CarName      string `json:"carName"`
	CreatedAt    int64  `json:"createdAt"`
	LastUpdateAt int64  `json:"lastUpdateAt"`
	Points       int64  `json:"points"`
}

func (d Deps) list(w http.ResponseWriter, r *http.Request) {
	rows, err := d.Store.DB.QueryContext(r.Context(), `
		SELECT s.id, c.name, s.created_at, s.last_update_at, (SELECT COUNT(*) FROM points p WHERE p.share_id = s.id)
		FROM shares s JOIN cars c ON c.id = s.car_id ORDER BY s.created_at DESC`)
	if err != nil {
		httpx.Error(w, http.StatusInternalServerError, "internal")
		return
	}
	defer rows.Close()
	out := []shareRow{}
	for rows.Next() {
		var s shareRow
		if err := rows.Scan(&s.ID, &s.CarName, &s.CreatedAt, &s.LastUpdateAt, &s.Points); err != nil {
			httpx.Error(w, http.StatusInternalServerError, "internal")
			return
		}
		out = append(out, s)
	}
	httpx.JSON(w, http.StatusOK, out)
}

func (d Deps) end(w http.ResponseWriter, r *http.Request) {
	res, err := d.Store.DB.ExecContext(r.Context(), `DELETE FROM shares WHERE id = ?`, r.PathValue("id"))
	if err != nil {
		httpx.Error(w, http.StatusInternalServerError, "internal")
		return
	}
	if n, _ := res.RowsAffected(); n != 1 {
		httpx.Error(w, http.StatusNotFound, "not_found")
		return
	}
	w.WriteHeader(http.StatusNoContent)
}

// Sweep deletes shares idle for IdleTTL or older than MaxAge, with their points. Returns how many.
func Sweep(ctx context.Context, st *store.Store, now time.Time) (int64, error) {
	res, err := st.DB.ExecContext(ctx, `DELETE FROM shares WHERE last_update_at < ? OR created_at < ?`,
		now.Add(-IdleTTL).UnixMilli(), now.Add(-MaxAge).UnixMilli())
	if err != nil {
		return 0, err
	}
	return res.RowsAffected()
}

// RunJanitor sweeps every minute until ctx ends.
func RunJanitor(ctx context.Context, st *store.Store, now func() time.Time) {
	t := time.NewTicker(time.Minute)
	defer t.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case <-t.C:
			if n, err := Sweep(ctx, st, now()); err != nil {
				log.Printf("janitor: %v", err)
			} else if n > 0 {
				log.Printf("janitor: deleted %d expired share(s)", n)
			}
		}
	}
}

type notFound struct{}

func (notFound) Error() string { return "not found" }

var errNotFound error = notFound{}

func inTx(ctx context.Context, st *store.Store, f func(*sql.Tx) error) error {
	tx, err := st.DB.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	if err := f(tx); err != nil {
		tx.Rollback()
		return err
	}
	return tx.Commit()
}
