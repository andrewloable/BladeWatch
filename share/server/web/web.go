// Package web serves the Angular pages embedded in the binary (share/web's build is copied into
// dist/ by the Dockerfile; a plain `go build` embeds only dist/.keep and serves 404s). Each listener
// gets its own handler with its own SPA prefix, so the public one can never serve the admin page.
package web

import (
	"embed"
	"io/fs"
	"net/http"
	"path"
	"strings"
)

//go:embed all:dist
var files embed.FS

// FS is the embedded build.
func FS() fs.FS {
	sub, err := fs.Sub(files, "dist")
	if err != nil {
		panic(err)
	}
	return sub
}

// CSP allows only this origin, plus OpenStreetMap tiles for the map. Inline styles are allowed for
// Angular's component styles; scripts are never inline.
const CSP = "default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; " +
	"img-src 'self' data: https://tile.openstreetmap.org; connect-src 'self'; " +
	"font-src 'self'; object-src 'none'; base-uri 'self'; frame-ancestors 'none'; form-action 'self'"

// Handler serves the files in fsys. A path under spaPrefix that is not a file gets index.html (the
// page's own router takes it from there); any other missing path is a 404.
func Handler(fsys fs.FS, spaPrefix string) http.Handler {
	fileServer := http.FileServerFS(fsys)
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodGet && r.Method != http.MethodHead {
			http.NotFound(w, r)
			return
		}
		h := w.Header()
		h.Set("Content-Security-Policy", CSP)
		h.Set("X-Content-Type-Options", "nosniff")
		h.Set("X-Frame-Options", "DENY")
		h.Set("Referrer-Policy", "no-referrer")

		name := strings.TrimPrefix(path.Clean(r.URL.Path), "/")
		if name != "" && name != "index.html" && !strings.HasPrefix(name, ".") {
			if st, err := fs.Stat(fsys, name); err == nil && !st.IsDir() {
				h.Set("Cache-Control", "public, max-age=86400")
				fileServer.ServeHTTP(w, r)
				return
			}
		}
		if r.URL.Path == spaPrefix || strings.HasPrefix(r.URL.Path, strings.TrimSuffix(spaPrefix, "/")+"/") {
			index, err := fs.ReadFile(fsys, "index.html")
			if err != nil {
				http.Error(w, "the web pages are not built into this binary", http.StatusNotFound)
				return
			}
			h.Set("Cache-Control", "no-store")
			h.Set("Content-Type", "text/html; charset=utf-8")
			w.Write(index)
			return
		}
		http.NotFound(w, r)
	})
}
