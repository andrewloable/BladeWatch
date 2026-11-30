// Package httpx holds the small HTTP helpers every handler shares: JSON in and out, the error
// shape from API.md, and the client address used for rate limiting.
package httpx

import (
	"encoding/json"
	"errors"
	"net"
	"net/http"
	"strings"
)

// MaxBody is the largest request body accepted (API.md: 256 KiB).
const MaxBody = 256 << 10

// JSON writes v with status.
func JSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	json.NewEncoder(w).Encode(v)
}

// Error writes {"error": code} with status.
func Error(w http.ResponseWriter, status int, code string) {
	JSON(w, status, map[string]string{"error": code})
}

// ReadJSON decodes the body into v. On failure it has already written the error response
// (413 too_large or 400 bad_request) and returns false.
func ReadJSON(w http.ResponseWriter, r *http.Request, v any) bool {
	r.Body = http.MaxBytesReader(w, r.Body, MaxBody)
	dec := json.NewDecoder(r.Body)
	if err := dec.Decode(v); err != nil {
		var tooBig *http.MaxBytesError
		if errors.As(err, &tooBig) {
			Error(w, http.StatusRequestEntityTooLarge, "too_large")
		} else {
			Error(w, http.StatusBadRequest, "bad_request")
		}
		return false
	}
	return true
}

// ClientIP is the address a request came from, for rate limiting. On the public listener the
// request arrives from cloudflared on the local network, so the visitor's address is in
// CF-Connecting-IP; that header is trusted ONLY when the direct peer is a private or loopback
// address (the tunnel daemon), never from anything else.
func ClientIP(r *http.Request) string {
	host, _, err := net.SplitHostPort(r.RemoteAddr)
	if err != nil {
		host = r.RemoteAddr
	}
	if ip := net.ParseIP(host); ip != nil && (ip.IsPrivate() || ip.IsLoopback()) {
		if cf := strings.TrimSpace(r.Header.Get("CF-Connecting-IP")); net.ParseIP(cf) != nil {
			return cf
		}
	}
	return host
}
