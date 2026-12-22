<?php
require __DIR__.'/../lib/store.php';
require __DIR__.'/../lib/raja.php';
$data = startApi(['GET']);
$keyword = field($data,'search',80);
checkStore(strlen($keyword)>=3, 'Ketik minimal tiga karakter');
$rows = raja('destination/domestic-destination',['search'=>$keyword,'limit'=>20,'offset'=>0]);
$places = [];
foreach ($rows as $row) {
    $id = (int)($row['id'] ?? 0);
    $label = trim($row['label'] ?? '');
    if ($id <= 0 || !$label) continue;
    $places[] = ['id'=>$id, 'label'=>$label,
        'signature'=>hash_hmac('sha256',"$id|$label",$config['key'])];
}
respond($places);
