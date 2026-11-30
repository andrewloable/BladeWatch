// Package server builds the share server's two HTTP handlers: the public one the Cloudflare
// tunnel reaches, and the admin one for the owner's LAN. Routes are added by their own packages;
// this package only assembles them and serves /healthz on both.
package server

import (
	"net/http"
)

// Server holds the two muxes.
type Server struct {
	Public *http.ServeMux
	Admin  *http.ServeMux
}

// New returns a server whose muxes answer GET /healthz.
func New() *Server {
	s := &Server{Public: http.NewServeMux(), Admin: http.NewServeMux()}
	for _, m := range []*http.ServeMux{s.Public, s.Admin} {
		m.HandleFunc("GET /healthz", func(w http.ResponseWriter, _ *http.Request) {
			w.Header().Set("Content-Type", "text/plain; charset=utf-8")
			w.Write([]byte("ok"))
		})
	}
	return s
}
