curl -sS -X POST "https://api.verifactu.com/v1/webhooks" \
  -H "Authorization: Bearer $VERIFACTU_API_KEY" \
  -H "Idempotency-Key: main-webhook" \
  -H "Content-Type: application/json" \
  -d '{
    "url": "https://platform.example.com/webhooks/verifactu",
    "events": [
      "record.accepted",
      "record.rejected",
      "issuer.blocked"
    ]
  }' \
  -w '\n%{http_code}\n'
