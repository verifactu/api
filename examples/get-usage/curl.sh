curl -sS "https://api.verifactu.com/v1/usage?from=2026-11-01&to=2026-11-30" \
  -H "Authorization: Bearer $VERIFACTU_API_KEY" \
  -w '\n%{http_code}\n'
