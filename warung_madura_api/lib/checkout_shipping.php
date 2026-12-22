<?php
require __DIR__.'/../lib/store.php';
$data = startApi(['POST']);
$name = field($data,'customer_name');
$phone = field($data,'customer_phone',25);
$address = field($data,'shipping_address',1000);
$payment = field($data,'payment_method',40);
checkStore(preg_match('/^\+?[0-9]{8,15}$/D',$phone),'Nomor HP tidak valid');
checkStore(in_array($payment,['Midtrans'],true),'Metode pembayaran tidak valid');
checkStore(!isset($data['customer_email']) ||
    strcasecmp(field($data,'customer_email',190),$account['email'])===0,'Email harus sesuai akun');
$quoteId = field($data,'quote_id',48);
$index = $data['rate_index'] ?? null;
checkStore(is_int($index) && $index >= 0,'Pilih layanan pengiriman');

lockCart();
$quote = dbRun('SELECT fingerprint,rates FROM wm_quotes
    WHERE quote_id=? AND user_id=? AND expires_at>NOW() FOR UPDATE',[$quoteId,$uid])
    ->fetch(PDO::FETCH_ASSOC);
checkStore($quote, 'Tarif tidak berlaku atau sudah digunakan. Cek ongkir lagi.',409);
$shipping = json_decode($quote['rates'],true,512,JSON_THROW_ON_ERROR);
$rate = $shipping['rates'][$index] ?? null;
checkStore($rate && $shipping['origin']===$config['origin'],'Cek ulang layanan pengiriman',409);
$cart = cartSummary(true,true);
checkStore(fingerprint($cart)===$quote['fingerprint'],'Keranjang berubah. Cek ongkir lagi.',409);

$code = 'WM-'.date('Ymd').'-'.strtoupper(bin2hex(random_bytes(4)));
$total = money((int)round($cart['subtotal']*100)+$rate['shipping_cost']*100);
dbRun('INSERT INTO orders(user_id,order_code,customer_name,customer_email,customer_phone,
    shipping_address,total_amount,payment_method) VALUES(?,?,?,?,?,?,?,?)',
    [$uid,$code,$name,$account['email'],$phone,$address.', '.$shipping['label'],$total,$payment]);
$orderId = (int)$conn->lastInsertId();
$items = [];
foreach ($cart['items'] as $item) {
    $qty = $item['quantity'];
    $id = $item['product_id'];
    dbRun('INSERT INTO order_items(order_id,product_id,product_name,price,quantity,subtotal)
        VALUES(?,?,?,?,?,?)',[$orderId,$id,$item['name'],$item['price'],$qty,$item['subtotal']]);
    checkStore(dbRun('UPDATE products SET stock=stock-? WHERE id=? AND stock>=?',
        [$qty,$id,$qty])->rowCount()===1,'Stok berubah',409);
    $items[] = ['product_id'=>$id,'product_name'=>$item['name'],'price'=>$item['price'],
        'quantity'=>$qty,'subtotal'=>$item['subtotal']];
}
dbRun('INSERT INTO wm_shipping(order_id,user_id,origin,destination,destination_label,
    weight_grams,courier,service,etd,shipping_cost,subtotal) VALUES(?,?,?,?,?,?,?,?,?,?,?)',
    [$orderId,$uid,$shipping['origin'],$shipping['destination'],$shipping['label'],
     $cart['weight_grams'],$rate['courier'],$rate['service'],$rate['etd'],
     $rate['shipping_cost'],$cart['subtotal']]);
dbRun('DELETE FROM wm_cart WHERE user_id=?',[$uid]);
dbRun('DELETE FROM wm_quotes WHERE user_id=?',[$uid]);
$conn->commit();
respond(['order_id'=>$orderId,'order_code'=>$code,'subtotal'=>$cart['subtotal'],
    'shipping_cost'=>$rate['shipping_cost'],'courier'=>$rate['courier'],'service'=>$rate['service'],
    'etd'=>$rate['etd'],'weight_grams'=>$cart['weight_grams'],'total_amount'=>$total,
    'status'=>'Menunggu Pembayaran','items'=>$items],'Pesanan berhasil dibuat');
