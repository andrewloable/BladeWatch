// Package config reads the share server's settings from the environment. Nothing is defaulted that
// would name a real host: PUBLIC_BASE_URL and ADMIN_PASSWORD are required.
package config

import (
	"errors"
	"fmt"
	"net/url"
	"strings"
)

// Config is the share server's runtime configuration.
type Config struct {
	// PublicBaseURL is the origin viewers and the car use, e.g. https://share.example.com. Viewer
	// links are built from it. No trailing slash.
	PublicBaseURL string
	// AdminPassword guards the LAN-only admin page.
	AdminPassword string
	// DBPath is the SQLite file.
	DBPath string
	// PublicAddr is the listener the tunnel reaches; AdminAddr the LAN-only one.
	PublicAddr string
	AdminAddr  string
}

// MinPasswordLen is the shortest admin password accepted.
const MinPasswordLen = 8

// Load reads the configuration through getenv (os.Getenv in production).
func Load(getenv func(string) string) (Config, error) {
	c := Config{
		PublicBaseURL: strings.TrimRight(strings.TrimSpace(getenv("PUBLIC_BASE_URL")), "/"),
		AdminPassword: getenv("ADMIN_PASSWORD"),
		DBPath:        orDefault(getenv("DB_PATH"), "/data/share.db"),
		PublicAddr:    orDefault(getenv("PUBLIC_ADDR"), ":8080"),
		AdminAddr:     orDefault(getenv("ADMIN_ADDR"), ":8081"),
	}
	if c.PublicBaseURL == "" {
		return c, errors.New("PUBLIC_BASE_URL is required (e.g. https://share.example.com)")
	}
	u, err := url.Parse(c.PublicBaseURL)
	if err != nil || u.Host == "" || (u.Path != "" && u.Path != "/") || u.RawQuery != "" || u.Fragment != "" {
		return c, fmt.Errorf("PUBLIC_BASE_URL must be an origin like https://share.example.com, got %q", c.PublicBaseURL)
	}
	if u.Scheme != "https" && !(u.Scheme == "http" && isLocalhost(u.Hostname())) {
		return c, errors.New("PUBLIC_BASE_URL must use https (http only for localhost testing)")
	}
	if len(c.AdminPassword) < MinPasswordLen {
		return c, fmt.Errorf("ADMIN_PASSWORD is required, at least %d characters", MinPasswordLen)
	}
	if c.PublicAddr == c.AdminAddr {
		return c, errors.New("PUBLIC_ADDR and ADMIN_ADDR must differ: the admin page must not be on the tunnelled port")
	}
	return c, nil
}

func orDefault(v, d string) string {
	if strings.TrimSpace(v) == "" {
		return d
	}
	return v
}

func isLocalhost(h string) bool { return h == "localhost" || h == "127.0.0.1" || h == "::1" }
