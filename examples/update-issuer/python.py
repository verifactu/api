import json
import os
import urllib.error
import urllib.request

body = {
    "representation": {
        "status": "registered",
        "type": "direct",
        "document_ref": "REP-2026-118",
        "date": "2026-11-02",
    },
}

request = urllib.request.Request(
    "https://api.verifactu.com/v1/issuers/iss_01JDV6Q4M3T9X2Y8Z7W5K1N0PA",
    method="PATCH",
    data=json.dumps(body).encode(),
    headers={
        "Authorization": "Bearer " + os.environ["VERIFACTU_API_KEY"],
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
