<?php
$body = [
    'url' => 'https://platform.example.com/webhooks/verifactu',
    'events' => ['record.accepted', 'record.rejected', 'issuer.blocked'],
];

$ch = curl_init('https://api.verifactu.com/v1/webhooks');
curl_setopt_array($ch, [
    CURLOPT_POST => true,
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_HTTPHEADER => [
        'Authorization: Bearer ' . getenv('VERIFACTU_API_KEY'),
        'Idempotency-Key: main-webhook',
        'Content-Type: application/json',
    ],
    CURLOPT_POSTFIELDS => json_encode($body),
]);
$response = curl_exec($ch);
echo curl_getinfo($ch, CURLINFO_RESPONSE_CODE), "\n", $response, "\n";
