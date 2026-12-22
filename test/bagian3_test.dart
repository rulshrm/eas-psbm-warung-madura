import 'dart:convert';

import 'package:warung_madura/pages/checkout_page.dart';
import 'package:warung_madura/services/cart_service.dart';
import 'package:warung_madura/services/store_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Keranjang, pencarian, tarif dan checkout', (tester) async {
    SharedPreferences.setMockInitialValues({});
    StoreApi.token = 'sesi-uji';
    final cart = CartService.instance;
    var orders = 0;
    final client = MockClient((req) async {
      expect(req.headers['X-Auth-Token'], 'sesi-uji');
      final body = req.body.isEmpty ? {} : jsonDecode(req.body);
      http.Response ok(Object data) =>
          http.Response(jsonEncode({'success': true, 'data': data}), 200);
      switch (req.url.pathSegments.last) {
        case 'index.php':
          expect(req.method, 'POST');
          expect(body['product_id'], 1);
          return ok({
            'items': [
              {
                'product_id': 1,
                'name': 'Buku',
                'quantity': 1,
                'available': true,
              },
            ],
            'subtotal': '5000.00',
            'fingerprint': 'cart1',
          });
        case 'destinations.php':
          expect(req.url.queryParameters['search'], 'Bandung');
          return ok([
            {'id': 88, 'label': 'Bandung, Jawa Barat', 'signature': 'uji'},
          ]);
        case 'cost.php':
          expect(body['destination']['signature'], 'uji');
          expect(body['courier'], 'jne');
          expect(body['fingerprint'], 'cart1');
          return ok({
            'quote_id': 'q',
            'destination_label': 'Bandung, Jawa Barat',
            'weight_grams': 100,
            'subtotal': '5000.00',
            'rates': [
              {
                'index': 0,
                'service': 'REG',
                'courier': 'jne',
                'etd': '2 hari',
                'shipping_cost': 12000,
                'total_amount': '17000.00',
              },
            ],
          });
        case 'checkout.php':
          expect(body['rate_index'], 0);
          expect(body['quote_id'], 'q');
          expect(body.containsKey('total_amount'), false);
          orders++;
          return ok({'order_code': 'WM-UJI', 'total_amount': '17000.00'});
        case 'create.php':
          expect(body['order_code'], 'WM-UJI');
          return ok({'payment_status': 'pending', 'redirect_url': ''});
        default:
          fail('Permintaan tidak dikenal');
      }
    });
    await http.runWithClient(() async {
      await cart.addToCart({'id': 1});
      expect(cart.totalItems, 1);
      await tester.pumpWidget(
        const MaterialApp(
          home: CheckoutPage(
            customerName: 'Demo',
            customerEmail: 'demo@example.org',
            customerPhone: '081234567891',
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).last, 'Jalan Uji 12');
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await tap(find.text('Pilih Pengiriman'));
      await tester.enterText(find.byType(TextField).last, 'Bandung');
      await tap(find.byTooltip('Cari tujuan'));
      await tap(find.text('Bandung, Jawa Barat'));
      await tap(find.text('Cek Ongkir'));
      await tap(find.text('JNE • REG'));
      expect(find.text('Rp17000'), findsOneWidget);
      expect(orders, 0);
      await tap(find.text('Buat Pesanan'));
      expect(find.textContaining('WM-UJI'), findsOneWidget);
      expect(orders, 1);
      expect(cart.items, isEmpty);
    }, () => client);
    StoreApi.token = '';
  });
}
