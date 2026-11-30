// Package store is the share server's SQLite database: forward-only migrations behind a
// schema_version table, opened with WAL and foreign keys. Pure Go (modernc.org/sqlite), no cgo.
package store

import (
	"context"
	"database/sql"
	"fmt"

	_ "modernc.org/sqlite"
)

// Store wraps the database.
type Store struct {
	DB *sql.DB
}

// migrations run in order; entry i moves the schema from version i to i+1. Never edit a released
// entry: append a new one.
var migrations = []string{
	`CREATE TABLE cars (
		id          INTEGER PRIMARY KEY,
		name        TEXT    NOT NULL,
		token_hash  BLOB    NOT NULL UNIQUE,
		created_at  INTEGER NOT NULL,
		revoked_at  INTEGER
	);
	CREATE TABLE pairing_codes (
		code_hash   BLOB    PRIMARY KEY,
		created_at  INTEGER NOT NULL,
		expires_at  INTEGER NOT NULL,
		used_at     INTEGER
	);
	CREATE TABLE shares (
		id              TEXT    PRIMARY KEY,
		car_id          INTEGER NOT NULL REFERENCES cars(id) ON DELETE CASCADE,
		created_at      INTEGER NOT NULL,
		trip_started_at INTEGER NOT NULL,
		last_update_at  INTEGER NOT NULL,
		distance_km     REAL    NOT NULL DEFAULT 0,
		speed_kmh       REAL    NOT NULL DEFAULT 0
	);
	CREATE INDEX shares_car ON shares(car_id);
	CREATE TABLE points (
		share_id   TEXT    NOT NULL REFERENCES shares(id) ON DELETE CASCADE,
		seq        INTEGER NOT NULL,
		t_ms       INTEGER NOT NULL,
		lat        REAL    NOT NULL,
		lon        REAL    NOT NULL,
		speed_kmh  REAL    NOT NULL DEFAULT 0,
		PRIMARY KEY (share_id, seq)
	);
	CREATE TABLE admin_sessions (
		id_hash     BLOB    PRIMARY KEY,
		expires_at  INTEGER NOT NULL
	);`,
}

// Open opens (creating if needed) the database at path and migrates it to the current schema.
// path ":memory:" gives a private in-memory database, for tests.
func Open(path string) (*Store, error) {
	dsn := "file:" + path + "?_pragma=foreign_keys(1)&_pragma=busy_timeout(5000)&_pragma=journal_mode(WAL)"
	if path == ":memory:" {
		dsn = "file::memory:?_pragma=foreign_keys(1)"
	}
	db, err := sql.Open("sqlite", dsn)
	if err != nil {
		return nil, err
	}
	// One connection: SQLite serialises writers anyway, and an in-memory database is per connection.
	db.SetMaxOpenConns(1)
	s := &Store{DB: db}
	if err := s.migrate(context.Background()); err != nil {
		db.Close()
		return nil, err
	}
	return s, nil
}

// Close closes the database.
func (s *Store) Close() error { return s.DB.Close() }

// Version is the current schema version.
func (s *Store) Version(ctx context.Context) (int, error) {
	var v int
	err := s.DB.QueryRowContext(ctx, `SELECT version FROM schema_version`).Scan(&v)
	return v, err
}

func (s *Store) migrate(ctx context.Context) error {
	if _, err := s.DB.ExecContext(ctx, `CREATE TABLE IF NOT EXISTS schema_version (version INTEGER NOT NULL)`); err != nil {
		return err
	}
	var n int
	if err := s.DB.QueryRowContext(ctx, `SELECT COUNT(*) FROM schema_version`).Scan(&n); err != nil {
		return err
	}
	if n == 0 {
		if _, err := s.DB.ExecContext(ctx, `INSERT INTO schema_version (version) VALUES (0)`); err != nil {
			return err
		}
	}
	v, err := s.Version(ctx)
	if err != nil {
		return err
	}
	for ; v < len(migrations); v++ {
		tx, err := s.DB.BeginTx(ctx, nil)
		if err != nil {
			return err
		}
		if _, err := tx.ExecContext(ctx, migrations[v]); err != nil {
			tx.Rollback()
			return fmt.Errorf("migration %d: %w", v+1, err)
		}
		if _, err := tx.ExecContext(ctx, `UPDATE schema_version SET version = ?`, v+1); err != nil {
			tx.Rollback()
			return err
		}
		if err := tx.Commit(); err != nil {
			return err
		}
	}
	return nil
}
