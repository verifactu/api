# >>> doc
import hashlib

REGISTRATION_FIELDS = ("IDEmisorFactura", "NumSerieFactura", "FechaExpedicionFactura",
                       "TipoFactura", "CuotaTotal", "ImporteTotal", "Huella",
                       "FechaHoraHusoGenRegistro")
CANCELLATION_FIELDS = ("IDEmisorFacturaAnulada", "NumSerieFacturaAnulada",
                       "FechaExpedicionFacturaAnulada", "Huella",
                       "FechaHoraHusoGenRegistro")
# Like String.trim() in the AEAT Java example: characters 0 to 32 (space, tab, CR, LF...)
TRIM_CHARS = "".join(map(chr, range(33)))


def hash_input(names, values):
    # name=value joined with "&"; value trimmed; missing or empty -> "name="
    # strict=True: error unless there is exactly one value per field (Python 3.10+)
    parts = []
    for name, value in zip(names, values, strict=True):
        v = "" if value is None else str(value).strip(TRIM_CHARS)
        parts.append(name + "=" + v)
    return "&".join(parts)


def compute_hash(names, values):
    text = hash_input(names, values)
    return hashlib.sha256(text.encode("utf-8")).hexdigest().upper()
# <<< doc


if __name__ == "__main__":
    # Test against the official vectors in vectors.json (not part of the published code).
    import json, os, sys
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "vectors.json")
    vectors = json.load(open(path, encoding="utf-8"))["hash"]
    ok = 0
    for v in vectors:
        names = REGISTRATION_FIELDS if v["type"] == "registration" else CANCELLATION_FIELDS
        h = compute_hash(names, v["fields"])
        res = "OK" if h == v["expected"] else "FAIL"
        ok += res == "OK"
        print(f"[{res}] {v['id']}: {h}")
    try:
        hash_input(REGISTRATION_FIELDS, ["89890001K"] * 7)
        print("[FAIL] guard: 7 values for 8 fields does not raise")
    except ValueError:
        print("[OK] guard: 7 values for 8 fields raises ValueError")
        ok += 1
    print(f"python hash: {ok}/{len(vectors) + 1}")
    sys.exit(0 if ok == len(vectors) + 1 else 1)
