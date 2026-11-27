<?php
$body = [
    'nif' => '89890001K',
    'legal_name' => 'Tienda Ejemplo SL',
    'reference' => 'customer-1042',
    'user_ref' => 'user-77',
    'issuance_model' => 'own',
];

$ch = curl_init('https://api.verifactu.com/v1/issuers');
curl_setopt_array($ch, [
    CURLOPT_POST => true,
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_HTTPHEADER => [
        'Authorization: Bearer ' . getenv('VERIFACTU_API_KEY'),
        'Idempotency-Key: issuer-customer-1042',
        'Content-Type: application/json',
    ],
    CURLOPT_POSTFIELDS => json_encode($body),
]);
$response = curl_exec($ch);
echo curl_getinfo($ch, CURLINFO_RESPONSE_CODE), "\n", $response, "\n";
