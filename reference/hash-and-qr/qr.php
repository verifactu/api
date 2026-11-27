<?php
// >>> doc
const QR_BASES = [
    'verifiable' => [
        'test' => 'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR?',
        'production' => 'https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQR?',
    ],
    'not_verifiable' => [
        'test' => 'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQRNoVerifactu?',
        'production' => 'https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQRNoVerifactu?',
    ],
];

function encodeParam(string $value): string
{
    // Same as java.net.URLEncoder.encode($value, "UTF-8"):
    // keeps letters, digits and . - * _ ; space becomes "+"
    return str_replace('%2A', '*', urlencode($value));
}

function qrUrl(string $nif, string $numserie, string $fecha, string $importe,
               bool $verifiable = true, bool $production = true): string
{
    $base = QR_BASES[$verifiable ? 'verifiable' : 'not_verifiable'][$production ? 'production' : 'test'];
    return $base . 'nif=' . encodeParam($nif) . '&numserie=' . encodeParam($numserie)
        . '&fecha=' . encodeParam($fecha) . '&importe=' . encodeParam($importe);
}
// <<< doc

// Test against the official vectors in vectors.json (not part of the published code).
if (($argv[1] ?? '') === '--enc') {
    for ($c = 32; $c < 127; $c++) {
        echo encodeParam(chr($c)), "\n";
    }
    echo encodeParam('ñÁ€😀'), "\n";
    exit(0);
}
$vectors = json_decode(file_get_contents(__DIR__ . '/vectors.json'), true)['qr'];
$ok = 0;
foreach ($vectors as $v) {
    $u = qrUrl(...$v['inputs'], verifiable: $v['verifiable'], production: $v['production']);
    $res = $u === $v['expected'] ? 'OK' : 'FAIL';
    $ok += $res === 'OK' ? 1 : 0;
    echo "[$res] {$v['id']}: $u\n";
}
echo "php qr: $ok/" . count($vectors) . "\n";
exit($ok === count($vectors) ? 0 : 1);
