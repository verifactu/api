// Test against the official vectors in vectors.json (not part of the published code).
// Usage: go run qr.go test_qr.go vectors.json   (or --enc)
package main

import (
	"encoding/json"
	"fmt"
	"os"
)

func main() {
	if os.Args[1] == "--enc" {
		for c := 32; c < 127; c++ {
			fmt.Println(EncodeParam(string(rune(c))))
		}
		fmt.Println(EncodeParam("ñÁ€😀"))
		return
	}
	data, err := os.ReadFile(os.Args[1])
	if err != nil {
		panic(err)
	}
	var v struct {
		QR []struct {
			ID         string   `json:"id"`
			Verifiable bool     `json:"verifiable"`
			Production bool     `json:"production"`
			Inputs     []string `json:"inputs"`
			Expected   string   `json:"expected"`
		} `json:"qr"`
	}
	if err := json.Unmarshal(data, &v); err != nil {
		panic(err)
	}
	ok := 0
	for _, x := range v.QR {
		u := QRURL(x.Inputs[0], x.Inputs[1], x.Inputs[2], x.Inputs[3], x.Verifiable, x.Production)
		res := "FAIL"
		if u == x.Expected {
			res = "OK"
			ok++
		}
		fmt.Printf("[%s] %s: %s\n", res, x.ID, u)
	}
	fmt.Printf("go qr: %d/%d\n", ok, len(v.QR))
	if ok != len(v.QR) {
		os.Exit(1)
	}
}
