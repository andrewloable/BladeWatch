package server

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"bladewatch/share/internal/store"
)

// harness is the built server with a fake clock and helpers for the admin and car sides.
type harness struct {
	t      *testing.T
	s      *Server
	st     *store.Store
	now    time.Time
	cookie *http.Cookie
}

func newHarness(t *testing.T) *harness {
	st, err := store.Open(":memory:")
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { st.Close() })
	h := &harness{t: t, st: st, now: time.UnixMilli(1_796_000_000_000)}
	h.s = Build(Options{Store: st, AdminPassword: "correct-horse", PublicBaseURL: "https://share.example.com", Now: func() time.Time { return h.now }})
	return h
}

func (h *harness) do(handler http.Handler, method, path, body string, hdr map[string]string) *httptest.ResponseRecorder {
	r := httptest.NewRequest(method, path, strings.NewReader(body))
	r.RemoteAddr = "192.168.1.20:5555"
	for k, v := range hdr {
		r.Header.Set(k, v)
	}
	if h.cookie != nil {
		r.AddCookie(h.cookie)
	}
	rec := httptest.NewRecorder()
	handler.ServeHTTP(rec, r)
	return rec
}

func (h *harness) login() {
	rec := h.do(h.s.Admin, "POST", "/admin/api/login", `{"password":"correct-horse"}`, nil)
	if rec.Code != 204 {
		h.t.Fatalf("login %d %s", rec.Code, rec.Body)
	}
	h.cookie = rec.Result().Cookies()[0]
}

func (h *harness) code() string {
	rec := h.do(h.s.Admin, "POST", "/admin/api/pairing-codes", "", nil)
	if rec.Code != 201 {
		h.t.Fatalf("code %d", rec.Code)
	}
	var v struct{ Code string }
	json.Unmarshal(rec.Body.Bytes(), &v)
	return v.Code
}

func (h *harness) pair(code string) (*httptest.ResponseRecorder, string) {
	rec := h.do(h.s.Public, "POST", "/api/v1/car/pair", `{"code":"`+code+`","carName":"Seal"}`, nil)
	var v struct{ Token string }
	json.Unmarshal(rec.Body.Bytes(), &v)
	return rec, v.Token
}

func TestPairOnceThenTheCodeIsSpent(t *testing.T) {
	h := newHarness(t)
	h.login()
	code := h.code()
	rec, token := h.pair(strings.ToLower(strings.ReplaceAll(code, "-", ""))) // typed without dash, lower case
	if rec.Code != 200 || len(token) != 43 {
		t.Fatalf("pair %d token %q", rec.Code, token)
	}
	if rec, _ := h.pair(code); rec.Code != 400 || !strings.Contains(rec.Body.String(), "invalid_code") {
		t.Errorf("second use %d %s", rec.Code, rec.Body)
	}
	me := h.do(h.s.Public, "GET", "/api/v1/car/me", "", map[string]string{"Authorization": "Bearer " + token})
	if me.Code != 200 || !strings.Contains(me.Body.String(), "Seal") {
		t.Errorf("me %d %s", me.Code, me.Body)
	}
}

func TestAnExpiredCodeIsRefusedLikeAnUnknownOne(t *testing.T) {
	h := newHarness(t)
	h.login()
	code := h.code()
	h.now = h.now.Add(10*time.Minute + time.Second)
	expired, _ := h.pair(code)
	unknown, _ := h.pair("ZZZZ-ZZZZ")
	if expired.Code != 400 || expired.Body.String() != unknown.Body.String() {
		t.Errorf("expired %d %q vs unknown %q", expired.Code, expired.Body, unknown.Body)
	}
}

// The database must hold hashes only: a stolen file must not pair a car or act as one.
func TestOnlyHashesAreStored(t *testing.T) {
	h := newHarness(t)
	h.login()
	code := h.code()
	_, token := h.pair(code)
	for _, q := range []string{`SELECT code_hash FROM pairing_codes`, `SELECT token_hash FROM cars`, `SELECT id_hash FROM admin_sessions`} {
		var b []byte
		if err := h.st.DB.QueryRow(q).Scan(&b); err != nil {
			t.Fatal(err)
		}
		if len(b) != 32 || strings.Contains(string(b), token) || strings.Contains(string(b), strings.ReplaceAll(code, "-", "")) {
			t.Errorf("%s holds a raw value", q)
		}
	}
}

func TestRevokedTokenIsRefusedAndItsShareGoes(t *testing.T) {
	h := newHarness(t)
	h.login()
	_, token := h.pair(h.code())
	h.st.DB.Exec(`INSERT INTO shares (id, car_id, created_at, trip_started_at, last_update_at) VALUES ('s1', 1, 0, 0, 0)`)
	if rec := h.do(h.s.Admin, "POST", "/admin/api/cars/1/revoke", "", nil); rec.Code != 204 {
		t.Fatalf("revoke %d", rec.Code)
	}
	if rec := h.do(h.s.Public, "GET", "/api/v1/car/me", "", map[string]string{"Authorization": "Bearer " + token}); rec.Code != 401 {
		t.Errorf("revoked token -> %d", rec.Code)
	}
	var n int
	h.st.DB.QueryRow(`SELECT COUNT(*) FROM shares`).Scan(&n)
	if n != 0 {
		t.Errorf("share survived the revoke")
	}
	if rec := h.do(h.s.Admin, "POST", "/admin/api/cars/1/revoke", "", nil); rec.Code != 404 {
		t.Errorf("second revoke %d", rec.Code)
	}
}

func TestCarRoutesNeedAToken(t *testing.T) {
	h := newHarness(t)
	for _, hdr := range []map[string]string{nil, {"Authorization": "Bearer "}, {"Authorization": "Bearer nope"}, {"Authorization": "Basic x"}} {
		if rec := h.do(h.s.Public, "GET", "/api/v1/car/me", "", hdr); rec.Code != 401 {
			t.Errorf("%v -> %d", hdr, rec.Code)
		}
	}
}

func TestAdminNeedsASessionAndLogoutEndsIt(t *testing.T) {
	h := newHarness(t)
	if rec := h.do(h.s.Admin, "GET", "/admin/api/cars", "", nil); rec.Code != 401 {
		t.Errorf("no session -> %d", rec.Code)
	}
	h.login()
	if rec := h.do(h.s.Admin, "GET", "/admin/api/cars", "", nil); rec.Code != 200 || rec.Body.String() != "[]\n" {
		t.Errorf("cars %d %q", rec.Code, rec.Body)
	}
	h.do(h.s.Admin, "POST", "/admin/api/logout", "", nil)
	if rec := h.do(h.s.Admin, "GET", "/admin/api/session", "", nil); rec.Code != 401 {
		t.Errorf("after logout -> %d", rec.Code)
	}
	h.cookie = nil
	h.login()
	h.now = h.now.Add(12*time.Hour + time.Second)
	if rec := h.do(h.s.Admin, "GET", "/admin/api/session", "", nil); rec.Code != 401 {
		t.Errorf("expired session -> %d", rec.Code)
	}
}

func TestLoginRateLimit(t *testing.T) {
	h := newHarness(t)
	for i := 0; i < 5; i++ {
		if rec := h.do(h.s.Admin, "POST", "/admin/api/login", `{"password":"wrong"}`, nil); rec.Code != 401 {
			t.Fatalf("attempt %d -> %d", i, rec.Code)
		}
	}
	if rec := h.do(h.s.Admin, "POST", "/admin/api/login", `{"password":"correct-horse"}`, nil); rec.Code != 429 {
		t.Errorf("6th attempt (even correct) -> %d, want 429", rec.Code)
	}
	h.now = h.now.Add(time.Minute)
	if rec := h.do(h.s.Admin, "POST", "/admin/api/login", `{"password":"correct-horse"}`, nil); rec.Code != 204 {
		t.Errorf("after the window -> %d", rec.Code)
	}
}

func TestSessionCookieIsHttpOnlyStrictAndScoped(t *testing.T) {
	h := newHarness(t)
	h.login()
	c := h.cookie
	if !c.HttpOnly || c.SameSite != http.SameSiteStrictMode || c.Path != "/admin" {
		t.Errorf("cookie %+v", c)
	}
}
