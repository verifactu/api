curl -sS "https://api.verifactu.com/v1/webhooks" \
  -H "Authorization: Bearer $VERIFACTU_API_KEY" \
  -w '\n%{http_code}\n'
