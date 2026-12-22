
<?php
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Accept");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Method harus POST"
    ]);
    exit;
}

require_once "../config/database.php";

// Membaca data JSON dari Postman atau Flutter
$data = json_decode(file_get_contents("php://input"), true);

if (!is_array($data)) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Format JSON tidak valid"
    ]);
    exit;
}

// Mengambil data produk
$name = trim($data['name'] ?? '');
$category = trim($data['category'] ?? '');
$description = trim($data['description'] ?? '');
$price = $data['price'] ?? null;
$stock = $data['stock'] ?? null;
$image_url = trim($data['image_url'] ?? '');

// Validasi data wajib
if (
    $name === '' ||
    $category === '' ||
    !is_numeric($price) ||
    !is_numeric($stock) ||
    $price < 0 ||
    $stock < 0 ||
    floor((float)$stock) != (float)$stock
) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Nama, kategori, harga, dan stok harus diisi dengan benar"
    ]);
    exit;
}

try {
    $query = $conn->prepare(
        "INSERT INTO products
        (name, category, description, price, stock, image_url)
        VALUES (?, ?, ?, ?, ?, ?)"
    );

    $query->execute([
        $name,
        $category,
        $description,
        $price,
        $stock,
        $image_url
    ]);

    http_response_code(201);

    echo json_encode([
        "success" => true,
        "message" => "Produk berhasil ditambahkan",
        "data" => [
            "id" => (int)$conn->lastInsertId(),
            "name" => $name,
            "category" => $category,
            "description" => $description,
            "price" => $price,
            "stock" => (int)$stock,
            "image_url" => $image_url
        ]
    ]);

} catch (PDOException $e) {
    http_response_code(500);

    echo json_encode([
        "success" => false,
        "message" => "Gagal menambahkan produk"
    ]);
}
?>
