<?php
$ch = curl_init('https://api.verifactu.com/v1/issuers?nif=89890001K');
curl_setopt_array($ch, [
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_HTTPHEADER => [
        'Authorization: Bearer ' . getenv('VERIFACTU_API_KEY'),
    ],
]);
$response = curl_exec($ch);
echo curl_getinfo($ch, CURLINFO_RESPONSE_CODE), "\n", $response, "\n";
