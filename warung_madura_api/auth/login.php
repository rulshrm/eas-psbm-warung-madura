<?php

header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Accept");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

require_once '../config/database.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Method tidak diizinkan"
    ]);
    exit;
}

$data = json_decode(file_get_contents("php://input"), true);

$email = trim($data['email'] ?? '');
$password = $data['password'] ?? '';

if ($email === '' || $password === '') {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Email dan password wajib diisi"
    ]);
    exit;
}

try {
    $sql = "SELECT id, name, email, phone, password
            FROM users
            WHERE email = :email
            LIMIT 1";

    $stmt = $conn->prepare($sql);
    $stmt->execute([':email' => $email]);

    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$user || !password_verify($password, $user['password'])) {
        http_response_code(401);
        echo json_encode([
            "success" => false,
            "message" => "Email atau password salah"
        ]);
        exit;
    }

    $token = bin2hex(random_bytes(32));
    $conn->exec("DELETE FROM wm_sessions WHERE expires_at <= NOW()");
    $conn->prepare("INSERT INTO wm_sessions(token_hash,user_id,expires_at)
        VALUES (?,?,DATE_ADD(NOW(), INTERVAL 1 DAY))")
        ->execute([hash('sha256', $token),$user['id']]);

    echo json_encode([
        "success" => true,
        "token" => $token,
        "message" => "Login berhasil",
        "user" => [
            "id" => $user['id'],
            "name" => $user['name'],
            "email" => $user['email'],
            "phone" => $user['phone'] ?? ''
        ]
    ]);

} catch (PDOException $e) {
    error_log("Login error: " . $e->getMessage());

    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Terjadi kesalahan pada server"
    ]);
}

?>
