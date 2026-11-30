package server

import (
	"encoding/json"
	"strings"
	"testing"
	"time"

	"bladewatch/share/internal/share"
)

type viewResp struct {
	Points []struct{ Seq int64 }
	Last   *struct {
		Lat, Lon, SpeedKmh float64
	}
	DistanceKm    float64
	TripStartedAt int64
	ServerTime    int64
}

func (h *harness) view(id, query string) (int, string, viewResp) {
	rec := h.do(h.s.Public, "GET", "/api/v1/view/"+id+query, "", nil)
	var v viewResp
	json.Unmarshal(rec.Body.Bytes(), &v)
	for _, hdr := range []string{"Cache-Control", "X-Robots-Tag", "Referrer-Policy"} {
		if rec.Header().Get(hdr) == "" {
			h.t.Errorf("%s missing on %d", hdr, rec.Code)
		}
	}
	return rec.Code, rec.Body.String(), v
}

func TestViewerSeesPointsIncrementally(t *testing.T) {
	h := newHarness(t)
	tok := h.pairedCar("Seal")
	id, _ := h.createShare(tok)
	if code, body, v := h.view(id, ""); code != 200 || v.Last != nil || !strings.Contains(body, `"points":[]`) {
		t.Fatalf("empty share: %d %s", code, body)
	}
	h.do(h.s.Public, "POST", "/api/v1/car/shares/"+id+"/points", pts(1, 2, 3), bearer(tok))
	code, _, v := h.view(id, "")
	if code != 200 || len(v.Points) != 3 || v.Points[0].Seq != 1 || v.Last == nil || v.Last.SpeedKmh != 40 || v.DistanceKm != 3.5 {
		t.Fatalf("full: %d %+v", code, v)
	}
	_, _, v = h.view(id, "?since=2")
	if len(v.Points) != 1 || v.Points[0].Seq != 3 {
		t.Errorf("since=2: %+v", v.Points)
	}
	if v.ServerTime != h.now.UnixMilli() || v.TripStartedAt == 0 {
		t.Errorf("times %+v", v)
	}
}

// Unknown, deleted and expired ids must be indistinguishable.
func TestEveryMissingShareLooksTheSame(t *testing.T) {
	h := newHarness(t)
	tok := h.pairedCar("Seal")
	deleted, _ := h.createShare(tok)
	h.do(h.s.Public, "DELETE", "/api/v1/car/shares/"+deleted, "", bearer(tok))
	tok2 := h.pairedCar("Atto")
	expired, _ := h.createShare(tok2)
	h.st.DB.Exec(`UPDATE shares SET last_update_at = ? WHERE id = ?`, h.now.Add(-share.IdleTTL-time.Second).UnixMilli(), expired)

	var bodies []string
	for _, id := range []string{"AAAAAAAAAAAAAAAAAAAAAA", deleted, expired} {
		code, body, _ := h.view(id, "")
		if code != 404 {
			t.Errorf("%s -> %d", id, code)
		}
		bodies = append(bodies, body)
	}
	if bodies[0] != bodies[1] || bodies[1] != bodies[2] {
		t.Errorf("404 bodies differ: %q", bodies)
	}
}

func TestViewerRevealsNoCarIdentity(t *testing.T) {
	h := newHarness(t)
	tok := h.pairedCar("MyVerySpecificCarName")
	id, _ := h.createShare(tok)
	h.do(h.s.Public, "POST", "/api/v1/car/shares/"+id+"/points", pts(1), bearer(tok))
	_, body, _ := h.view(id, "")
	if strings.Contains(body, "MyVerySpecificCarName") || strings.Contains(body, `"carId"`) {
		t.Errorf("identity leaked: %s", body)
	}
}

func TestViewerRateLimit(t *testing.T) {
	h := newHarness(t)
	tok := h.pairedCar("Seal")
	id, _ := h.createShare(tok)
	for i := 0; i < 20; i++ {
		if code, _, _ := h.view(id, ""); code != 200 {
			t.Fatalf("request %d -> %d", i, code)
		}
	}
	if code, _, _ := h.view(id, ""); code != 429 {
		t.Errorf("21st -> %d", code)
	}
	h.now = h.now.Add(10 * time.Second)
	if code, _, _ := h.view(id, ""); code != 200 {
		t.Errorf("after the window -> %d", code)
	}
}
