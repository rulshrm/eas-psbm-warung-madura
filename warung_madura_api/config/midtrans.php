<?php
$localFile = __DIR__ . '/midtrans.local.php';
$local = is_file($localFile) ? require $localFile : [];
return [
    'server_key' => getenv('MIDTRANS_SERVER_KEY') ?: ($local['server_key'] ?? ''),
    'client_key' => getenv('MIDTRANS_CLIENT_KEY') ?: ($local['client_key'] ?? ''),
    'signature_secret_key' => getenv('MIDTRANS_SIGNATURE_SECRET_KEY') ?: ($local['signature_secret_key'] ?? ''),
    'is_production' => false, // EAS: Sandbox
];