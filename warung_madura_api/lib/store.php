<?php
class StoreError extends RuntimeException {}

function checkStore($valid, $message, $status = 422) {
    if (!$valid) throw new StoreError($message, $status);
}

function respond($data, $message = 'Berhasil') {
    echo json_encode(['success'=>true, 'message'=>$message, 'data'=>$data],
        JSON_UNESCAPED_UNICODE | JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}

function dbRun($sql, $params = []) {
    global $conn;
    $stmt = $conn->prepare($sql);
    $stmt->execute($params);
    return $stmt;
}

function positive($value, $field) {
    checkStore((is_string($value) || is_int($value)) &&
        filter_var($value, FILTER_VALIDATE_INT, ['options'=>['min_range'=>1]]) !== false,
        "$field tidak valid");
    return (int)$value;
}

function field($data, $key, $limit = 150) {
    $value = $data[$key] ?? '';
    checkStore(is_string($value) && trim($value) !== '' && strlen(trim($value)) <= $limit,
        "$key wajib diisi, maksimal $limit byte");
    return trim($value);
}

function startApi($methods) {
    global $conn, $config, $uid, $account;
    header('Content-Type: application/json; charset=UTF-8');
    header('Cache-Control: no-store');
    header('Access-Control-Allow-Origin: *');
    header('Access-Control-Allow-Headers: Content-Type, Accept, Authorization, X-Auth-Token');
    header('Access-Control-Allow-Methods: '.implode(', ', $methods).', OPTIONS');
    $method = $_SERVER['REQUEST_METHOD'];
    if ($method === 'OPTIONS') { http_response_code(204); exit; }
    set_exception_handler(function ($e) {
        global $conn;
        if (isset($conn) && $conn->inTransaction()) $conn->rollBack();
        $known = $e instanceof StoreError;
        if (!$known) error_log($e->getMessage());
        http_response_code($known ? $e->getCode() : 500);
        echo json_encode(['success'=>false, 'message'=>$known ? $e->getMessage() :
            'Kesalahan server. Periksa migrasi dan log PHP.']);
    });
    checkStore(in_array($method, $methods, true), 'Metode tidak diizinkan', 405);
    require __DIR__.'/../config/database.php';
    $config = require __DIR__.'/../config/rajaongkir.php';
    $token = $_SERVER['HTTP_X_AUTH_TOKEN'] ?? preg_replace('/^Bearer +/i', '',
        $_SERVER['HTTP_AUTHORIZATION'] ?? '');
    $account = dbRun('SELECT u.id,u.email FROM wm_sessions s JOIN users u ON u.id=s.user_id
        WHERE s.token_hash=? AND s.expires_at>NOW()', [hash('sha256',$token)])->fetch(PDO::FETCH_ASSOC);
    checkStore($account, 'Silakan login kembali', 401);
    $uid = (int)$account['id'];
    if ($method === 'GET') return $_GET;
    $data = json_decode(file_get_contents('php://input'), true);
    checkStore(is_array($data), 'Kirim body JSON', 400);
    return $data;
}

// Serialisasi perubahan keranjang untuk akun yang sama.
function lockCart() {
    global $conn, $uid;
    $conn->beginTransaction();
    checkStore(dbRun('SELECT id FROM users WHERE id=? FOR UPDATE', [$uid])->fetchColumn(),
        'Pengguna tidak ditemukan',401);
}

function money($cents) {
    return number_format($cents/100, 2, '.', '');
}

function cartSummary($forOrder = false, $lock = false) {
    global $uid, $config;
    $rows = dbRun('SELECT c.product_id,c.quantity,p.name,p.price,p.stock,p.image_url,
        COALESCE(w.grams,?) AS weight_grams FROM wm_cart c
        LEFT JOIN products p ON p.id=c.product_id LEFT JOIN wm_weights w ON w.product_id=c.product_id
        WHERE c.user_id=? ORDER BY c.product_id'.($lock ? ' FOR UPDATE' : ''),
        [$config['default_grams'],$uid])->fetchAll(PDO::FETCH_ASSOC);
    if ($forOrder) checkStore($rows, 'Keranjang kosong',409);
    $total = $weight = $count = 0;
    foreach ($rows as &$row) {
        foreach (['product_id','quantity','stock','weight_grams'] as $k) $row[$k]=(int)$row[$k];
        $qty = $row['quantity'];
        $row['available'] = $row['name'] !== null && $row['stock'] >= $qty &&
            $row['weight_grams'] > 0 && $row['price'] >= 0;
        if ($forOrder) checkStore($row['available'], 'Periksa produk, berat dan stok keranjang',409);
        $price = (int)round((float)$row['price']*100);
        $row['price'] = money($price);
        $row['subtotal'] = money($price*$qty);
        $total += $price*$qty;
        $weight += $row['weight_grams']*$qty;
        $count += $qty;
    }
    return ['fingerprint'=>fingerprint(['items'=>$rows]),'items'=>$rows,'total_quantity'=>$count,'weight_grams'=>$weight,'subtotal'=>money($total)];
}

function fingerprint($cart) {
    return hash('sha256', json_encode(array_map(function($p) {
        return [$p['product_id'],$p['quantity'],$p['price'],$p['weight_grams'],$p['name']];
    }, $cart['items'])));
}
