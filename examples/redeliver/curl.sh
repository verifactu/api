curl -sS -X POST "https://api.verifactu.com/v1/webhooks/deliveries/dlv_418/redeliver" \
  -H "Authorization: Bearer $VERIFACTU_API_KEY" \
  -H "Idempotency-Key: redeliver-dlv-418" \
  -w '\n%{http_code}\n'
