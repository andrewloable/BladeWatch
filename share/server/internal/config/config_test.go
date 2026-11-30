package config

import (
	"strings"
	"testing"
)

func env(m map[string]string) func(string) string { return func(k string) string { return m[k] } }

func valid() map[string]string {
	return map[string]string{"PUBLIC_BASE_URL": "https://share.example.com/", "ADMIN_PASSWORD": "correct-horse"}
}

func TestDefaultsAndTrailingSlash(t *testing.T) {
	c, err := Load(env(valid()))
	if err != nil {
		t.Fatal(err)
	}
	if c.PublicBaseURL != "https://share.example.com" {
		t.Errorf("trailing slash kept: %q", c.PublicBaseURL)
	}
	if c.DBPath != "/data/share.db" || c.PublicAddr != ":8080" || c.AdminAddr != ":8081" {
		t.Errorf("defaults: %+v", c)
	}
}

func TestRejects(t *testing.T) {
	cases := map[string]func(m map[string]string){
		"missing url":      func(m map[string]string) { delete(m, "PUBLIC_BASE_URL") },
		"missing password": func(m map[string]string) { delete(m, "ADMIN_PASSWORD") },
		"short password":   func(m map[string]string) { m["ADMIN_PASSWORD"] = "short" },
		"plain http":       func(m map[string]string) { m["PUBLIC_BASE_URL"] = "http://share.example.com" },
		"with a path":      func(m map[string]string) { m["PUBLIC_BASE_URL"] = "https://example.com/share" },
		"same ports":       func(m map[string]string) { m["ADMIN_ADDR"] = ":8080" },
		"no host":          func(m map[string]string) { m["PUBLIC_BASE_URL"] = "https://" },
	}
	for name, mutate := range cases {
		m := valid()
		mutate(m)
		if _, err := Load(env(m)); err == nil {
			t.Errorf("%s: accepted", name)
		}
	}
}

func TestHTTPOnlyForLocalhost(t *testing.T) {
	m := valid()
	m["PUBLIC_BASE_URL"] = "http://localhost:8080"
	if _, err := Load(env(m)); err != nil {
		t.Errorf("localhost http refused: %v", err)
	}
}

func TestPasswordNotEchoedInErrors(t *testing.T) {
	m := valid()
	m["PUBLIC_BASE_URL"] = "ftp://x"
	_, err := Load(env(m))
	if err == nil || strings.Contains(err.Error(), "correct-horse") {
		t.Errorf("error leaks the password or is nil: %v", err)
	}
}
