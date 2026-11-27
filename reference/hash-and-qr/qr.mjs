// >>> doc
const QR_BASES = {
  verifiable: {
    test: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR?',
    production: 'https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQR?',
  },
  notVerifiable: {
    test: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQRNoVerifactu?',
    production: 'https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQRNoVerifactu?',
  },
};

export function encodeParam(value) {
  // Same as java.net.URLEncoder.encode(value, "UTF-8"):
  // keeps letters, digits and . - * _ ; space becomes "+"
  return encodeURIComponent(value)
    .replace(/[!'()~]/g, (c) => '%' + c.charCodeAt(0).toString(16).toUpperCase())
    .replace(/%20/g, '+');
}

export function qrUrl(nif, numserie, fecha, importe, { verifiable = true, production = true } = {}) {
  const base = QR_BASES[verifiable ? 'verifiable' : 'notVerifiable'][production ? 'production' : 'test'];
  return `${base}nif=${encodeParam(nif)}&numserie=${encodeParam(numserie)}`
    + `&fecha=${encodeParam(fecha)}&importe=${encodeParam(importe)}`;
}
// <<< doc

// Test against the official vectors in vectors.json (not part of the published code).
import { readFileSync } from 'node:fs';
if (process.argv[2] === '--enc') {
  for (let c = 32; c < 127; c++) console.log(encodeParam(String.fromCharCode(c)));
  console.log(encodeParam('ñÁ€😀'));
  process.exit(0);
}
const vectors = JSON.parse(readFileSync(new URL('./vectors.json', import.meta.url), 'utf8')).qr;
let ok = 0;
for (const v of vectors) {
  const u = qrUrl(...v.inputs, { verifiable: v.verifiable, production: v.production });
  const res = u === v.expected ? 'OK' : 'FAIL';
  if (res === 'OK') ok++;
  console.log(`[${res}] ${v.id}: ${u}`);
}
console.log(`node qr: ${ok}/${vectors.length}`);
process.exit(ok === vectors.length ? 0 : 1);
