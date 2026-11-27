<?php
$ch = curl_init('https://api.verifactu.com/v1/webhooks/deliveries/dlv_418/redeliver');
curl_setopt_array($ch, [
    CURLOPT_POST => true,
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_HTTPHEADER => [
        'Authorization: Bearer ' . getenv('VERIFACTU_API_KEY'),
        'Idempotency-Key: redeliver-dlv-418',
    ],
    CURLOPT_POSTFIELDS => '',
]);
$response = curl_exec($ch);
echo curl_getinfo($ch, CURLINFO_RESPONSE_CODE), "\n", $response, "\n";
