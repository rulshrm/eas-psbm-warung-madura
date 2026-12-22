<?php
// Klien lama tetap berfungsi selama RajaOngkir belum dikonfigurasi.
$settings = require __DIR__.'/../config/rajaongkir.php';
if ($settings['key'] !== '' || isset($_SERVER['HTTP_X_AUTH_TOKEN']) ||
    isset($_SERVER['HTTP_AUTHORIZATION']) || $_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    require __DIR__.'/../lib/checkout_shipping.php';
    exit;
}


header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

require_once "../config/database.php";

// Hanya menerima POST.
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);

    echo json_encode([
        "success" => false,
        "message" => "Metode request tidak diizinkan"
    ]);

    exit;
}

// Membaca data JSON.
$data = json_decode(file_get_contents("php://input"), true);

if (!is_array($data)) {
    http_response_code(400);

    echo json_encode([
        "success" => false,
        "message" => "Format data JSON tidak valid"
    ]);

    exit;
}

// Mengambil data pelanggan.
$customerName = trim($data['customer_name'] ?? '');
$customerEmail = trim($data['customer_email'] ?? '');
$customerPhone = trim($data['customer_phone'] ?? '');
$shippingAddress = trim($data['shipping_address'] ?? '');
$paymentMethod = trim($data['payment_method'] ?? '');
$items = $data['items'] ?? [];

// Validasi data pelanggan.
if (
    $customerName === '' ||
    $customerEmail === '' ||
    $customerPhone === '' ||
    $shippingAddress === '' ||
    !filter_var($customerEmail, FILTER_VALIDATE_EMAIL) ||
    !in_array($paymentMethod, ['Transfer Bank', 'COD'], true) ||
    !is_array($items) ||
    count($items) === 0
) {
    http_response_code(400);

    echo json_encode([
        "success" => false,
        "message" => "Data checkout belum lengkap atau tidak valid"
    ]);

    exit;
}

try {

    $conn->beginTransaction();

    $orderItems = [];
    $totalCents = 0;
    $processedProducts = [];

    // Memeriksa setiap produk.
    foreach ($items as $item) {

        $productId = filter_var(
            $item['product_id'] ?? null,
            FILTER_VALIDATE_INT
        );

        $quantity = filter_var(
            $item['quantity'] ?? null,
            FILTER_VALIDATE_INT
        );

        if (
            $productId === false ||
            $productId === null ||
            $productId <= 0 ||
            $quantity === false ||
            $quantity === null ||
            $quantity <= 0
        ) {
            throw new Exception(
                "ID produk atau jumlah produk tidak valid"
            );
        }

        // Mencegah ID produk yang sama dikirim berulang.
        if (isset($processedProducts[$productId])) {
            throw new Exception(
                "Produk yang sama tidak boleh dimasukkan berulang"
            );
        }

        $processedProducts[$productId] = true;

        // Mengunci data produk selama transaksi.
        $query = $conn->prepare(
            "SELECT id, name, price, stock
             FROM products
             WHERE id = ?
             FOR UPDATE"
        );

        $query->execute([$productId]);

        $product = $query->fetch(PDO::FETCH_ASSOC);

        if (!$product) {
            throw new Exception("Produk tidak ditemukan");
        }

        $stock = (int) $product['stock'];

        if ($quantity > $stock) {
            throw new Exception(
                "Stok produk " . $product['name'] .
                " tidak mencukupi. Stok tersedia: " . $stock
            );
        }

        // Menghitung harga berdasarkan database.
        $priceCents = (int) round(
            (float) $product['price'] * 100
        );

        $subtotalCents = $priceCents * $quantity;

        $totalCents += $subtotalCents;

        $orderItems[] = [
            "product_id" => (int) $product['id'],
            "product_name" => $product['name'],
            "price" => number_format(
                $priceCents / 100,
                2,
                '.',
                ''
            ),
            "quantity" => $quantity,
            "subtotal" => number_format(
                $subtotalCents / 100,
                2,
                '.',
                ''
            )
        ];
    }

    // Membuat kode pesanan.
    $orderCode = 'WM-' . date('Ymd') . '-' .
        strtoupper(bin2hex(random_bytes(4)));

    $totalAmount = number_format(
        $totalCents / 100,
        2,
        '.',
        ''
    );

    // Menyimpan pesanan utama.
    $orderQuery = $conn->prepare(
        "INSERT INTO orders (
            order_code,
            customer_name,
            customer_email,
            customer_phone,
            shipping_address,
            total_amount,
            payment_method
        ) VALUES (?, ?, ?, ?, ?, ?, ?)"
    );

    $orderQuery->execute([
        $orderCode,
        $customerName,
        $customerEmail,
        $customerPhone,
        $shippingAddress,
        $totalAmount,
        $paymentMethod
    ]);

    $orderId = (int) $conn->lastInsertId();

    // Menyimpan detail pesanan.
    $itemQuery = $conn->prepare(
        "INSERT INTO order_items (
            order_id,
            product_id,
            product_name,
            price,
            quantity,
            subtotal
        ) VALUES (?, ?, ?, ?, ?, ?)"
    );

    // Mengurangi stok produk.
    $stockQuery = $conn->prepare(
        "UPDATE products
         SET stock = stock - ?
         WHERE id = ? AND stock >= ?"
    );

    foreach ($orderItems as $item) {

        $itemQuery->execute([
            $orderId,
            $item['product_id'],
            $item['product_name'],
            $item['price'],
            $item['quantity'],
            $item['subtotal']
        ]);

        $stockQuery->execute([
            $item['quantity'],
            $item['product_id'],
            $item['quantity']
        ]);

        if ($stockQuery->rowCount() !== 1) {
            throw new Exception(
                "Gagal memperbarui stok produk"
            );
        }
    }

    // Menyelesaikan transaksi.
    $conn->commit();

    echo json_encode([
        "success" => true,
        "message" => "Pesanan berhasil dibuat",
        "data" => [
            "order_id" => $orderId,
            "order_code" => $orderCode,
            "total_amount" => $totalAmount,
            "status" => "Menunggu Pembayaran",
            "items" => $orderItems
        ]
    ]);

} catch (Throwable $e) {

    // Membatalkan transaksi jika terjadi kesalahan.
    if ($conn->inTransaction()) {
        $conn->rollBack();
    }

    http_response_code(400);

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}

?>
