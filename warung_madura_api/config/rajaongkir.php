<?php

$localFile = __DIR__ . '/rajaongkir.local.php';
$local = is_file($localFile) ? require $localFile : [];

return [
    'key' => getenv('RAJAONGKIR_KEY') ?: ($local['key'] ?? ''),
    'origin' => (int) (getenv('RAJAONGKIR_ORIGIN') ?: 60118),
    'couriers' => ['jne', 'jnt', 'sicepat'],
    'default_grams' => 100,
];