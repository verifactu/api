import json
import os
import urllib.error
import urllib.request

body = {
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
                    "nif": "89890002E",
                },
            ],
            "lines": [
                {
                    "regime_key": "01",
                    "qualification": "S1",
                    "tax_rate": "21",
                    "base": "100.00",
                },
            ],
            "total_tax_amount": "21.00",
            "total_amount": "121.00",
        },
    ],
}

request = urllib.request.Request(
    "https://api.verifactu.com/v1/issuers/iss_01JDV6Q4M3T9X2Y8Z7W5K1N0PA/records",
    method="POST",
    data=json.dumps(body).encode(),
    headers={
        "Authorization": "Bearer " + os.environ["VERIFACTU_API_KEY"],
        "Idempotency-Key": "order-5531",
        "Content-Type": "application/json",
    },
)
try:
    with urllib.request.urlopen(request) as response:
        print(response.status)
        print(response.read().decode())
except urllib.error.HTTPError as e:
    print(e.code)
    print(e.read().decode())
