# >>> doc
from urllib.parse import quote_plus

QR_BASES = {
    (True, False): "https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR?",
    (True, True): "https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQR?",
    (False, False): "https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQRNoVerifactu?",
    (False, True): "https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQRNoVerifactu?",
}


def encode_param(value):
    # Same as java.net.URLEncoder.encode(value, "UTF-8"):
    # keeps letters, digits and . - * _ ; space becomes "+"
    return quote_plus(value, safe="*", encoding="utf-8").replace("~", "%7E")


def qr_url(nif, numserie, fecha, importe, verifiable=True, production=True):
    base = QR_BASES[(verifiable, production)]
    return (base + "nif=" + encode_param(nif) + "&numserie=" + encode_param(numserie)
            + "&fecha=" + encode_param(fecha) + "&importe=" + encode_param(importe))
# <<< doc


if __name__ == "__main__":
    # Test against the official vectors in vectors.json (not part of the published code).
    import json, os, sys
    if sys.argv[1:] == ["--enc"]:
        for c in range(32, 127):
            print(encode_param(chr(c)))
        print(encode_param("ñÁ€😀"))
        sys.exit(0)
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "vectors.json")
    vectors = json.load(open(path, encoding="utf-8"))["qr"]
    ok = 0
    for v in vectors:
        u = qr_url(*v["inputs"], verifiable=v["verifiable"], production=v["production"])
        res = "OK" if u == v["expected"] else "FAIL"
        ok += res == "OK"
        print(f"[{res}] {v['id']}: {u}")
    print(f"python qr: {ok}/{len(vectors)}")
    sys.exit(0 if ok == len(vectors) else 1)
