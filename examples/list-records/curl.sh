curl -sS "https://api.verifactu.com/v1/issuers/iss_01JDV6Q4M3T9X2Y8Z7W5K1N0PA/records?invoice_number=A-2026-0001" \
  -H "Authorization: Bearer $VERIFACTU_API_KEY" \
  -w '\n%{http_code}\n'
