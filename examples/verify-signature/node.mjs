// >>> doc
import { createHmac, timingSafeEqual } from "node:crypto";

// header: Verifactu-Signature; body: the raw request body, exactly as received (Buffer)
function signatureIsValid(secret, header, body, now = Date.now() / 1000) {
  const parts = Object.fromEntries(header.split(",").map((p) => p.split("=", 2)));
  const t = parts.t ?? "";
  const v1 = Buffer.from(parts.v1 ?? "", "utf8");
  if (!/^\d+$/.test(t) || Math.abs(now - Number(t)) > 300) return false;
  const expected = Buffer.from(
    createHmac("sha256", secret).update(`${t}.`).update(body).digest("hex"), "utf8");
  return v1.length === expected.length && timingSafeEqual(v1, expected);
}
// <<< doc

const { WEBHOOK_SECRET: s, SIGNATURE_HEADER: h, WEBHOOK_BODY: b, NOW: t } = process.env;
const body = Buffer.from(b, "utf8");
const n = Number(t);
console.log(`valid=${signatureIsValid(s, h, body, n)} tampered=${signatureIsValid(s, h, Buffer.concat([body, Buffer.from(" ")]), n)} expired=${signatureIsValid(s, h, body, n + 301)}`);
