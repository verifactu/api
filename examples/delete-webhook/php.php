<?php
$ch = curl_init('https://api.verifactu.com/v1/webhooks/wh_01JDV6Q4M3T9X2Y8Z7W5K1N0PB');
curl_setopt_array($ch, [
    CURLOPT_CUSTOMREQUEST => 'DELETE',
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_HTTPHEADER => [
        'Authorization: Bearer ' . getenv('VERIFACTU_API_KEY'),
    ],
]);
$response = curl_exec($ch);
echo curl_getinfo($ch, CURLINFO_RESPONSE_CODE), "\n", $response, "\n";
