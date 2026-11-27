# Examples

One folder per API operation, the same code shown in the docs (https://www.verifactu.com/api/), in cURL, Python, Node.js, PHP, Java, C#, Go, Ruby and Delphi. Every example was run against the API before being published. They use only each language's standard library and plain HTTP (no SDK).

Set your key first:

```bash
export VERIFACTU_API_KEY=vf_test_...
```

Ids such as `iss_…`, `rec_…`, `wh_…` and `dlv_…` in the examples are sample values: replace them with the ids your own calls return.

| Language | Run |
|---|---|
| cURL | `sh curl.sh` |
| Python 3 | `python3 python.py` |
| Node.js 18+ | `node node.mjs` |
| PHP 8 (curl extension) | `php php.php` |
| Java 21 | `java CreateIssuer.java` (single-file launch; the file name matches the class) |
| C# (.NET 8) | `dotnet run` in a console project that contains `csharp.cs` |
| Go 1.22+ | `go run main.go` |
| Ruby 3 | `ruby ruby.rb` |
| Delphi 10 Seattle or later | compile `delphi.dpr` (tested with Free Pascal 3.2 in Delphi mode) |

`verify-signature/` shows how to verify the `Verifactu-Signature` header of a webhook in each language.

Folders:

| Folder | Operation |
|---|---|
| `create-issuer` | `POST /v1/issuers` |
| `list-issuers` | `GET /v1/issuers` |
| `get-issuer` | `GET /v1/issuers/{id}` |
| `update-issuer` | `PATCH /v1/issuers/{id}` |
| `create-records` | `POST /v1/issuers/{id}/records` |
| `get-record` | `GET /v1/records/{id}` |
| `list-records` | `GET /v1/issuers/{id}/records` |
| `get-usage` | `GET /v1/usage` |
| `create-webhook` | `POST /v1/webhooks` |
| `list-webhooks` | `GET /v1/webhooks` |
| `delete-webhook` | `DELETE /v1/webhooks/{id}` |
| `list-deliveries` | `GET /v1/webhooks/{id}/deliveries` |
| `redeliver` | `POST /v1/webhooks/deliveries/{id}/redeliver` |
| `verify-signature` | webhook signature check |
