<?php
$ch = curl_init('https://api.verifactu.com/v1/usage?from=2026-11-01&to=2026-11-30');
curl_setopt_array($ch, [
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_HTTPHEADER => [
        'Authorization: Bearer ' . getenv('VERIFACTU_API_KEY'),
    ],
]);
$response = curl_exec($ch);
echo curl_getinfo($ch, CURLINFO_RESPONSE_CODE), "\n", $response, "\n";
