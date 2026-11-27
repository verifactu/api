import os
import urllib.error
import urllib.request

request = urllib.request.Request(
    "https://api.verifactu.com/v1/webhooks/deliveries/dlv_418/redeliver",
    method="POST",
    headers={
        "Authorization": "Bearer " + os.environ["VERIFACTU_API_KEY"],
        "Idempotency-Key": "redeliver-dlv-418",
    },
)
try:
    with urllib.request.urlopen(request) as response:
        print(response.status)
        print(response.read().decode())
except urllib.error.HTTPError as e:
    print(e.code)
    print(e.read().decode())
