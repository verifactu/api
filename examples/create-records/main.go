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
  "records": [
    {
      "operation": "registration",
      "reference": "order-5531",
      "invoice_number": "A-2026-0001",
      "issue_date": "2026-11-27",
      "invoice_type": "F1",
      "description": "Venta de material de oficina",
      "recipients": [
        {
          "name": "Cliente Ejemplo SL",
          "nif": "89890002E"
        }
      ],
      "lines": [
        {
          "regime_key": "01",
          "qualification": "S1",
          "tax_rate": "21",
          "base": "100.00"
        }
      ],
      "total_tax_amount": "21.00",
      "total_amount": "121.00"
    }
  ]
}`
	request, err := http.NewRequest("POST", "https://api.verifactu.com/v1/issuers/iss_01JDV6Q4M3T9X2Y8Z7W5K1N0PA/records", strings.NewReader(body))
	if err != nil {
		panic(err)
	}
	request.Header.Set("Authorization", "Bearer "+os.Getenv("VERIFACTU_API_KEY"))
	request.Header.Set("Idempotency-Key", "order-5531")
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
