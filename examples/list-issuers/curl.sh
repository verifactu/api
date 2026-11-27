curl -sS "https://api.verifactu.com/v1/issuers?nif=89890001K" \
  -H "Authorization: Bearer $VERIFACTU_API_KEY" \
  -w '\n%{http_code}\n'
