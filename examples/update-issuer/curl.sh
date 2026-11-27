curl -sS -X PATCH "https://api.verifactu.com/v1/issuers/iss_01JDV6Q4M3T9X2Y8Z7W5K1N0PA" \
  -H "Authorization: Bearer $VERIFACTU_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "representation": {
      "status": "registered",
      "type": "direct",
      "document_ref": "REP-2026-118",
      "date": "2026-11-02"
    }
  }' \
  -w '\n%{http_code}\n'
