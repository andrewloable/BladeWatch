package httpx

import (
	"net/http/httptest"
	"strings"
	"testing"
)

func TestClientIPTrustsCloudflareOnlyFromTheLocalTunnel(t *testing.T) {
	r := httptest.NewRequest("GET", "/", nil)
	r.Header.Set("CF-Connecting-IP", "203.0.113.7")

	r.RemoteAddr = "172.18.0.3:51000" // cloudflared on the compose network
	if got := ClientIP(r); got != "203.0.113.7" {
		t.Errorf("from the tunnel: %s", got)
	}
	r.RemoteAddr = "198.51.100.9:443" // a public peer forging the header
	if got := ClientIP(r); got != "198.51.100.9" {
		t.Errorf("forged header trusted: %s", got)
	}
	r.Header.Set("CF-Connecting-IP", "not-an-ip")
	r.RemoteAddr = "127.0.0.1:1"
	if got := ClientIP(r); got != "127.0.0.1" {
		t.Errorf("garbage header used: %s", got)
	}
}

func TestReadJSONLimits(t *testing.T) {
	var v map[string]any
	rec := httptest.NewRecorder()
	big := strings.NewReader(`{"a":"` + strings.Repeat("x", MaxBody) + `"}`)
	if ReadJSON(rec, httptest.NewRequest("POST", "/", big), &v) || rec.Code != 413 {
		t.Errorf("oversized body: ok or code %d", rec.Code)
	}
	rec = httptest.NewRecorder()
	if ReadJSON(rec, httptest.NewRequest("POST", "/", strings.NewReader("{")), &v) || rec.Code != 400 {
		t.Errorf("bad json: code %d", rec.Code)
	}
}
