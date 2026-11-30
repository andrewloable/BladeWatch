// Package secret makes the random identifiers in API.md and hashes the ones stored server side.
package secret

import (
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"strings"
)

// Token is n random bytes as unpadded base64url: 32 bytes for a car token (43 chars), 16 for a
// share id (22 chars).
func Token(n int) string {
	b := make([]byte, n)
	if _, err := rand.Read(b); err != nil {
		panic("crypto/rand failed: " + err.Error()) // never happens on a working OS
	}
	return base64.RawURLEncoding.EncodeToString(b)
}

// Hash is SHA-256 of s: what the database stores in place of a token, code or session id.
func Hash(s string) []byte {
	h := sha256.Sum256([]byte(s))
	return h[:]
}

// CodeAlphabet has no 0/O, 1/I/L or U/V lookalikes, so a code read aloud or typed is unambiguous.
const CodeAlphabet = "23456789ABCDEFGHJKMNPQRSTVWXYZ"

// PairingCode is 8 random characters from CodeAlphabet, shown as XXXX-XXXX.
func PairingCode() string {
	b := make([]byte, 8)
	if _, err := rand.Read(b); err != nil {
		panic("crypto/rand failed: " + err.Error())
	}
	out := make([]byte, 0, 9)
	for i, v := range b {
		if i == 4 {
			out = append(out, '-')
		}
		// 256 % 30 != 0, so reject-sample to keep every character equally likely.
		for int(v) >= 240 {
			var x [1]byte
			rand.Read(x[:])
			v = x[0]
		}
		out = append(out, CodeAlphabet[int(v)%len(CodeAlphabet)])
	}
	return string(out)
}

// NormalizeCode upper-cases a typed code and drops dashes and spaces, so ABCD-2345, abcd2345 and
// "abcd 2345" are the same code. Returns "" for anything that is not 8 alphabet characters.
func NormalizeCode(s string) string {
	s = strings.ToUpper(strings.NewReplacer("-", "", " ", "").Replace(s))
	if len(s) != 8 {
		return ""
	}
	for _, c := range s {
		if !strings.ContainsRune(CodeAlphabet, c) {
			return ""
		}
	}
	return s
}
