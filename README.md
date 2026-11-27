# Verifactu API

REST API to generate, chain and submit Spain's **VERI\*FACTU** invoicing records to the AEAT (Agencia Tributaria).

Your software sends the data of each invoice as JSON **before issuing it**. The API returns the record hash (huella) and the QR code right away, chains the record with the previous one of the same issuer, and submits it to the AEAT with retries and flow control. You get the AEAT result by webhook or by query.

It works for any company or program that issues invoices with its own software: your own invoicing, or your customers' if you invoice on their behalf.

> **Status:** closed beta on the **AEAT test environment**. QR codes generated in the beta are not valid for real invoices. Join the waiting list at **https://www.verifactu.com/api/**.

## Documentation

- Docs (Spanish): https://www.verifactu.com/api/
- Quick start: https://www.verifactu.com/api/inicio-rapido/
- OpenAPI 3.1 contract: [`openapi.yaml`](openapi.yaml)
- Postman collection: [`verifactu-api.postman_collection.json`](verifactu-api.postman_collection.json)
- Error codes: https://www.verifactu.com/api/errores/

## Quick example

Create an issuer (a NIF that issues invoices):

```bash
curl -sS -X POST "https://api.verifactu.com/v1/issuers" \
  -H "Authorization: Bearer $VERIFACTU_API_KEY" \
  -H "Idempotency-Key: issuer-customer-1042" \
  -H "Content-Type: application/json" \
  -d '{
    "nif": "89890001K",
    "legal_name": "Tienda Ejemplo SL",
    "reference": "customer-1042",
    "user_ref": "user-77",
    "issuance_model": "own"
  }'
```

Then send its records to `POST /v1/issuers/{id}/records`. Every operation has runnable examples in cURL, Python, Node.js, PHP, Java, C#, Go, Ruby and Delphi in [`examples/`](examples/).

## Client libraries

Thin clients that handle the key, the `Idempotency-Key`, retries, errors, pagination and webhook signatures. Not yet published to the package registries: install them from GitHub as each README explains.

| Language | Repository |
|---|---|
| Python | [verifactu/verifactu-python](https://github.com/verifactu/verifactu-python) |
| Node.js and TypeScript | [verifactu/verifactu-node](https://github.com/verifactu/verifactu-node) |
| PHP | [verifactu/verifactu-php](https://github.com/verifactu/verifactu-php) |
| Java | [verifactu/verifactu-java](https://github.com/verifactu/verifactu-java) |
| .NET | [verifactu/verifactu-dotnet](https://github.com/verifactu/verifactu-dotnet) |
| Go | [verifactu/verifactu-go](https://github.com/verifactu/verifactu-go) |
| Ruby | [verifactu/verifactu-ruby](https://github.com/verifactu/verifactu-ruby) |
| Delphi | [verifactu/verifactu-delphi](https://github.com/verifactu/verifactu-delphi) |

## Hash and QR reference code

If you build the records yourself, [`reference/hash-and-qr/`](reference/hash-and-qr/) has standard-library code for the record hash (huella) and the QR URL in Python, Node.js, PHP, Java, C#, Go, Ruby and Delphi, tested against the official AEAT examples, with a runner that checks all languages at once.

## Using the Postman collection

1. Import `verifactu-api.postman_collection.json` in Postman.
2. Set the collection variable `apiKey` to your key (`baseUrl` defaults to `https://api.verifactu.com/v1`).
3. Every POST already sends a fresh `Idempotency-Key`.

## Versioning

The API is versioned in the URL (`/v1`). Changes inside a version are additive: new fields, new enum values and new event types may appear, so clients must accept values they don't know. Breaking changes only ship in a new version, announced in advance. See [`CHANGELOG.md`](CHANGELOG.md).

## Questions

Ask in [GitHub Discussions](https://github.com/verifactu/api/discussions). Bugs in the contract or the Postman collection: open an [issue](https://github.com/verifactu/api/issues).

## License

The contract, the Postman collection, the examples and the reference code in this repository are released under the [MIT License](LICENSE).
