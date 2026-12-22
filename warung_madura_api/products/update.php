
<?php
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: PUT, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Accept");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'PUT') {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Method harus PUT"
    ]);
    exit;
}

require_once "../config/database.php";

// Membaca JSON
$data = json_decode(file_get_contents("php://input"), true);

if (!is_array($data)) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Format JSON tidak valid"
    ]);
    exit;
}

// Validasi ID
$id = filter_var($data['id'] ?? null, FILTER_VALIDATE_INT);

if (!$id || $id < 1) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "ID produk tidak valid"
    ]);
    exit;
}

try {
    // Periksa produk
    $check = $conn->prepare(
        "SELECT * FROM products WHERE id = ?"
    );
    $check->execute([$id]);

    $oldProduct = $check->fetch(PDO::FETCH_ASSOC);

    if (!$oldProduct) {
        http_response_code(404);
        echo json_encode([
            "success" => false,
            "message" => "Produk tidak ditemukan"
        ]);
        exit;
    }

    // Ambil data baru atau gunakan data lama
    $name = trim($data['name'] ?? $oldProduct['name']);
    $category = trim($data['category'] ?? $oldProduct['category']);
    $description = $data['description'] ?? $oldProduct['description'];
    $price = $data['price'] ?? $oldProduct['price'];
    $stock = $data['stock'] ?? $oldProduct['stock'];
    $image_url = $data['image_url'] ?? $oldProduct['image_url'];

    // Validasi data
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
            "message" => "Data produk tidak valid"
        ]);
        exit;
    }

    // Update produk
    $query = $conn->prepare(
        "UPDATE products SET
        name = ?,
        category = ?,
        description = ?,
        price = ?,
        stock = ?,
        image_url = ?
        WHERE id = ?"
    );

    $query->execute([
        $name,
        $category,
        $description,
        $price,
        $stock,
        $image_url,
        $id
    ]);

    echo json_encode([
        "success" => true,
        "message" => "Produk berhasil diperbarui",
        "data" => [
            "id" => (int)$id,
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
        "message" => "Gagal memperbarui produk"
    ]);
}
?>
