import 'dart:convert';

import 'package:http/http.dart' as http;

class StoreError implements Exception {
  final String message;
  final int status;
  StoreError(this.message, [this.status = 0]);
  @override
  String toString() => message;
}

class StoreApi {
  static const base = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'http://localhost/warung_madura_api',
  );
  static String token = '';

  static Future<dynamic> request(
    String path, {
    String method = 'GET',
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    if (token.isEmpty) throw StoreError('Silakan masuk kembali.', 401);
    final uri = Uri.parse('$base/$path').replace(queryParameters: query);
    final req = http.Request(method, uri);
    req.headers.addAll({
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-Auth-Token': token,
    });
    if (body != null) req.body = jsonEncode(body);
    try {
      final res = await req
          .send()
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 25));
      final json = jsonDecode(utf8.decode(res.bodyBytes));
      if (json is! Map || json['success'] != true || res.statusCode >= 400) {
        throw StoreError(
          json is Map
              ? json['message']?.toString() ?? 'Permintaan gagal'
              : 'Respons tidak valid',
          res.statusCode,
        );
      }
      return json['data'];
    } on StoreError {
      rethrow;
    } on FormatException {
      throw StoreError('Respons server tidak valid. Periksa PHP dan database.');
    } catch (_) {
      throw StoreError(
        path == 'orders/checkout.php'
            ? 'Koneksi terputus. Cek riwayat sebelum memesan lagi.'
            : 'Tidak dapat menghubungi server. Periksa koneksi dan alamat API.',
      );
    }
  }
}
