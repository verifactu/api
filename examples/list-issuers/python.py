import os
import urllib.error
import urllib.request

request = urllib.request.Request(
    "https://api.verifactu.com/v1/issuers?nif=89890001K",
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
