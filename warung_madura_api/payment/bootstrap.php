<?php
require_once __DIR__ . '/../lib/store.php';
function midtransConfig() {
    $cfg = require __DIR__ . '/../config/midtrans.php';
    checkStore($cfg['server_key'] !== '', 'MIDTRANS_SERVER_KEY belum dikonfigurasi', 503);
    $autoload = __DIR__ . '/../vendor/autoload.php';
    checkStore(is_file($autoload), 'Library Midtrans belum terpasang. Jalankan composer install.', 503);
    require_once $autoload;
    \Midtrans\Config::$serverKey = $cfg['server_key'];
    \Midtrans\Config::$isProduction = (bool)$cfg['is_production'];
    \Midtrans\Config::$isSanitized = true;
    \Midtrans\Config::$is3ds = true;
    return $cfg;
}

function syncMidtransOrder($orderCode, $remote) {
    global $conn;
    $conn->beginTransaction();
    $order=dbRun('SELECT id,total_amount,payment_status,stock_released_at FROM orders WHERE order_code=? FOR UPDATE',
        [$orderCode])->fetch(PDO::FETCH_ASSOC);
    checkStore($order,'Pesanan tidak ditemukan',404);
    checkStore((int)round((float)$order['total_amount']) === (int)round((float)$remote->gross_amount),
        'Nominal transaksi tidak cocok',409);
    $tx=(string)($remote->transaction_status ?? 'pending');
    $fraud=(string)($remote->fraud_status ?? '');
    $payment=$tx;
    if ($tx==='capture' && $fraud==='challenge') $payment='challenge';
    elseif ($tx==='capture' && $fraud==='accept') $payment='capture';
    elseif ($tx==='settlement') $payment='settlement';
    elseif ($tx==='cancel' || $tx==='deny') $payment='failure';
    elseif ($tx==='expire') $payment='expire';
    elseif ($tx==='pending') $payment='pending';
    // Status terminal yang sudah dibayar tidak boleh diturunkan oleh notifikasi terlambat.
    if (in_array($order['payment_status'],['settlement','capture'],true) &&
        !in_array($payment,['settlement','capture'],true)) {
        $payment=$order['payment_status'];
    }
    $paid=in_array($payment,['settlement','capture'],true);
    $terminal=in_array($payment,['failure','expire'],true);
    $orderStatus=$paid?'Diproses':($terminal?'Pembayaran Gagal':'Menunggu Pembayaran');
    $paidAt=$paid?date('Y-m-d H:i:s'):null;
    dbRun('UPDATE orders SET payment_status=?,status=?,transaction_id=?,payment_type=?,
        paid_at=COALESCE(paid_at,?) WHERE id=?',
        [$payment,$orderStatus,$remote->transaction_id ?? null,
         $remote->payment_type ?? null,$paidAt,$order['id']]);
    if ($terminal && empty($order['stock_released_at'])) {
        $rows=dbRun('SELECT product_id,quantity FROM order_items WHERE order_id=?',[$order['id']])->fetchAll(PDO::FETCH_ASSOC);
        foreach($rows as $row) dbRun('UPDATE products SET stock=stock+? WHERE id=?',
            [(int)$row['quantity'],(int)$row['product_id']]);
        dbRun('UPDATE orders SET stock_released_at=NOW() WHERE id=?',[$order['id']]);
    }
    $conn->commit();
    return $payment;
}
