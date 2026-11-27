// Test against the official vectors in vectors.json (not part of the published code).
// Usage: go run hash.go test_hash.go vectors.json
package main

import (
	"encoding/json"
	"fmt"
	"os"
)

func main() {
	data, err := os.ReadFile(os.Args[1])
	if err != nil {
		panic(err)
	}
	var v struct {
		Hash []struct {
			ID       string   `json:"id"`
			Type     string   `json:"type"`
			Fields   []string `json:"fields"`
			Expected string   `json:"expected"`
		} `json:"hash"`
	}
	if err := json.Unmarshal(data, &v); err != nil {
		panic(err)
	}
	ok := 0
	for _, x := range v.Hash {
		names := CancellationFields()
		if x.Type == "registration" {
			names = RegistrationFields()
		}
		h, err := ComputeHash(names, x.Fields)
		res := "FAIL"
		if err == nil && h == x.Expected {
			res = "OK"
			ok++
		}
		fmt.Printf("[%s] %s: %s\n", res, x.ID, h)
	}
	guards := []struct {
		desc   string
		values []string
	}{
		{"7 values for 8 fields", []string{"89890001K", "a", "b", "c", "d", "e", "f"}},
		{"ISO-8859-1 value (byte F1)", []string{"89890001K", "\xF1", "01-01-2024", "F1", "1", "1", "", "x"}},
	}
	for _, g := range guards {
		if _, err := HashInput(RegistrationFields(), g.values); err != nil {
			fmt.Printf("[OK] guard: %s returns an error\n", g.desc)
			ok++
		} else {
			fmt.Printf("[FAIL] guard: %s does not return an error\n", g.desc)
		}
	}
	total := len(v.Hash) + len(guards)
	fmt.Printf("go hash: %d/%d\n", ok, total)
	if ok != total {
		os.Exit(1)
	}
}
