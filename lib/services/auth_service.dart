import 'store_api.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl = '${StoreApi.base}/auth';

  static Future<Map<String, dynamic>> _postJson(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$endpoint'),
        headers: {
          if (endpoint == 'logout.php') 'X-Auth-Token': StoreApi.token,
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body == null ? null : jsonEncode(body),
      );

      dynamic decoded;

      try {
        decoded = jsonDecode(response.body);
      } on FormatException {
        final preview = response.body.length > 250
            ? response.body.substring(0, 250)
            : response.body;

        return {
          'success': false,
          'message':
              'Server mengirim respons yang bukan JSON '
              '(HTTP ${response.statusCode}). $preview',
        };
      }

      if (decoded is! Map) {
        return {
          'success': false,
          'message':
              'Format respons server tidak sesuai '
              '(HTTP ${response.statusCode}).',
        };
      }

      final result = Map<String, dynamic>.from(decoded);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        result['success'] = false;
        result['message'] ??=
            'Permintaan gagal dengan HTTP ${response.statusCode}.';
      }

      if (endpoint == 'login.php' && result['success'] == true) {
        StoreApi.token = result['token']?.toString() ?? '';
        if (StoreApi.token.isEmpty) {
          return {
            'success': false,
            'message': 'Pakai API bagian 3 dan impor SQL migrasi.',
          };
        }
      }
      return result;
    } catch (e) {
      return {
        'success': false,
        'message':
            'Tidak dapat menghubungi API. '
            'Periksa Apache, alamat API, dan izin CORS. '
            'Detail: $e',
      };
    }
  }

  // Registrasi akun dengan nomor telepon.
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) {
    return _postJson(
      'register.php',
      body: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
      },
    );
  }

  // Login menggunakan email dan password.
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) {
    return _postJson('login.php', body: {'email': email, 'password': password});
  }

  // Logout akun.
  static Future<Map<String, dynamic>> logout() async {
    try {
      return await _postJson('logout.php');
    } finally {
      StoreApi.token = '';
    }
  }
}
