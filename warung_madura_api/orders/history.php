<?php
require __DIR__ . '/../lib/store.php';
startApi(['GET']);
$orders = dbRun("SELECT o.id,o.order_code,o.customer_name,o.customer_email,o.customer_phone,
    o.shipping_address,o.total_amount,o.payment_method,o.status,o.payment_status,
    o.transaction_id,o.payment_type,o.paid_at,o.created_at,
    s.subtotal,s.shipping_cost,s.courier,s.service,s.etd,s.destination_label,s.weight_grams
    FROM orders o LEFT JOIN wm_shipping s ON s.order_id=o.id
    WHERE o.user_id=? ORDER BY o.created_at DESC,o.id DESC",[$uid])->fetchAll(PDO::FETCH_ASSOC);
$itemQuery = $conn->prepare('SELECT product_id,product_name,price,quantity,subtotal
    FROM order_items WHERE order_id=? ORDER BY id');
foreach ($orders as &$order) {
    $itemQuery->execute([$order['id']]);
    $order['items']=$itemQuery->fetchAll(PDO::FETCH_ASSOC);
}
unset($order);
respond($orders,'Riwayat pesanan berhasil diambil');
