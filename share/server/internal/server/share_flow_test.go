package server

import (
	"context"
	"encoding/json"
	"fmt"
	"strings"
	"testing"
	"time"

	"bladewatch/share/internal/share"
)

func (h *harness) pairedCar(name string) string {
	h.t.Helper()
	saved := h.cookie
	if h.cookie == nil {
		h.login()
	}
	code := h.code()
	h.cookie = saved
	rec := h.do(h.s.Public, "POST", "/api/v1/car/pair", `{"code":"`+code+`","carName":"`+name+`"}`, nil)
	var v struct{ Token string }
	json.Unmarshal(rec.Body.Bytes(), &v)
	if v.Token == "" {
		h.t.Fatalf("pair failed: %s", rec.Body)
	}
	return v.Token
}

func bearer(tok string) map[string]string { return map[string]string{"Authorization": "Bearer " + tok} }

func (h *harness) createShare(tok string) (id, url string) {
	h.t.Helper()
	rec := h.do(h.s.Public, "POST", "/api/v1/car/shares", fmt.Sprintf(`{"tripStartedAt":%d}`, h.now.UnixMilli()-60_000), bearer(tok))
	if rec.Code != 201 {
		h.t.Fatalf("create %d %s", rec.Code, rec.Body)
	}
	var v struct{ ID, URL string }
	json.Unmarshal(rec.Body.Bytes(), &v)
	return v.ID, v.URL
}

func pts(seqs ...int) string {
	parts := []string{}
	for _, s := range seqs {
		parts = append(parts, fmt.Sprintf(`{"seq":%d,"tMs":%d,"lat":6.1,"lon":125.1,"speedKmh":40}`, s, 1_796_000_000_000+int64(s)*5000))
	}
	return `{"points":[` + strings.Join(parts, ",") + `],"distanceKm":3.5,"speedKmh":40}`
}

func (h *harness) count(q string, a ...any) int {
	var n int
	if err := h.st.DB.QueryRow(q, a...).Scan(&n); err != nil {
		h.t.Fatal(err)
	}
	return n
}

func TestCreateGivesAViewerURLAndReplacesTheCarsPreviousShare(t *testing.T) {
	h := newHarness(t)
	tok := h.pairedCar("Seal")
	id1, url := h.createShare(tok)
	if len(id1) != 22 || url != "https://share.example.com/s/"+id1 {
		t.Fatalf("id %q url %q", id1, url)
	}
	h.do(h.s.Public, "POST", "/api/v1/car/shares/"+id1+"/points", pts(1, 2), bearer(tok))
	id2, _ := h.createShare(tok)
	if id2 == id1 {
		t.Fatal("same id")
	}
	if h.count(`SELECT COUNT(*) FROM shares WHERE id = ?`, id1) != 0 || h.count(`SELECT COUNT(*) FROM points WHERE share_id = ?`, id1) != 0 {
		t.Error("the old share or its points survived")
	}
}

func TestAnotherCarCannotTouchTheShare(t *testing.T) {
	h := newHarness(t)
	a := h.pairedCar("A")
	b := h.pairedCar("B")
	id, _ := h.createShare(a)
	if rec := h.do(h.s.Public, "POST", "/api/v1/car/shares/"+id+"/points", pts(1), bearer(b)); rec.Code != 404 {
		t.Errorf("points by another car -> %d", rec.Code)
	}
	if rec := h.do(h.s.Public, "DELETE", "/api/v1/car/shares/"+id, "", bearer(b)); rec.Code != 404 {
		t.Errorf("delete by another car -> %d", rec.Code)
	}
	if h.count(`SELECT COUNT(*) FROM shares WHERE id = ?`, id) != 1 {
		t.Error("share gone")
	}
}

func TestRetriedAndOutOfOrderBatchesStoreEachPointOnce(t *testing.T) {
	h := newHarness(t)
	tok := h.pairedCar("Seal")
	id, _ := h.createShare(tok)
	for _, body := range []string{pts(1, 2, 3), pts(2, 3), pts(6, 4, 5)} {
		rec := h.do(h.s.Public, "POST", "/api/v1/car/shares/"+id+"/points", body, bearer(tok))
		if rec.Code != 200 {
			t.Fatalf("points %d %s", rec.Code, rec.Body)
		}
	}
	if n := h.count(`SELECT COUNT(*) FROM points WHERE share_id = ?`, id); n != 6 {
		t.Errorf("%d points stored, want 6", n)
	}
	rec := h.do(h.s.Public, "POST", "/api/v1/car/shares/"+id+"/points", `{"points":[]}`, bearer(tok))
	if !strings.Contains(rec.Body.String(), `"lastSeq":6`) {
		t.Errorf("heartbeat lastSeq: %s", rec.Body)
	}
}

func TestBatchLimitsAndBadPoints(t *testing.T) {
	h := newHarness(t)
	tok := h.pairedCar("Seal")
	id, _ := h.createShare(tok)
	seqs := make([]int, share.MaxPoints+1)
	for i := range seqs {
		seqs[i] = i + 1
	}
	if rec := h.do(h.s.Public, "POST", "/api/v1/car/shares/"+id+"/points", pts(seqs...), bearer(tok)); rec.Code != 400 || !strings.Contains(rec.Body.String(), "too_many_points") {
		t.Errorf("501 points -> %d %s", rec.Code, rec.Body)
	}
	bad := `{"points":[{"seq":1,"tMs":1,"lat":91,"lon":0}]}`
	if rec := h.do(h.s.Public, "POST", "/api/v1/car/shares/"+id+"/points", bad, bearer(tok)); rec.Code != 400 || !strings.Contains(rec.Body.String(), "bad_point") {
		t.Errorf("lat 91 -> %d", rec.Code)
	}
	if n := h.count(`SELECT COUNT(*) FROM points`); n != 0 {
		t.Errorf("a refused batch stored %d points", n)
	}
}

func TestDeleteRemovesTheShareAndItsPoints(t *testing.T) {
	h := newHarness(t)
	tok := h.pairedCar("Seal")
	id, _ := h.createShare(tok)
	h.do(h.s.Public, "POST", "/api/v1/car/shares/"+id+"/points", pts(1, 2), bearer(tok))
	if rec := h.do(h.s.Public, "DELETE", "/api/v1/car/shares/"+id, "", bearer(tok)); rec.Code != 204 {
		t.Fatalf("delete %d", rec.Code)
	}
	if h.count(`SELECT COUNT(*) FROM points`) != 0 || h.count(`SELECT COUNT(*) FROM shares`) != 0 {
		t.Error("left over")
	}
	if rec := h.do(h.s.Public, "DELETE", "/api/v1/car/shares/"+id, "", bearer(tok)); rec.Code != 404 {
		t.Errorf("second delete %d", rec.Code)
	}
}

func TestJanitorUsesTheLastUpdateForIdleAndCreationForAge(t *testing.T) {
	h := newHarness(t)
	tok := h.pairedCar("Seal")
	idle, _ := h.createShare(tok)
	h.st.DB.Exec(`UPDATE shares SET last_update_at = ? WHERE id = ?`, h.now.Add(-share.IdleTTL-time.Minute).UnixMilli(), idle)
	tok2 := h.pairedCar("Atto")
	active, _ := h.createShare(tok2)
	// Created long ago but updated a minute ago: an active trip, younger than the 8-day cap.
	h.st.DB.Exec(`UPDATE shares SET created_at = ?, last_update_at = ? WHERE id = ?`,
		h.now.Add(-7*24*time.Hour).UnixMilli(), h.now.Add(-time.Minute).UnixMilli(), active)
	tok3 := h.pairedCar("Dolphin")
	old, _ := h.createShare(tok3)
	h.st.DB.Exec(`UPDATE shares SET created_at = ? WHERE id = ?`, h.now.Add(-share.MaxAge-time.Minute).UnixMilli(), old)

	n, err := share.Sweep(context.Background(), h.st, h.now)
	if err != nil || n != 2 {
		t.Fatalf("swept %d (%v), want 2", n, err)
	}
	if h.count(`SELECT COUNT(*) FROM shares WHERE id = ?`, active) != 1 {
		t.Error("the active share was swept")
	}
}

func TestAdminListsAndEndsShares(t *testing.T) {
	h := newHarness(t)
	tok := h.pairedCar("Seal")
	id, _ := h.createShare(tok)
	h.do(h.s.Public, "POST", "/api/v1/car/shares/"+id+"/points", pts(1, 2), bearer(tok))
	h.login()
	rec := h.do(h.s.Admin, "GET", "/admin/api/shares", "", nil)
	if rec.Code != 200 || !strings.Contains(rec.Body.String(), `"carName":"Seal"`) || !strings.Contains(rec.Body.String(), `"points":2`) {
		t.Fatalf("list %d %s", rec.Code, rec.Body)
	}
	if rec := h.do(h.s.Admin, "POST", "/admin/api/shares/"+id+"/end", "", nil); rec.Code != 204 {
		t.Errorf("end %d", rec.Code)
	}
	if h.count(`SELECT COUNT(*) FROM points`) != 0 {
		t.Error("points survived the end")
	}
	h.cookie = nil
	if rec := h.do(h.s.Admin, "GET", "/admin/api/shares", "", nil); rec.Code != 401 {
		t.Errorf("list without session %d", rec.Code)
	}
}
