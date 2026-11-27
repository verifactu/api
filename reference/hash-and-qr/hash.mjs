// >>> doc
import { createHash } from 'node:crypto';

export const REGISTRATION_FIELDS = ['IDEmisorFactura', 'NumSerieFactura', 'FechaExpedicionFactura',
  'TipoFactura', 'CuotaTotal', 'ImporteTotal', 'Huella', 'FechaHoraHusoGenRegistro'];
export const CANCELLATION_FIELDS = ['IDEmisorFacturaAnulada', 'NumSerieFacturaAnulada',
  'FechaExpedicionFacturaAnulada', 'Huella', 'FechaHoraHusoGenRegistro'];

export function hashInput(names, values) {
  // name=value joined with "&"; value trimmed; missing or empty -> "name="
  // Trimmed like String.trim() in the AEAT Java example: characters 0 to 32 at both ends
  if (names.length !== values.length) {
    throw new RangeError('Exactly one value per field is required');
  }
  return names
    .map((name, i) => `${name}=${String(values[i] ?? '').replace(/^[\x00-\x20]+|[\x00-\x20]+$/g, '')}`)
    .join('&');
}

export function computeHash(names, values) {
  return createHash('sha256')
    .update(hashInput(names, values), 'utf8')
    .digest('hex')
    .toUpperCase();
}
// <<< doc

// Test against the official vectors in vectors.json (not part of the published code).
import { readFileSync } from 'node:fs';
const vectors = JSON.parse(readFileSync(new URL('./vectors.json', import.meta.url), 'utf8')).hash;
let ok = 0;
for (const v of vectors) {
  const names = v.type === 'registration' ? REGISTRATION_FIELDS : CANCELLATION_FIELDS;
  const h = computeHash(names, v.fields);
  const res = h === v.expected ? 'OK' : 'FAIL';
  if (res === 'OK') ok++;
  console.log(`[${res}] ${v.id}: ${h}`);
}
try {
  hashInput(REGISTRATION_FIELDS, Array(7).fill('89890001K'));
  console.log('[FAIL] guard: 7 values for 8 fields does not throw');
} catch (e) {
  if (e instanceof RangeError) { console.log('[OK] guard: 7 values for 8 fields throws RangeError'); ok++; }
}
console.log(`node hash: ${ok}/${vectors.length + 1}`);
process.exit(ok === vectors.length + 1 ? 0 : 1);
