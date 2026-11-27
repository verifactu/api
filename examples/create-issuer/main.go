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
  "nif": "89890001K",
  "legal_name": "Tienda Ejemplo SL",
  "reference": "customer-1042",
  "user_ref": "user-77",
  "issuance_model": "own"
}`
	request, err := http.NewRequest("POST", "https://api.verifactu.com/v1/issuers", strings.NewReader(body))
	if err != nil {
		panic(err)
	}
	request.Header.Set("Authorization", "Bearer "+os.Getenv("VERIFACTU_API_KEY"))
	request.Header.Set("Idempotency-Key", "issuer-customer-1042")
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
