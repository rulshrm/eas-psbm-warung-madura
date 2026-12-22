<?php
header('Content-Type: application/json; charset=UTF-8');
require_once __DIR__ . '/../config/database.php';
$cfg = require __DIR__ . '/../config/midtrans.php';
$autoload = __DIR__ . '/../vendor/autoload.php';
if (!$cfg['server_key'] || !is_file($autoload)) {
    http_response_code(503);
    echo json_encode(['message' => 'Payment service not configured']);
    exit;
}
require_once $autoload;
\Midtrans\Config::$serverKey = $cfg['server_key'];
\Midtrans\Config::$isProduction = (bool)$cfg['is_production'];

$body = json_decode(file_get_contents('php://input'), true);
if (!is_array($body)) {
    http_response_code(400);
    echo json_encode(['message' => 'Invalid JSON']);
    exit;
}

$orderCode = (string)($body['order_id'] ?? '');
$statusCode = (string)($body['status_code'] ?? '');
$gross = (string)($body['gross_amount'] ?? '');
$signature = (string)($body['signature_key'] ?? '');
$secret = !empty($cfg['signature_secret_key']) ? $cfg['signature_secret_key'] : $cfg['server_key'];
$expected = hash('sha512', $orderCode . $statusCode . $gross . $secret);

if (!$orderCode || !$statusCode || !$gross || !hash_equals($expected, $signature)) {
    http_response_code(401);
    echo json_encode(['message' => 'Invalid signature']);
    exit;
}

try {
    require_once __DIR__ . '/bootstrap.php';
    $remote = \Midtrans\Transaction::status($orderCode);
    syncMidtransOrder($orderCode, $remote);
    echo json_encode(['success' => true]);
} catch (Throwable $e) {
    if (isset($conn) && $conn->inTransaction()) $conn->rollBack();
    error_log('Midtrans webhook: ' . $e->getMessage());
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Notification processing failed']);
}