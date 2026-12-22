import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:warung_madura/main.dart';
import 'package:warung_madura/pages/home_page.dart';

void main() {
  testWidgets('Warung Madura menampilkan halaman login', (tester) async {
    await tester.pumpWidget(const WarungMaduraApp());

    expect(find.text('Warung Madura'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets('Beranda tampil baik di ukuran ponsel dan desktop', (
    tester,
  ) async {
    final client = MockClient(
      (_) async =>
          http.Response(jsonEncode({'success': true, 'data': []}), 200),
    );
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await http.runWithClient(() async {
      for (final size in [const Size(390, 844), const Size(1440, 1000)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(
          const MaterialApp(
            home: HomePage(
              customerName: 'Pelanggan',
              customerEmail: 'pelanggan@example.com',
              customerPhone: '081234567890',
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Belanja harian,\nlebih praktis.'), findsOneWidget);
        expect(find.text('Katalog sedang disiapkan'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    }, () => client);
  });
}
