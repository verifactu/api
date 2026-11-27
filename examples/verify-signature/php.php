<?php
// >>> doc
// $header: Verifactu-Signature; $body: file_get_contents('php://input'), exactly as received
function signature_is_valid(string $secret, string $header, string $body, ?int $now = null): bool
{
    parse_str(str_replace(',', '&', $header), $parts);
    $t = (string) ($parts['t'] ?? '');
    $v1 = (string) ($parts['v1'] ?? '');
    if (!ctype_digit($t) || abs(($now ?? time()) - (int) $t) > 300) {
        return false;
    }
    return hash_equals(hash_hmac('sha256', "$t.$body", $secret), $v1);
}
// <<< doc

[$s, $h, $b, $t] = [getenv('WEBHOOK_SECRET'), getenv('SIGNATURE_HEADER'), getenv('WEBHOOK_BODY'), (int) getenv('NOW')];
$f = fn (bool $x) => $x ? 'true' : 'false';
echo 'valid=', $f(signature_is_valid($s, $h, $b, $t)), ' tampered=', $f(signature_is_valid($s, $h, "$b ", $t)),
    ' expired=', $f(signature_is_valid($s, $h, $b, $t + 301)), "\n";
