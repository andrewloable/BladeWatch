package ratelimit

import (
	"testing"
	"time"
)

func TestWindow(t *testing.T) {
	now := time.Unix(0, 0)
	l := New(2, time.Minute)
	l.Now = func() time.Time { return now }
	if !l.Allow("a") || !l.Allow("a") {
		t.Fatal("first two refused")
	}
	if l.Allow("a") {
		t.Error("third allowed")
	}
	if !l.Allow("b") {
		t.Error("another key limited")
	}
	if !l.Blocked("a") {
		t.Error("not blocked")
	}
	now = now.Add(time.Minute)
	if l.Blocked("a") || !l.Allow("a") {
		t.Error("window did not reset")
	}
}
