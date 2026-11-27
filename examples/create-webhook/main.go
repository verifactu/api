package main

import (
	"fmt"
	"io"
	"net/http"
	"os"
	"strings"
)

func main() {
	body := `{
  "url": "https://platform.example.com/webhooks/verifactu",
  "events": [
    "record.accepted",
    "record.rejected",
    "issuer.blocked"
  ]
}`
	request, err := http.NewRequest("POST", "https://api.verifactu.com/v1/webhooks", strings.NewReader(body))
	if err != nil {
		panic(err)
	}
	request.Header.Set("Authorization", "Bearer "+os.Getenv("VERIFACTU_API_KEY"))
	request.Header.Set("Idempotency-Key", "main-webhook")
	request.Header.Set("Content-Type", "application/json")
	response, err := http.DefaultClient.Do(request)
	if err != nil {
		panic(err)
	}
	defer response.Body.Close()
	data, err := io.ReadAll(response.Body)
	if err != nil {
		panic(err)
	}
	fmt.Println(response.StatusCode)
	fmt.Println(string(data))
}
