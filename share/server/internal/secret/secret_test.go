package secret

import "testing"

func TestTokenLengths(t *testing.T) {
	if n := len(Token(32)); n != 43 {
		t.Errorf("car token length %d", n)
	}
	if n := len(Token(16)); n != 22 {
		t.Errorf("share id length %d", n)
	}
	if Token(16) == Token(16) {
		t.Error("tokens repeat")
	}
}

func TestPairingCodeShapeAndNormalize(t *testing.T) {
	for i := 0; i < 200; i++ {
		c := PairingCode()
		if len(c) != 9 || c[4] != '-' {
			t.Fatalf("shape %q", c)
		}
		if NormalizeCode(c) == "" {
			t.Fatalf("own code not accepted: %q", c)
		}
	}
	if NormalizeCode("abcd-2345") != "ABCD2345" || NormalizeCode("ABCD 2345") != "ABCD2345" {
		t.Error("normalize")
	}
	for _, bad := range []string{"", "ABCD234", "ABCD23456", "ABCD-1234" /* 1 not in alphabet */, "ABCD-O234"} {
		if NormalizeCode(bad) != "" {
			t.Errorf("accepted %q", bad)
		}
	}
}
