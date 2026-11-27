package main

import (
	"crypto/hmac"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"os"
	"strconv"
	"strings"
)

// >>> doc
// Needs: crypto/hmac, crypto/sha256, encoding/hex, strconv, strings
// header: Verifactu-Signature; body: the raw request body, exactly as received
func signatureIsValid(secret, header string, body []byte, now int64) bool {
	var t, v1 string
	for _, part := range strings.Split(header, ",") {
		if v, ok := strings.CutPrefix(part, "t="); ok {
			t = v
		}
		if v, ok := strings.CutPrefix(part, "v1="); ok {
			v1 = v
		}
	}
	seconds, err := strconv.ParseInt(t, 10, 64)
	if err != nil || now-seconds > 300 || seconds-now > 300 {
		return false
	}
	mac := hmac.New(sha256.New, []byte(secret))
	mac.Write([]byte(t + "."))
	mac.Write(body)
	return hmac.Equal([]byte(hex.EncodeToString(mac.Sum(nil))), []byte(v1))
}

// <<< doc

func main() {
	s, h, b := os.Getenv("WEBHOOK_SECRET"), os.Getenv("SIGNATURE_HEADER"), []byte(os.Getenv("WEBHOOK_BODY"))
	t, _ := strconv.ParseInt(os.Getenv("NOW"), 10, 64)
	fmt.Printf("valid=%v tampered=%v expired=%v\n", signatureIsValid(s, h, b, t), signatureIsValid(s, h, append(append([]byte{}, b...), ' '), t), signatureIsValid(s, h, b, t+301))
}
