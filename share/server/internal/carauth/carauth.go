// Package carauth pairs a car with this server and authenticates the car's later requests. The car
// sends a pairing code from the admin page once and gets a long-lived token; every car route then
// needs "Authorization: Bearer <token>". Only hashes of codes and tokens are stored.
package carauth

import (
	"context"
	"database/sql"
	"errors"
	"net/http"
	"strings"
	"time"

	"bladewatch/share/internal/httpx"
	"bladewatch/share/internal/ratelimit"
	"bladewatch/share/internal/secret"
	"bladewatch/share/internal/store"
)

// Car is an authenticated, not revoked car.
type Car struct {
	ID   int64
	Name string
}

// Deps are what the handlers need.
type Deps struct {
	Store     *store.Store
	Now       func() time.Time
	PairLimit *ratelimit.Limiter
}

// Register adds POST /api/v1/car/pair and GET /api/v1/car/me to the PUBLIC mux.
func Register(mux *http.ServeMux, d Deps) {
	mux.HandleFunc("POST /api/v1/car/pair", d.pair)
	mux.HandleFunc("GET /api/v1/car/me", d.Require(func(w http.ResponseWriter, _ *http.Request, c Car) {
		httpx.JSON(w, http.StatusOK, map[string]string{"carName": c.Name})
	}))
}

const maxNameLen = 64

func (d Deps) pair(w http.ResponseWriter, r *http.Request) {
	if !d.PairLimit.Allow(httpx.ClientIP(r)) {
		httpx.Error(w, http.StatusTooManyRequests, "rate_limited")
		return
	}
	var body struct {
		Code    string `json:"code"`
		CarName string `json:"carName"`
	}
	if !httpx.ReadJSON(w, r, &body) {
		return
	}
	code := secret.NormalizeCode(body.Code)
	name := strings.TrimSpace(body.CarName)
	if name == "" {
		name = "Car"
	}
	if len(name) > maxNameLen {
		name = name[:maxNameLen]
	}
	if code == "" {
		httpx.Error(w, http.StatusBadRequest, "invalid_code")
		return
	}
	token := secret.Token(32)
	now := d.Now().UnixMilli()
	err := d.inTx(r.Context(), func(tx *sql.Tx) error {
		res, err := tx.Exec(`UPDATE pairing_codes SET used_at = ? WHERE code_hash = ? AND used_at IS NULL AND expires_at > ?`,
			now, secret.Hash(code), now)
		if err != nil {
			return err
		}
		if n, _ := res.RowsAffected(); n != 1 {
			return errInvalidCode
		}
		_, err = tx.Exec(`INSERT INTO cars (name, token_hash, created_at) VALUES (?, ?, ?)`, name, secret.Hash(token), now)
		return err
	})
	switch {
	case errors.Is(err, errInvalidCode):
		// Unknown, expired and used codes are indistinguishable on purpose.
		httpx.Error(w, http.StatusBadRequest, "invalid_code")
	case err != nil:
		httpx.Error(w, http.StatusInternalServerError, "internal")
	default:
		httpx.JSON(w, http.StatusOK, map[string]string{"token": token})
	}
}

var errInvalidCode = errors.New("invalid code")

func (d Deps) inTx(ctx context.Context, f func(*sql.Tx) error) error {
	tx, err := d.Store.DB.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	if err := f(tx); err != nil {
		tx.Rollback()
		return err
	}
	return tx.Commit()
}

// Require wraps a handler that needs a paired, not revoked car.
func (d Deps) Require(next func(http.ResponseWriter, *http.Request, Car)) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		auth := r.Header.Get("Authorization")
		token, ok := strings.CutPrefix(auth, "Bearer ")
		if !ok || strings.TrimSpace(token) == "" {
			httpx.Error(w, http.StatusUnauthorized, "unauthorized")
			return
		}
		var c Car
		err := d.Store.DB.QueryRowContext(r.Context(),
			`SELECT id, name FROM cars WHERE token_hash = ? AND revoked_at IS NULL`, secret.Hash(strings.TrimSpace(token))).
			Scan(&c.ID, &c.Name)
		if err != nil {
			httpx.Error(w, http.StatusUnauthorized, "unauthorized")
			return
		}
		next(w, r, c)
	}
}
