<?php
require __DIR__ . '/bootstrap.php';
$data = startApi(['POST']);
$code = field($data, 'order_code', 50);
midtransConfig();
$conn->beginTransaction();
$order = dbRun('SELECT * FROM orders WHERE order_code=? AND user_id=? FOR UPDATE',
    [$code, $uid])->fetch(PDO::FETCH_ASSOC);
checkStore($order, 'Pesanan tidak ditemukan', 404);
checkStore(!in_array($order['payment_status'], ['settlement','capture'], true),
    'Pesanan ini sudah dibayar', 409);
checkStore(!in_array($order['payment_status'], ['deny','cancel','expire','failure'], true),
    'Status pesanan tidak dapat dibayar ulang', 409);
$amount = (int)round((float)$order['total_amount']);
checkStore($amount > 0, 'Total pembayaran tidak valid', 422);

// Gunakan token yang masih tersimpan agar klik berulang tidak membuat transaksi baru.
if (!empty($order['snap_token']) && !empty($order['snap_redirect_url'])) {
    $conn->commit();
    respond(['order_code'=>$code, 'snap_token'=>$order['snap_token'],
        'redirect_url'=>$order['snap_redirect_url'], 'payment_status'=>$order['payment_status']],
        'Lanjutkan pembayaran');
}
$items = dbRun('SELECT product_id,product_name,price,quantity,subtotal FROM order_items WHERE order_id=?',
    [$order['id']])->fetchAll(PDO::FETCH_ASSOC);
$shipping = dbRun('SELECT shipping_cost FROM wm_shipping WHERE order_id=?',[$order['id']])->fetch(PDO::FETCH_ASSOC);
$itemDetails = [];
foreach ($items as $item) {
    $itemDetails[] = ['id'=>(string)$item['product_id'],
        'price'=>(int)round((float)$item['price']),
        'quantity'=>(int)$item['quantity'], 'name'=>substr($item['product_name'],0,50)];
}
if ($shipping && (int)$shipping['shipping_cost'] > 0) {
    $itemDetails[] = ['id'=>'SHIPPING','price'=>(int)$shipping['shipping_cost'],
        'quantity'=>1,'name'=>'Ongkos Kirim'];
}
$gross = array_sum(array_map(fn($i)=>$i['price']*$i['quantity'],$itemDetails));
checkStore($gross === $amount, 'Rincian item tidak sama dengan total pesanan. Hubungi admin.', 409);
$params = [
 'transaction_details'=>['order_id'=>$code,'gross_amount'=>$amount],
 'item_details'=>$itemDetails,
 'customer_details'=>['first_name'=>$order['customer_name'],
    'email'=>$order['customer_email'],'phone'=>$order['customer_phone'],
    'shipping_address'=>['address'=>$order['shipping_address'],'phone'=>$order['customer_phone']]]
];
try {
    $transaction = \Midtrans\Snap::createTransaction($params);
    dbRun("UPDATE orders SET snap_token=?,snap_redirect_url=?,payment_status='pending',
        payment_method='Midtrans',status='Menunggu Pembayaran' WHERE id=?",
        [$transaction->token,$transaction->redirect_url,$order['id']]);
    $conn->commit();
    respond(['order_code'=>$code,'snap_token'=>$transaction->token,
        'redirect_url'=>$transaction->redirect_url,'payment_status'=>'pending'],
        'Halaman pembayaran berhasil dibuat');
} catch (Throwable $e) {
    if ($conn->inTransaction()) $conn->rollBack();
    error_log('Midtrans create: '.$e->getMessage());
    throw new StoreError('Gagal membuat pembayaran Midtrans. Coba lagi.',502);
}
