// Package admin is the owner's admin API, on the LAN-only listener: a password login with a
// session cookie, pairing codes, and the list of paired cars with revoke. Shares are listed and
// ended by the share package, behind the same session (RequireSession).
package admin

import (
	"crypto/subtle"
	"net/http"
	"strconv"
	"time"

	"bladewatch/share/internal/httpx"
	"bladewatch/share/internal/ratelimit"
	"bladewatch/share/internal/secret"
	"bladewatch/share/internal/store"
)

// Deps are what the handlers need.
type Deps struct {
	Store    *store.Store
	Password string
	Now      func() time.Time
	// LoginLimit counts FAILED logins per client IP (API.md: 5 per minute).
	LoginLimit *ratelimit.Limiter
}

const (
	// CookieName is the session cookie.
	CookieName = "bw_admin"
	// SessionTTL is how long a login lasts.
	SessionTTL = 12 * time.Hour
	// CodeTTL is how long a pairing code works.
	CodeTTL = 10 * time.Minute
)

// Register adds the admin API to the ADMIN mux. It must never be given the public mux.
func Register(mux *http.ServeMux, d Deps) {
	mux.HandleFunc("POST /admin/api/login", d.login)
	mux.HandleFunc("POST /admin/api/logout", d.logout)
	mux.HandleFunc("GET /admin/api/session", d.RequireSession(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusNoContent)
	}))
	mux.HandleFunc("POST /admin/api/pairing-codes", d.RequireSession(d.newCode))
	mux.HandleFunc("GET /admin/api/cars", d.RequireSession(d.cars))
	mux.HandleFunc("POST /admin/api/cars/{id}/revoke", d.RequireSession(d.revoke))
}

func (d Deps) login(w http.ResponseWriter, r *http.Request) {
	ip := httpx.ClientIP(r)
	if d.LoginLimit.Blocked(ip) {
		httpx.Error(w, http.StatusTooManyRequests, "rate_limited")
		return
	}
	var body struct {
		Password string `json:"password"`
	}
	if !httpx.ReadJSON(w, r, &body) {
		return
	}
	// Compare hashes, so the comparison is constant-time AND independent of the length.
	if subtle.ConstantTimeCompare(secret.Hash(body.Password), secret.Hash(d.Password)) != 1 {
		d.LoginLimit.Allow(ip)
		httpx.Error(w, http.StatusUnauthorized, "bad_password")
		return
	}
	id := secret.Token(32)
	exp := d.Now().Add(SessionTTL)
	if _, err := d.Store.DB.ExecContext(r.Context(), `DELETE FROM admin_sessions WHERE expires_at <= ?`, d.Now().UnixMilli()); err != nil {
		httpx.Error(w, http.StatusInternalServerError, "internal")
		return
	}
	if _, err := d.Store.DB.ExecContext(r.Context(), `INSERT INTO admin_sessions (id_hash, expires_at) VALUES (?, ?)`,
		secret.Hash(id), exp.UnixMilli()); err != nil {
		httpx.Error(w, http.StatusInternalServerError, "internal")
		return
	}
	http.SetCookie(w, &http.Cookie{
		Name: CookieName, Value: id, Path: "/admin", Expires: exp,
		HttpOnly: true, SameSite: http.SameSiteStrictMode, Secure: r.TLS != nil,
	})
	w.WriteHeader(http.StatusNoContent)
}

func (d Deps) logout(w http.ResponseWriter, r *http.Request) {
	if c, err := r.Cookie(CookieName); err == nil {
		d.Store.DB.ExecContext(r.Context(), `DELETE FROM admin_sessions WHERE id_hash = ?`, secret.Hash(c.Value))
	}
	http.SetCookie(w, &http.Cookie{Name: CookieName, Value: "", Path: "/admin", MaxAge: -1, HttpOnly: true, SameSite: http.SameSiteStrictMode})
	w.WriteHeader(http.StatusNoContent)
}

// RequireSession wraps an admin handler that needs a logged-in owner.
func (d Deps) RequireSession(next http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		c, err := r.Cookie(CookieName)
		if err != nil {
			httpx.Error(w, http.StatusUnauthorized, "unauthorized")
			return
		}
		var one int
		if err := d.Store.DB.QueryRowContext(r.Context(),
			`SELECT 1 FROM admin_sessions WHERE id_hash = ? AND expires_at > ?`, secret.Hash(c.Value), d.Now().UnixMilli()).
			Scan(&one); err != nil {
			httpx.Error(w, http.StatusUnauthorized, "unauthorized")
			return
		}
		next(w, r)
	}
}

func (d Deps) newCode(w http.ResponseWriter, r *http.Request) {
	code := secret.PairingCode()
	now := d.Now()
	exp := now.Add(CodeTTL)
	if _, err := d.Store.DB.ExecContext(r.Context(),
		`INSERT INTO pairing_codes (code_hash, created_at, expires_at) VALUES (?, ?, ?)`,
		secret.Hash(secret.NormalizeCode(code)), now.UnixMilli(), exp.UnixMilli()); err != nil {
		httpx.Error(w, http.StatusInternalServerError, "internal")
		return
	}
	httpx.JSON(w, http.StatusCreated, map[string]any{"code": code, "expiresAt": exp.UnixMilli()})
}

type carRow struct {
	ID        int64  `json:"id"`
	Name      string `json:"name"`
	CreatedAt int64  `json:"createdAt"`
	Revoked   bool   `json:"revoked"`
}

func (d Deps) cars(w http.ResponseWriter, r *http.Request) {
	rows, err := d.Store.DB.QueryContext(r.Context(), `SELECT id, name, created_at, revoked_at IS NOT NULL FROM cars ORDER BY id`)
	if err != nil {
		httpx.Error(w, http.StatusInternalServerError, "internal")
		return
	}
	defer rows.Close()
	out := []carRow{}
	for rows.Next() {
		var c carRow
		if err := rows.Scan(&c.ID, &c.Name, &c.CreatedAt, &c.Revoked); err != nil {
			httpx.Error(w, http.StatusInternalServerError, "internal")
			return
		}
		out = append(out, c)
	}
	httpx.JSON(w, http.StatusOK, out)
}

// revoke cuts a car off and ends its share at once (deleting the points).
func (d Deps) revoke(w http.ResponseWriter, r *http.Request) {
	id, err := strconv.ParseInt(r.PathValue("id"), 10, 64)
	if err != nil {
		httpx.Error(w, http.StatusNotFound, "not_found")
		return
	}
	tx, err := d.Store.DB.BeginTx(r.Context(), nil)
	if err != nil {
		httpx.Error(w, http.StatusInternalServerError, "internal")
		return
	}
	defer tx.Rollback()
	res, err := tx.Exec(`UPDATE cars SET revoked_at = ? WHERE id = ? AND revoked_at IS NULL`, d.Now().UnixMilli(), id)
	if err != nil {
		httpx.Error(w, http.StatusInternalServerError, "internal")
		return
	}
	if n, _ := res.RowsAffected(); n != 1 {
		httpx.Error(w, http.StatusNotFound, "not_found")
		return
	}
	if _, err := tx.Exec(`DELETE FROM shares WHERE car_id = ?`, id); err != nil {
		httpx.Error(w, http.StatusInternalServerError, "internal")
		return
	}
	if err := tx.Commit(); err != nil {
		httpx.Error(w, http.StatusInternalServerError, "internal")
		return
	}
	w.WriteHeader(http.StatusNoContent)
}
