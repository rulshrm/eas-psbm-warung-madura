<?php
require __DIR__.'/../lib/store.php';
$data = startApi(['GET','POST','PATCH','DELETE']);
$method = $_SERVER['REQUEST_METHOD'];
if ($method === 'GET') respond(cartSummary());
lockCart();
if ($method === 'DELETE' && ($data['clear'] ?? false) === true) {
    dbRun('DELETE FROM wm_cart WHERE user_id=?', [$uid]);
} else {
    $id = positive($data['product_id'] ?? null, 'ID produk');
    if ($method === 'DELETE') {
        dbRun('DELETE FROM wm_cart WHERE user_id=? AND product_id=?', [$uid,$id]);
    } else {
        $qty = positive($data['quantity'] ?? null, 'Jumlah');
        $stock = dbRun('SELECT stock FROM products WHERE id=? FOR UPDATE',[$id])->fetchColumn();
        checkStore($stock !== false, 'Produk tidak ditemukan',404);
        $old = dbRun('SELECT quantity FROM wm_cart WHERE user_id=? AND product_id=?',
            [$uid,$id])->fetchColumn();
        if ($method === 'POST') $qty += (int)$old;
        else checkStore($old !== false,'Produk belum masuk keranjang',404);
        checkStore($qty <= $stock, "Stok tersedia hanya $stock",409);
        dbRun('INSERT INTO wm_cart(user_id,product_id,quantity) VALUES(?,?,?)
            ON DUPLICATE KEY UPDATE quantity=?', [$uid,$id,$qty,$qty]);
    }
}
$result = cartSummary();
$conn->commit();
respond($result,'Keranjang diperbarui');
