
<?php
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Accept");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'DELETE') {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Method harus DELETE"
    ]);
    exit;
}

require_once "../config/database.php";

// Membaca ID produk dari JSON
$data = json_decode(file_get_contents("php://input"), true);

$id = filter_var(
    $data['id'] ?? null,
    FILTER_VALIDATE_INT
);

if (!$id || $id < 1) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "ID produk tidak valid"
    ]);
    exit;
}

try {
    // Periksa apakah produk tersedia
    $check = $conn->prepare(
        "SELECT id, name FROM products WHERE id = ?"
    );

    $check->execute([$id]);
    $product = $check->fetch(PDO::FETCH_ASSOC);

    if (!$product) {
        http_response_code(404);
        echo json_encode([
            "success" => false,
            "message" => "Produk tidak ditemukan"
        ]);
        exit;
    }

    // Hapus produk
    $query = $conn->prepare(
        "DELETE FROM products WHERE id = ?"
    );

    $query->execute([$id]);

    echo json_encode([
        "success" => true,
        "message" => "Produk berhasil dihapus",
        "data" => [
            "id" => (int)$id,
            "name" => $product['name']
        ]
    ]);

} catch (PDOException $e) {
    http_response_code(500);

    echo json_encode([
        "success" => false,
        "message" => "Gagal menghapus produk. Periksa apakah produk digunakan dalam transaksi."
    ]);
}
?>
