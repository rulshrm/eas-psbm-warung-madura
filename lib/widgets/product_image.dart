import '../services/store_api.dart';

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ProductImage extends StatefulWidget {
  final String url;
  final BoxFit fit;
  final Widget? placeholder;

  const ProductImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.placeholder,
  });

  @override
  State<ProductImage> createState() => _ProductImageState();
}

class _ProductImageState extends State<ProductImage> {
  late Future<Uint8List> imageFuture;

  @override
  void initState() {
    super.initState();
    imageFuture = loadImage();
  }

  @override
  void didUpdateWidget(covariant ProductImage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.url != widget.url) {
      imageFuture = loadImage();
    }
  }

  // Mengambil gambar melalui package:http
  Future<Uint8List> loadImage() async {
    final url = widget.url.trim();

    if (url.isEmpty) {
      throw Exception('URL gambar kosong');
    }

    var uri = Uri.tryParse(url);
    if (uri != null &&
        (!uri.hasScheme ||
            uri.host == 'localhost' ||
            uri.host == '127.0.0.1')) {
      final root = Uri.parse('${StoreApi.base}/');
      final relative = uri.path.startsWith('/warung_madura_api/')
          ? uri.path.substring('/warung_madura_api/'.length)
          : uri.path;
      uri = root
          .resolve(relative)
          .replace(query: uri.hasQuery ? uri.query : null);
    }

    if (uri == null ||
        !uri.hasScheme ||
        !uri.hasAuthority ||
        !['http', 'https'].contains(uri.scheme)) {
      throw Exception('URL gambar tidak valid');
    }

    final response = await http.get(uri).timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil gambar: HTTP ${response.statusCode}');
    }

    if (response.bodyBytes.isEmpty) {
      throw Exception('File gambar kosong');
    }

    return response.bodyBytes;
  }

  Widget showPlaceholder() {
    return widget.placeholder ??
        const Center(
          child: Icon(Icons.inventory_2_outlined, size: 65, color: Colors.blue),
        );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: imageFuture,

      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return showPlaceholder();
        }

        return Image.memory(
          snapshot.data!,
          fit: widget.fit,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            return showPlaceholder();
          },
        );
      },
    );
  }
}
