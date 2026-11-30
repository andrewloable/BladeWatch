// Package ratelimit is a fixed-window counter per key (a client IP), in memory. Small and good
// enough for one owner's server; it forgets everything on restart.
package ratelimit

import (
	"sync"
	"time"
)

// Limiter allows up to Max events per key per Window.
type Limiter struct {
	Max    int
	Window time.Duration
	Now    func() time.Time

	mu   sync.Mutex
	seen map[string]*bucket
}

type bucket struct {
	start time.Time
	n     int
}

// New returns a limiter of max events per window.
func New(max int, window time.Duration) *Limiter {
	return &Limiter{Max: max, Window: window, Now: time.Now, seen: map[string]*bucket{}}
}

// Allow records an event for key and reports whether it is within the limit.
func (l *Limiter) Allow(key string) bool {
	l.mu.Lock()
	defer l.mu.Unlock()
	now := l.Now()
	b := l.seen[key]
	if b == nil || now.Sub(b.start) >= l.Window {
		if len(l.seen) > 10_000 {
			l.prune(now)
		}
		b = &bucket{start: now}
		l.seen[key] = b
	}
	b.n++
	return b.n <= l.Max
}

// Blocked reports whether key is over the limit, without recording an event.
func (l *Limiter) Blocked(key string) bool {
	l.mu.Lock()
	defer l.mu.Unlock()
	b := l.seen[key]
	return b != nil && l.Now().Sub(b.start) < l.Window && b.n >= l.Max
}

func (l *Limiter) prune(now time.Time) {
	for k, b := range l.seen {
		if now.Sub(b.start) >= l.Window {
			delete(l.seen, k)
		}
	}
}
