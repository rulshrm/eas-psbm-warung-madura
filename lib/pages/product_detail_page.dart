import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../services/cart_service.dart';
import '../services/product_service.dart';
import '../widgets/product_image.dart';

import 'cart_page.dart';
import 'edit_product_page.dart';

class ProductDetailPage extends StatefulWidget {
  final Map<String, dynamic> product;
  final String customerName;
  final String customerEmail;
  final String customerPhone;

  const ProductDetailPage({
    super.key,
    required this.product,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late Map<String, dynamic> product;

  bool isAdding = false;
  bool isSaving = false;
  bool isDeleting = false;

  @override
  void initState() {
    super.initState();
    product = Map<String, dynamic>.from(widget.product);
  }

  // =====================================================
  // MENAMPILKAN PESAN
  // =====================================================

  void showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : AppTheme.navy,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // =====================================================
  // MEMBUKA KERANJANG
  // =====================================================

  void openCart() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CartPage(
          customerName: widget.customerName,
          customerEmail: widget.customerEmail,
          customerPhone: widget.customerPhone,
        ),
      ),
    );
  }

  // =====================================================
  // EDIT PRODUK
  // =====================================================

  Future<void> editProduct() async {
    final id = int.tryParse(product['id']?.toString() ?? '');

    if (id == null || id <= 0) {
      showMessage('ID produk tidak valid', isError: true);
      return;
    }

    if (isSaving || isDeleting) return;

    setState(() {
      isSaving = true;
    });

    try {
      // Membuka halaman edit
      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => EditProductPage(product: product),
        ),
      );

      if (!mounted) return;

      // Jika edit dibatalkan
      if (result != true) return;

      // Mengambil data terbaru dari API
      final updatedProduct = await ProductService.getProductById(id);

      if (!mounted) return;

      setState(() {
        product = updatedProduct;
      });

      showMessage('Produk berhasil diperbarui');
    } catch (e) {
      if (!mounted) return;

      showMessage('Gagal memperbarui produk: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // =====================================================
  // HAPUS PRODUK
  // =====================================================

  Future<void> deleteProduct() async {
    final id = int.tryParse(product['id']?.toString() ?? '');

    if (id == null || id <= 0) {
      showMessage('ID produk tidak valid', isError: true);
      return;
    }

    if (isSaving || isDeleting) return;

    // Konfirmasi penghapusan
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Hapus Produk?',
            style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.navy),
          ),

          content: Text(
            'Apakah kamu yakin ingin menghapus '
            '"${product['name']}"?\n\n'
            'Produk yang dihapus tidak dapat dikembalikan.',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    setState(() {
      isDeleting = true;
    });

    try {
      // Mengirim DELETE ke API PHP
      await ProductService.deleteProduct(id);

      if (!mounted) return;

      // Kembali ke Home setelah berhasil dihapus
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      showMessage('Gagal menghapus produk: $e', isError: true);

      setState(() {
        isDeleting = false;
      });
    }
  }

  // =====================================================
  // GAMBAR PRODUK
  // =====================================================

  Widget buildProductImage() {
    final imageUrl = (product['image_url'] ?? '').toString().trim();

    return Container(
      width: double.infinity,
      height: 280,

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),

        child: ProductImage(
          url: imageUrl,
          fit: BoxFit.contain,
          placeholder: buildImagePlaceholder(),
        ),
      ),
    );
  }

  // Gambar pengganti jika gambar tidak tersedia
  Widget buildImagePlaceholder() {
    return Container(
      color: AppTheme.background,

      child: const Center(
        child: Icon(
          Icons.inventory_2_outlined,
          size: 110,
          color: AppTheme.blue,
        ),
      ),
    );
  }

  // =====================================================
  // TAMPILAN DETAIL PRODUK
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final String name = (product['name'] ?? 'Produk').toString();

    final String category = (product['category'] ?? 'Umum').toString();

    final String description =
        (product['description'] ?? '').toString().trim().isEmpty
        ? 'Tidak ada deskripsi produk'
        : product['description'].toString();

    final double price =
        double.tryParse((product['price'] ?? 0).toString()) ?? 0;

    final int stock = int.tryParse((product['stock'] ?? 0).toString()) ?? 0;

    final bool isBusy = isSaving || isDeleting || isAdding;

    return Scaffold(
      backgroundColor: AppTheme.background,

      // APP BAR
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        foregroundColor: AppTheme.navy,
        elevation: 0,

        title: const Text(
          'Detail Produk',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        actions: [
          IconButton(
            onPressed: openCart,
            icon: const Icon(Icons.shopping_cart_outlined),
          ),
        ],
      ),

      // BODY
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // GAMBAR PRODUK
            buildProductImage(),

            const SizedBox(height: 24),

            // KATEGORI
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),

              decoration: BoxDecoration(
                color: AppTheme.blue.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20),
              ),

              child: Text(
                category,
                style: const TextStyle(
                  color: AppTheme.blue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // NAMA PRODUK
            Text(
              name,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppTheme.navy,
              ),
            ),

            const SizedBox(height: 12),

            // HARGA
            Text(
              'Rp${price.toStringAsFixed(0)}',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppTheme.blue,
              ),
            ),

            const SizedBox(height: 24),

            // DESKRIPSI
            const Text(
              'Deskripsi Produk',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.navy,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              description,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 24),

            // STOK PRODUK
            Container(
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),

              child: Row(
                children: [
                  const Icon(Icons.inventory_outlined, color: AppTheme.blue),

                  const SizedBox(width: 12),

                  const Text(
                    'Stok tersedia',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),

                  const Spacer(),

                  Text(
                    '$stock produk',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.navy,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // TOMBOL KERANJANG
            SizedBox(
              width: double.infinity,
              height: 52,

              child: ElevatedButton.icon(
                onPressed: stock > 0 && !isBusy
                    ? () async {
                        if (isAdding) return;
                        setState(() => isAdding = true);
                        try {
                          await CartService.instance.addToCart(product);
                        } catch (e) {
                          if (mounted) showMessage(e.toString(), isError: true);
                          return;
                        } finally {
                          if (mounted) setState(() => isAdding = false);
                        }
                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).hideCurrentSnackBar();

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('$name ditambahkan ke keranjang'),
                            backgroundColor: AppTheme.navy,
                            behavior: SnackBarBehavior.floating,

                            action: SnackBarAction(
                              label: 'Lihat',
                              textColor: Colors.white,
                              onPressed: openCart,
                            ),
                          ),
                        );
                      }
                    : null,

                icon: const Icon(Icons.shopping_cart_outlined),

                label: const Text(
                  'Tambahkan ke Keranjang',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),

                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.navy,
                  foregroundColor: Colors.white,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // TOMBOL EDIT DAN HAPUS
            Row(
              children: [
                // EDIT PRODUK
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: !isBusy ? editProduct : null,

                    icon: isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.edit_outlined),

                    label: const Text('Edit Produk'),

                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.navy,
                      minimumSize: const Size(0, 50),

                      side: const BorderSide(color: AppTheme.navy),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // HAPUS PRODUK
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: !isBusy ? deleteProduct : null,

                    icon: isDeleting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.delete_outline),

                    label: const Text('Hapus Produk'),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 50),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
