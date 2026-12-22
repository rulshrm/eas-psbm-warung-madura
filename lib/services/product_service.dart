import 'store_api.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;

class ProductService {
  static const String baseUrl = '${StoreApi.base}/products';

  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Membaca dan memeriksa respons API
  static Map<String, dynamic> _readObjectResponse(http.Response response) {
    final decoded = jsonDecode(response.body);

    if (decoded is! Map) {
      throw Exception('Format respons API tidak valid');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] != true) {
      throw Exception(decoded['message'] ?? 'Permintaan API gagal');
    }

    final result = decoded['data'];

    if (result is Map) {
      return Map<String, dynamic>.from(result);
    }

    return {};
  }

  // 1. GET: Menampilkan semua produk
  static Future<List<dynamic>> getProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/index.php'));

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200 && decoded['success'] == true) {
        return List<dynamic>.from(decoded['data']);
      }

      throw Exception(decoded['message'] ?? 'Gagal mengambil produk');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  // 2. GET: Detail produk berdasarkan ID
  static Future<Map<String, dynamic>> getProductById(int id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/detail.php?id=$id'));

      return _readObjectResponse(response);
    } catch (e) {
      throw Exception('Gagal mengambil detail produk: $e');
    }
  }

  // 3. POST: Menambahkan produk
  static Future<Map<String, dynamic>> createProduct({
    required String name,
    required String category,
    required String description,
    required num price,
    required int stock,
    required String imageUrl,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/create.php'),
        headers: headers,
        body: jsonEncode({
          'name': name,
          'category': category,
          'description': description,
          'price': price,
          'stock': stock,
          'image_url': imageUrl,
        }),
      );

      return _readObjectResponse(response);
    } catch (e) {
      throw Exception('Gagal menambahkan produk: $e');
    }
  }

  // 4. PUT: Mengedit produk
  static Future<Map<String, dynamic>> updateProduct({
    required int id,
    required String name,
    required String category,
    required String description,
    required num price,
    required int stock,
    required String imageUrl,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/update.php'),
        headers: headers,
        body: jsonEncode({
          'id': id,
          'name': name,
          'category': category,
          'description': description,
          'price': price,
          'stock': stock,
          'image_url': imageUrl,
        }),
      );

      return _readObjectResponse(response);
    } catch (e) {
      throw Exception('Gagal mengedit produk: $e');
    }
  }

  // 5. DELETE: Menghapus produk
  static Future<Map<String, dynamic>> deleteProduct(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/delete.php'),
        headers: headers,
        body: jsonEncode({'id': id}),
      );

      return _readObjectResponse(response);
    } catch (e) {
      throw Exception('Gagal menghapus produk: $e');
    }
  }
}
