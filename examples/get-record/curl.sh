curl -sS "https://api.verifactu.com/v1/records/rec_01JDV7A2B3C4D5E6F7G8H9J0KA" \
  -H "Authorization: Bearer $VERIFACTU_API_KEY" \
  -w '\n%{http_code}\n'
