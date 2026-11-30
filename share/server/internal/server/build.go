package server

import (
	"io/fs"
	"net/http"
	"time"

	"bladewatch/share/internal/admin"
	"bladewatch/share/internal/carauth"
	"bladewatch/share/internal/ratelimit"
	"bladewatch/share/internal/share"
	"bladewatch/share/internal/store"
	"bladewatch/share/internal/view"
	"bladewatch/share/web"
)

// Options are what Build needs from main (and from tests).
type Options struct {
	Store         *store.Store
	AdminPassword string
	PublicBaseURL string
	Now           func() time.Time
	// Web is the built pages; nil means the embedded build (tests pass their own).
	Web fs.FS
}

// Build returns the server with every route registered on the RIGHT listener: car and viewer
// routes on Public, admin routes on Admin only. The single place this split is decided.
func Build(o Options) *Server {
	if o.Now == nil {
		o.Now = time.Now
	}
	s := New()
	cars := carauth.Deps{Store: o.Store, Now: o.Now, PairLimit: limiter(10, time.Minute, o.Now)}
	carauth.Register(s.Public, cars)
	adm := admin.Deps{Store: o.Store, Password: o.AdminPassword, Now: o.Now, LoginLimit: limiter(5, time.Minute, o.Now)}
	admin.Register(s.Admin, adm)
	shares := share.Deps{Store: o.Store, Now: o.Now, PublicBaseURL: o.PublicBaseURL}
	share.RegisterCar(s.Public, cars, shares)
	share.RegisterAdmin(s.Admin, adm.RequireSession, shares)
	// A viewer polls every 5 s; 20 per 10 s per address leaves room for a few open tabs.
	view.Register(s.Public, view.Deps{Store: o.Store, Now: o.Now, Limit: limiter(20, 10*time.Second, o.Now)})
	pages := o.Web
	if pages == nil {
		pages = web.FS()
	}
	// The pages: the viewer on the public listener, the admin page on the admin one, each with its
	// own SPA prefix (web.Handler serves nothing else).
	// Registered for every method (not "GET /"), so a request to a route that exists only on the
	// OTHER listener is a plain 404 here, not a 405 that would reveal the route.
	s.Public.Handle("/", web.Handler(pages, "/s/"))
	s.Admin.Handle("/", web.Handler(pages, "/admin"))
	// The admin listener's own root goes to its page: an owner typing http://<LAN IP>:<port>/ must not
	// hit a 404 (seen 2026-12-01). The public listener has no such redirect.
	s.Admin.HandleFunc("GET /{$}", func(w http.ResponseWriter, r *http.Request) {
		http.Redirect(w, r, "/admin/", http.StatusFound)
	})
	return s
}

func limiter(max int, window time.Duration, now func() time.Time) *ratelimit.Limiter {
	l := ratelimit.New(max, window)
	l.Now = now
	return l
}
