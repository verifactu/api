# Verifactu hash (huella) and QR code: reference code in 8 languages

Standard-library code to compute the two values every VERI\*FACTU invoicing record needs, in Python, Node.js, PHP, Java, C#, Go, Ruby and Delphi. Every language is tested against the official examples published by the AEAT (Agencia Tributaria).

- **Hash (huella).** The SHA-256 of a `name=value` string joined with `&`, built from fixed fields of the record in a fixed order, encoded as UTF-8 and written as 64 uppercase hexadecimal characters. Each record carries the hash of the previous one, so any change breaks the chain from that point on.
- **QR code.** A URL of the AEAT verification service with four parameters (`nif`, `numserie`, `fecha`, `importe`), each URL-encoded in UTF-8 exactly like `java.net.URLEncoder.encode(value, "UTF-8")`. Draw the QR with any ISO/IEC 18004 generator at error correction level M.

Field names (`IDEmisorFactura`, `NumSerieFactura`, `Huella`, `FechaHoraHusoGenRegistro`...) and QR parameters stay in Spanish: they are the names defined by the AEAT specification and they are part of the hashed string and of the URL.

## Documentation

- Hash, step by step (Spanish): https://www.verifactu.com/desarrolladores/huella/
- QR code, step by step (Spanish): https://www.verifactu.com/desarrolladores/codigo-qr/
- AEAT: [hash specification (PDF)](https://www.agenciatributaria.es/static_files/AEAT_Desarrolladores/EEDD/IVA/VERI-FACTU/Veri-Factu_especificaciones_huella_hash_registros.pdf)
- AEAT: [QR specification and verification service (PDF)](https://www.agenciatributaria.es/static_files/AEAT_Desarrolladores/EEDD/IVA/VERI-FACTU/DetalleEspecificacTecnCodigoQRfactura.pdf) and [QR characteristics page](https://sede.agenciatributaria.gob.es/Sede/iva/sistemas-informaticos-facturacion-verifactu/informacion-tecnica/caracteristicas-qr-especificaciones-servicio-cotejo-factura.html)
- AEAT: [non-VERI\*FACTU validation service (PDF)](https://www.agenciatributaria.es/static_files/AEAT_Desarrolladores/EEDD/IVA/VERI-FACTU/Descripcion_ServicioWeb_ValidacionNoVerifactu.pdf) and [signature examples (ZIP)](https://www.agenciatributaria.es/static_files/AEAT_Desarrolladores/EEDD/IVA/VERI-FACTU/Espec-Tecnicas/AnexosEjemplosFirmaRegFact.zip), source of four of the hash vectors

## Files

| Language | Hash | QR | Test harness |
|---|---|---|---|
| Python | `hash.py` | `qr.py` | `if __name__ == "__main__"` block |
| Node.js | `hash.mjs` | `qr.mjs` | code after `// <<< doc` |
| PHP | `hash.php` | `qr.php` | code after `// <<< doc` |
| Java | `Hash.java` | `Qr.java` | classes `HashTest` / `QrTest` + `MiniJson.java` |
| C# | `Hash.cs` | `Qr.cs` | `dotnet/Tests.csproj` + `dotnet/Tests.cs` |
| Go | `hash.go` | `qr.go` | `test_hash.go`, `test_qr.go` |
| Ruby | `hash.rb` | `qr.rb` | `if __FILE__ == $PROGRAM_NAME` block |
| Delphi | `hash.dpr` | `qr.dpr` | program after `// <<< doc` + `VectorReader.pas` |

The code between the `>>> doc` and `<<< doc` markers of each file is the code shown on the website, byte for byte; the rest of the file is the test. `vectors.json` holds the test vectors.

Function names: `compute_hash(names, values)` / `hash_input(names, values)` with `REGISTRATION_FIELDS` or `CANCELLATION_FIELDS`, and `qr_url(nif, numserie, fecha, importe, verifiable, production)` / `encode_param(value)`, in the naming style of each language (`computeHash`, `ComputeHash`, `qrUrl`, `QrUrl`, `QRURL`...). For example, in Python:

```python
compute_hash(REGISTRATION_FIELDS, ["89890001K", "12345678/G33", "01-01-2024", "F1", "12.35", "123.45", "", "2024-01-01T19:20:30+01:00"])
# 3C464DAF61ACB827C65FDA19F352A4E3BDC2C640E9E9FC4CC058073F38F12F60

qr_url("89890001K", "12345678-G33", "01-09-2024", "241.4", verifiable=True, production=False)
# https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR?nif=89890001K&numserie=12345678-G33&fecha=01-09-2024&importe=241.4
```

For event records (`RegistroEvento`), call the same hash function with the event field names: `NIF`, `ID`, `IdSistemaInformatico`, `Version`, `NumeroInstalacion`, `NIF`, `TipoEvento`, `HuellaEvento`, `FechaHoraHusoGenEvento`, in that order.

## Running the tests

All languages at once, from this folder (Python, PHP, Node.js and Java use the local toolchain; Java falls back to Docker if there is no `javac` 17+; C#, Go, Ruby and Delphi run in Docker containers removed after each run):

```bash
./run_all.sh            # summary table, exits 1 if anything fails
VERBOSE=1 ./run_all.sh  # plus the full output of every language
```

One language at a time, from this folder:

| Language | Hash | QR |
|---|---|---|
| Python 3.10+ | `python3 hash.py` | `python3 qr.py` |
| Node.js | `node hash.mjs` | `node qr.mjs` |
| PHP 8.1+ | `php hash.php` | `php qr.php` |
| Java 17+ | `javac -d out Hash.java MiniJson.java && java -cp out HashTest vectors.json` | `javac -d out Qr.java MiniJson.java && java -cp out QrTest vectors.json` |
| C# (.NET 8 SDK) | `cd dotnet && dotnet build -c Release && dotnet bin/Release/net8.0/Tests.dll hash ../vectors.json` | same, with `qr` instead of `hash` |
| Go | `go run hash.go test_hash.go vectors.json` | `go run qr.go test_qr.go vectors.json` |
| Ruby | `ruby hash.rb` | `ruby qr.rb` |
| Delphi | build `hash.dpr` (with `VectorReader.pas`) as a console app, run `hash vectors.json` | build `qr.dpr`, run `qr vectors.json` |

## Results

Every language reproduces the official AEAT vectors. Output of `./run_all.sh`:

```
language hash     derived    guards   qr     QR encode   toolchain
python   7/7      3/3        1/1      5/5    96/96       Python 3.12.3  PASS
node     7/7      3/3        1/1      5/5    96/96       Node v22.22.2  PASS
php      7/7      3/3        2/2      5/5    96/96       PHP 8.3.6  PASS
java     7/7      3/3        1/1      5/5    96/96       openjdk version "21.0.13.1" 2026-11-17  PASS
csharp   7/7      3/3        1/1      5/5    96/96       .NET SDK 8.0.428  PASS
go       7/7      3/3        2/2      5/5    96/96       go1.24.13  PASS
ruby     7/7      3/3        2/2      5/5    96/96       Ruby 3.3.14  PASS
delphi   7/7      3/3        1/1      5/5    96/96       Free Pascal 3.2.2, Delphi mode  PASS
delphi: sha256 compat: 4/4
```

- **hash**: the 7 hash examples published by the AEAT (hash specification 6.1, 6.2 and 6.3; the signature example `ejemploRegistro.xml`; three examples of the non-VERI\*FACTU validation service, where the AEAT returns the string it used and the hash it computed).
- **derived**: 3 trimming vectors that are **ours, not published by the AEAT** (see below).
- **guards**: input checks (a different number of values and fields; in PHP, Go and Ruby also a string that is not valid UTF-8).
- **qr**: the 5 URLs of the QR specification (the encoding example of section 4 and the four examples of section 8).
- **QR encode**: the encoding function on the 95 printable ASCII characters (32 to 126) and on `ñÁ€😀` (2, 3 and 4 UTF-8 bytes), compared with `enc_reference.py`, which applies the `java.net.URLEncoder` rules character by character. In Java the function is `URLEncoder.encode` itself.

## Trimming rule

The specification says to remove «los espacios al inicio y al final» (spaces at the start and the end), and its Java example uses `String.trim()`, which removes every character with code 0 to 32 from both ends: space, tab, carriage return, line feed and the other control characters. It does not remove a non-breaking space (U+00A0) and it keeps everything inside the value. All 8 languages trim exactly like that.

The AEAT publishes no example with those characters, so `vectors.json` adds 3 vectors marked `"derived": true`. Their expected hash was computed with the semantics of the official Java example (`String.trim()` and SHA-256), not with this code. Two of them reduce to the official hashes 6.1 and 6.3 once the control characters at the ends are removed; the third checks that a non-breaking space and an inner tab are kept.

## Delphi

The Delphi code targets Delphi 10 Seattle or later (`THashSHA2` in `System.Hash`). It has been verified with Free Pascal 3.2 in Delphi mode, not with a Delphi compiler. Free Pascal does not ship `System.Hash`, so `fpc/system.hash.pas` is a compatibility unit used only for that check: it implements the part of `THashSHA2` the code uses (a SHA-256 per FIPS 180-4), and `fpc/sha256_test.dpr` checks it against the FIPS 180-4 examples before every run. In Delphi, use the RTL `System.Hash` and leave the `fpc` folder out. The QR code only needs `System.SysUtils`.

## Questions

Ask in [GitHub Discussions](https://github.com/verifactu/api/discussions).
