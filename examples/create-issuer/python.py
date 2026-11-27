import json
import os
import urllib.error
import urllib.request

body = {
    "nif": "89890001K",
    "legal_name": "Tienda Ejemplo SL",
    "reference": "customer-1042",
    "user_ref": "user-77",
    "issuance_model": "own",
}

request = urllib.request.Request(
    "https://api.verifactu.com/v1/issuers",
    method="POST",
    data=json.dumps(body).encode(),
    headers={
        "Authorization": "Bearer " + os.environ["VERIFACTU_API_KEY"],
        "Idempotency-Key": "issuer-customer-1042",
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
