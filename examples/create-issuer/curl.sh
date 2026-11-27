curl -sS -X POST "https://api.verifactu.com/v1/issuers" \
  -H "Authorization: Bearer $VERIFACTU_API_KEY" \
  -H "Idempotency-Key: issuer-customer-1042" \
  -H "Content-Type: application/json" \
  -d '{
    "nif": "89890001K",
    "legal_name": "Tienda Ejemplo SL",
    "reference": "customer-1042",
    "user_ref": "user-77",
    "issuance_model": "own"
  }' \
  -w '\n%{http_code}\n'
