"""Reference encoder (re-implements java.net.URLEncoder rules char by char) for cross-checking."""
SAFE = set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.-*_")
def java_urlencode(s):
    return "".join(ch if ch in SAFE else "+" if ch == " " else "".join("%{:02X}".format(b) for b in ch.encode("utf-8")) for ch in s)
for c in range(32, 127):
    print(java_urlencode(chr(c)))
print(java_urlencode("ñÁ€😀"))
