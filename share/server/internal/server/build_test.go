package server

import (
	"net/http"
	"net/http/httptest"
	"testing/fstest"
	"strings"
	"testing"

	"bladewatch/share/internal/store"
)

func built(t *testing.T) *Server {
	st, err := store.Open(":memory:")
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { st.Close() })
	return Build(Options{Store: st, AdminPassword: "correct-horse", PublicBaseURL: "https://share.example.com"})
}

// The admin API must not exist on the listener the tunnel reaches, and the car API must not be
// reachable on the LAN-only one.
func TestRoutesStayOnTheirListener(t *testing.T) {
	s := built(t)
	for _, path := range []string{"/admin/api/login", "/admin/api/pairing-codes", "/admin/api/cars"} {
		rec := httptest.NewRecorder()
		s.Public.ServeHTTP(rec, httptest.NewRequest("POST", path, strings.NewReader(`{"password":"correct-horse"}`)))
		if rec.Code != 404 {
			t.Errorf("public %s -> %d, want 404", path, rec.Code)
		}
	}
	rec := httptest.NewRecorder()
	s.Admin.ServeHTTP(rec, httptest.NewRequest("POST", "/api/v1/car/pair", strings.NewReader(`{}`)))
	if rec.Code != 404 {
		t.Errorf("admin /api/v1/car/pair -> %d, want 404", rec.Code)
	}
}

func TestPagesStayOnTheirListener(t *testing.T) {
	st, err := store.Open(":memory:")
	if err != nil {
		t.Fatal(err)
	}
	defer st.Close()
	pages := fstest.MapFS{"index.html": {Data: []byte("<app-root></app-root>")}}
	s := Build(Options{Store: st, AdminPassword: "correct-horse", PublicBaseURL: "https://share.example.com", Web: pages})
	cases := []struct {
		h    http.Handler
		path string
		want int
	}{
		{s.Public, "/s/AAAAAAAAAAAAAAAAAAAAAA", 200},
		{s.Public, "/admin", 404},
		{s.Public, "/admin/", 404},
		{s.Admin, "/admin/", 200},
		{s.Admin, "/s/AAAAAAAAAAAAAAAAAAAAAA", 404},
	}
	for _, c := range cases {
		rec := httptest.NewRecorder()
		c.h.ServeHTTP(rec, httptest.NewRequest("GET", c.path, nil))
		if rec.Code != c.want {
			t.Errorf("%s -> %d, want %d", c.path, rec.Code, c.want)
		}
	}
}

func TestAdminRootRedirectsToTheAdminPageButPublicRootDoesNot(t *testing.T) {
	s := built(t)
	rec := httptest.NewRecorder()
	s.Admin.ServeHTTP(rec, httptest.NewRequest("GET", "/", nil))
	if rec.Code != http.StatusFound || rec.Header().Get("Location") != "/admin/" {
		t.Errorf("admin / -> %d %q", rec.Code, rec.Header().Get("Location"))
	}
	rec = httptest.NewRecorder()
	s.Public.ServeHTTP(rec, httptest.NewRequest("GET", "/", nil))
	if rec.Code != 404 {
		t.Errorf("public / -> %d, want 404", rec.Code)
	}
}

