<?php
require __DIR__.'/../lib/store.php';
require __DIR__.'/../lib/raja.php';
$data = startApi(['POST']);
checkStore($config['origin']>0, 'ID asal toko belum diatur',503);
$place = $data['destination'] ?? null;
checkStore(is_array($place),'Pilih tujuan dari pencarian');
$id = positive($place['id'] ?? null,'ID tujuan');
$label = field($place,'label',500);
checkStore(hash_equals(hash_hmac('sha256',"$id|$label",$config['key']),field($place,'signature')),
    'Cari ulang lokasi tujuan');
$courier = strtolower(field($data,'courier',40));
checkStore(in_array($courier,$config['couriers'],true),'Kurir tidak didukung');
$cart = cartSummary(true);
if (isset($data['fingerprint'])) {
    checkStore($data['fingerprint'] === $cart['fingerprint'],
        'Keranjang berubah. Kembali ke keranjang dan lanjutkan checkout ulang.', 409);
}
$rows = raja('calculate/domestic-cost',[
    'origin'=>$config['origin'],'destination'=>$id,'weight'=>$cart['weight_grams'],
    'courier'=>$courier,'price'=>'lowest'
],true);
$rates = [];
foreach ($rows as $row) {
    $cost = filter_var($row['cost'] ?? null,FILTER_VALIDATE_INT);
    if ($cost <= 0 || empty($row['service']) || strtolower($row['code'] ?? '') !== $courier) continue;
    $rates[] = ['index'=>count($rates),'courier'=>$courier,'service'=>$row['service'],
        'etd'=>$row['etd'] ?? '', 'shipping_cost'=>$cost,
        'total_amount'=>money((int)round($cart['subtotal']*100)+$cost*100)];
}
checkStore($rates,'Layanan tidak tersedia, coba kurir lain',422);
$quote = bin2hex(random_bytes(24));
$payload = ['origin'=>$config['origin'],'destination'=>$id,'label'=>$label,'rates'=>$rates];
dbRun('DELETE FROM wm_quotes WHERE expires_at <= NOW()');
dbRun('INSERT INTO wm_quotes(quote_id,user_id,fingerprint,rates,expires_at)
    VALUES(?,?,?,?,DATE_ADD(NOW(), INTERVAL 15 MINUTE))',
    [$quote,$uid,fingerprint($cart),json_encode($payload,JSON_THROW_ON_ERROR)]);
respond(['quote_id'=>$quote,'valid_minutes'=>15,'weight_grams'=>$cart['weight_grams'],
    'subtotal'=>$cart['subtotal'],'destination_label'=>$label,'rates'=>$rates]);
