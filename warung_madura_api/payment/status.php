<?php
require __DIR__ . '/bootstrap.php';
startApi(['GET']);
$code=field($_GET,'order_code',50);
$order=dbRun('SELECT order_code,payment_status,status,total_amount,paid_at,payment_method,
    transaction_id,payment_type,snap_token FROM orders WHERE order_code=? AND user_id=?',
    [$code,$uid])->fetch(PDO::FETCH_ASSOC);
checkStore($order,'Pesanan tidak ditemukan',404);
if (!empty($order['snap_token']) && !in_array($order['payment_status'],['settlement','capture','failure','expire'],true)) {
    midtransConfig();
    try {
        $remote=\Midtrans\Transaction::status($code);
        $order['payment_status']=syncMidtransOrder($code,$remote);
        $order['status']=$order['payment_status']==='settlement'||$order['payment_status']==='capture'
            ?'Diproses':'Menunggu Pembayaran';
        $order['transaction_id']=$remote->transaction_id ?? $order['transaction_id'];
        $order['payment_type']=$remote->payment_type ?? $order['payment_type'];
    } catch (Throwable $e) {
        if (isset($conn) && $conn->inTransaction()) $conn->rollBack();
        error_log('Midtrans status sync: '.$e->getMessage());
        // Tetap kembalikan status terakhir yang tersimpan jika transaksi belum dapat dihubungi.
    }
}
unset($order['snap_token']);
respond($order,'Status pembayaran');
