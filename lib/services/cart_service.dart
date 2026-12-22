import 'package:flutter/foundation.dart';

import 'store_api.dart';

class CartService extends ChangeNotifier {
  static final instance = CartService._internal();
  CartService._internal();

  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> get items => List.unmodifiable(_items);
  int get totalItems =>
      _items.fold<int>(0, (n, p) => n + (p['quantity'] as int));
  double totalPrice = 0;
  int? totalWeightGrams = 0;
  String get totalWeightLabel =>
      totalWeightGrams == null ? 'Belum tersedia' : '$totalWeightGrams g';
  bool busy = false;
  String? fingerprint;

  void clearCart() {
    _items = [];
    fingerprint = null;
    totalPrice = 0;
    totalWeightGrams = 0;
    busy = false;
    notifyListeners();
  }

  Future<void> sync([String method = 'GET', Map<String, dynamic>? data]) async {
    if (busy) throw StoreError('Tunggu pembaruan keranjang selesai.');
    final session = StoreApi.token;
    busy = true;
    notifyListeners();
    try {
      final cart = await StoreApi.request(
        'cart/index.php',
        method: method,
        body: data,
      );
      if (session != StoreApi.token) return;
      _items = (cart['items'] as List)
          .map(
            (p) => <String, dynamic>{
              ...Map<String, dynamic>.from(p),
              'id': p['product_id'],
              'name': p['name'] ?? 'Produk tidak tersedia',
            },
          )
          .toList();
      fingerprint = cart['fingerprint'];
      totalPrice = double.parse(cart['subtotal'].toString());
      totalWeightGrams = int.tryParse(cart['weight_grams'].toString());
    } finally {
      if (session == StoreApi.token) {
        busy = false;
        notifyListeners();
      }
    }
  }

  Future<void> addToCart(Map<String, dynamic> p) =>
      sync('POST', {'product_id': p['id'], 'quantity': 1});

  Future<void> change(Map<String, dynamic> item, int quantity) => sync(
    quantity > 0 ? 'PATCH' : 'DELETE',
    {'product_id': item['id'], if (quantity > 0) 'quantity': quantity},
  );
}
