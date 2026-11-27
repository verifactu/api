<?php
// >>> doc
const REGISTRATION_FIELDS = ['IDEmisorFactura', 'NumSerieFactura', 'FechaExpedicionFactura',
    'TipoFactura', 'CuotaTotal', 'ImporteTotal', 'Huella', 'FechaHoraHusoGenRegistro'];
const CANCELLATION_FIELDS = ['IDEmisorFacturaAnulada', 'NumSerieFacturaAnulada',
    'FechaExpedicionFacturaAnulada', 'Huella', 'FechaHoraHusoGenRegistro'];

function hashInput(array $names, array $values): string
{
    // name=value joined with "&"; value trimmed; missing or empty -> "name="
    // Trimmed like String.trim() in the AEAT Java example: characters 0 to 32 at both ends
    if (count($names) !== count($values)) {
        throw new InvalidArgumentException('Exactly one value per field is required');
    }
    $parts = [];
    foreach (array_values($names) as $i => $name) {
        $value = array_values($values)[$i] ?? '';
        $parts[] = $name . '=' . trim((string) $value, "\x00..\x20");
    }
    $text = implode('&', $parts);
    // hash() works on the raw bytes: the string must be UTF-8
    if (preg_match('//u', $text) !== 1) {
        throw new InvalidArgumentException('The string is not valid UTF-8');
    }
    return $text;
}

function computeHash(array $names, array $values): string
{
    return strtoupper(hash('sha256', hashInput($names, $values)));
}
// <<< doc

// Test against the official vectors in vectors.json (not part of the published code).
$vectors = json_decode(file_get_contents(__DIR__ . '/vectors.json'), true)['hash'];
$ok = 0;
foreach ($vectors as $v) {
    $names = $v['type'] === 'registration' ? REGISTRATION_FIELDS : CANCELLATION_FIELDS;
    $h = computeHash($names, $v['fields']);
    $res = $h === $v['expected'] ? 'OK' : 'FAIL';
    $ok += $res === 'OK' ? 1 : 0;
    echo "[$res] {$v['id']}: $h\n";
}
foreach ([[array_fill(0, 7, '89890001K'), '7 values for 8 fields'],
          [["89890001K", "\xF1", "01-01-2024", "F1", "1", "1", "", "x"], 'ISO-8859-1 value (byte F1)']] as [$vals, $desc]) {
    try {
        hashInput(REGISTRATION_FIELDS, $vals);
        echo "[FAIL] guard: $desc does not throw\n";
    } catch (InvalidArgumentException $e) {
        echo "[OK] guard: $desc throws InvalidArgumentException\n";
        $ok++;
    }
}
echo "php hash: $ok/" . (count($vectors) + 2) . "\n";
exit($ok === count($vectors) + 2 ? 0 : 1);
