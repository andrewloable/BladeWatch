package server

import (
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestHealthzOnBothListeners(t *testing.T) {
	s := New()
	for name, h := range map[string]http.Handler{"public": s.Public, "admin": s.Admin} {
		rec := httptest.NewRecorder()
		h.ServeHTTP(rec, httptest.NewRequest("GET", "/healthz", nil))
		if rec.Code != 200 || rec.Body.String() != "ok" {
			t.Errorf("%s: %d %q", name, rec.Code, rec.Body.String())
		}
	}
}
