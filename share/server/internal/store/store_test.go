package store

import (
	"context"
	"path/filepath"
	"testing"
)

func TestMigrateCreatesEverything(t *testing.T) {
	s, err := Open(":memory:")
	if err != nil {
		t.Fatal(err)
	}
	defer s.Close()
	for _, table := range []string{"cars", "pairing_codes", "shares", "points", "admin_sessions"} {
		var n int
		if err := s.DB.QueryRow(`SELECT COUNT(*) FROM sqlite_master WHERE type='table' AND name=?`, table).Scan(&n); err != nil || n != 1 {
			t.Errorf("table %s missing (n=%d err=%v)", table, n, err)
		}
	}
	if v, _ := s.Version(context.Background()); v != len(migrations) {
		t.Errorf("version %d, want %d", v, len(migrations))
	}
}

// Reopening a migrated file must not run a migration again: a CREATE TABLE would fail.
func TestReopenDoesNotRemigrate(t *testing.T) {
	path := filepath.Join(t.TempDir(), "share.db")
	s, err := Open(path)
	if err != nil {
		t.Fatal(err)
	}
	s.Close()
	s2, err := Open(path)
	if err != nil {
		t.Fatalf("second open: %v", err)
	}
	defer s2.Close()
	if v, _ := s2.Version(context.Background()); v != len(migrations) {
		t.Errorf("version %d", v)
	}
}

func TestForeignKeysCascade(t *testing.T) {
	s, err := Open(":memory:")
	if err != nil {
		t.Fatal(err)
	}
	defer s.Close()
	mustExec := func(q string, a ...any) {
		if _, err := s.DB.Exec(q, a...); err != nil {
			t.Fatal(err)
		}
	}
	mustExec(`INSERT INTO cars (id, name, token_hash, created_at) VALUES (1, 'c', x'01', 0)`)
	mustExec(`INSERT INTO shares (id, car_id, created_at, trip_started_at, last_update_at) VALUES ('s', 1, 0, 0, 0)`)
	mustExec(`INSERT INTO points (share_id, seq, t_ms, lat, lon) VALUES ('s', 1, 0, 1, 1)`)
	mustExec(`DELETE FROM shares WHERE id = 's'`)
	var n int
	s.DB.QueryRow(`SELECT COUNT(*) FROM points`).Scan(&n)
	if n != 0 {
		t.Errorf("points survived their share: %d", n)
	}
}
