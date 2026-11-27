# >>> doc
import hashlib
import hmac
import time


def signature_is_valid(secret, header, body, now=None):
    """header: Verifactu-Signature; body: the raw request body, exactly as received (bytes)."""
    parts = dict(p.split("=", 1) for p in header.split(",") if "=" in p)
    t, v1 = parts.get("t", ""), parts.get("v1", "")
    if not t.isdigit() or abs((now or time.time()) - int(t)) > 300:
        return False
    expected = hmac.new(secret.encode(), t.encode() + b"." + body, hashlib.sha256).hexdigest()
    return hmac.compare_digest(expected, v1)
# <<< doc

import os  # noqa: E402 (test harness only)

if __name__ == "__main__":
    s, h, b, t = (os.environ[k] for k in ("WEBHOOK_SECRET", "SIGNATURE_HEADER", "WEBHOOK_BODY", "NOW"))
    b, t = b.encode(), int(t)
    print("valid=%s tampered=%s expired=%s" % tuple(str(x).lower() for x in (
        signature_is_valid(s, h, b, t), signature_is_valid(s, h, b + b" ", t), signature_is_valid(s, h, b, t + 301))))
