import os
import urllib.error
import urllib.request

request = urllib.request.Request(
    "https://api.verifactu.com/v1/issuers/iss_01JDV6Q4M3T9X2Y8Z7W5K1N0PA/records?invoice_number=A-2026-0001",
    method="GET",
    headers={
        "Authorization": "Bearer " + os.environ["VERIFACTU_API_KEY"],
    },
)
try:
    with urllib.request.urlopen(request) as response:
        print(response.status)
        print(response.read().decode())
except urllib.error.HTTPError as e:
    print(e.code)
    print(e.read().decode())
