<?php
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Accept, X-Auth-Token, Authorization");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Method tidak diizinkan"
    ]);
    exit;
}

$token = $_SERVER['HTTP_X_AUTH_TOKEN'] ?? preg_replace('/^Bearer +/i', '',
    $_SERVER['HTTP_AUTHORIZATION'] ?? '');
if ($token !== '') {
    require __DIR__.'/../config/database.php';
    $conn->prepare('DELETE FROM wm_sessions WHERE token_hash=?')->execute([hash('sha256',$token)]);
}
echo json_encode([
    "success" => true,
    "message" => "Logout berhasil"
]);
?>
