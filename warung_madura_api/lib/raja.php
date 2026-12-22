<?php
function raja($path, $params, $post = false) {
    global $config;
    checkStore($config['key'] !== '', 'API key RajaOngkir belum diatur di server',503);
    checkStore(function_exists('curl_init'),'Aktifkan ekstensi PHP cURL',503);
    $body = http_build_query($params);
    $ch = curl_init('https://rajaongkir.komerce.id/api/v1/'.$path.($post ? '' : '?'.$body));
    curl_setopt_array($ch, [
        CURLOPT_RETURNTRANSFER=>true, CURLOPT_CONNECTTIMEOUT=>5, CURLOPT_TIMEOUT=>18,
        CURLOPT_HTTPHEADER=>['key: '.$config['key'],'Accept: application/json',
            'Content-Type: application/x-www-form-urlencoded']
    ]);
    if ($post) curl_setopt($ch,CURLOPT_POSTFIELDS,$body);
    $raw = curl_exec($ch);
    $status = curl_getinfo($ch,CURLINFO_HTTP_CODE);
    $result = json_decode((string)$raw,true);
    checkStore($status !== 429, 'Batas permintaan RajaOngkir tercapai',429);
    checkStore(!in_array($status,[401,403]), 'Periksa kunci dan paket RajaOngkir',503);
    checkStore(!in_array($status,[400,404,422]), 'Lokasi atau layanan tidak tersedia',422);
    checkStore($status === 200 && (int)($result['meta']['code'] ?? 200) === 200 &&
        is_array($result['data'] ?? null), 'Gagal memperoleh data RajaOngkir',502);
    return $result['data'];
}
