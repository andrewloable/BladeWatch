package web

import (
	"net/http/httptest"
	"testing"
	"testing/fstest"
)

var built = fstest.MapFS{
	"index.html":       {Data: []byte("<app-root></app-root>")},
	"main-ABC123.js":   {Data: []byte("console.log(1)")},
	"media/layers.png": {Data: []byte("png")},
}


func serve(spa, path string) *httptest.ResponseRecorder {
	rec := httptest.NewRecorder()
	Handler(built, spa).ServeHTTP(rec, httptest.NewRequest("GET", path, nil))
	return rec
}

func TestPublicServesTheViewerButNeverTheAdminPage(t *testing.T) {
	if rec := serve("/s/", "/s/AAAAAAAAAAAAAAAAAAAAAA"); rec.Code != 200 || rec.Body.String() != "<app-root></app-root>" {
		t.Errorf("viewer route %d %q", rec.Code, rec.Body)
	}
	for _, p := range []string{"/admin", "/admin/", "/admin/cars", "/", "/nope"} {
		if rec := serve("/s/", p); rec.Code != 404 {
			t.Errorf("public %s -> %d, want 404", p, rec.Code)
		}
	}
}

func TestAdminServesTheAdminPage(t *testing.T) {
	for _, p := range []string{"/admin", "/admin/"} {
		if rec := serve("/admin", p); rec.Code != 200 {
			t.Errorf("admin %s -> %d", p, rec.Code)
		}
	}
	if rec := serve("/admin", "/s/x"); rec.Code != 404 {
		t.Errorf("viewer on admin -> %d", rec.Code)
	}
}

func TestAssetsAndHeaders(t *testing.T) {
	rec := serve("/s/", "/main-ABC123.js")
	if rec.Code != 200 || rec.Body.String() != "console.log(1)" {
		t.Errorf("asset %d", rec.Code)
	}
	if csp := rec.Header().Get("Content-Security-Policy"); csp != CSP || rec.Header().Get("X-Frame-Options") != "DENY" {
		t.Errorf("headers %v", rec.Header())
	}
	if rec := serve("/s/", "/s/x"); rec.Header().Get("Cache-Control") != "no-store" {
		t.Error("index cached")
	}
}

func TestUnbuiltBinaryAnswers404(t *testing.T) {
	rec := httptest.NewRecorder()
	Handler(fstest.MapFS{}, "/s/").ServeHTTP(rec, httptest.NewRequest("GET", "/s/x", nil))
	if rec.Code != 404 {
		t.Errorf("%d", rec.Code)
	}
}
