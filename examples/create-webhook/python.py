import json
import os
import urllib.error
import urllib.request

body = {
    "url": "https://platform.example.com/webhooks/verifactu",
    "events": ["record.accepted", "record.rejected", "issuer.blocked"],
}

request = urllib.request.Request(
    "https://api.verifactu.com/v1/webhooks",
    method="POST",
    data=json.dumps(body).encode(),
    headers={
        "Authorization": "Bearer " + os.environ["VERIFACTU_API_KEY"],
        "Idempotency-Key": "main-webhook",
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
