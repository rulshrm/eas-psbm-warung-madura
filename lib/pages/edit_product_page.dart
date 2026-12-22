import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../services/product_service.dart';

class EditProductPage extends StatefulWidget {
  final Map<String, dynamic> product;

  const EditProductPage({super.key, required this.product});

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController categoryController;
  late final TextEditingController descriptionController;
  late final TextEditingController priceController;
  late final TextEditingController stockController;
  late final TextEditingController imageController;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    // Mengisi form dengan data produk sebelumnya
    nameController = TextEditingController(
      text: widget.product['name']?.toString() ?? '',
    );

    categoryController = TextEditingController(
      text: widget.product['category']?.toString() ?? '',
    );

    descriptionController = TextEditingController(
      text: widget.product['description']?.toString() ?? '',
    );

    priceController = TextEditingController(
      text: widget.product['price']?.toString() ?? '',
    );

    stockController = TextEditingController(
      text: widget.product['stock']?.toString() ?? '',
    );

    imageController = TextEditingController(
      text: widget.product['image_url']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    categoryController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    stockController.dispose();
    imageController.dispose();
    super.dispose();
  }

  // Menyimpan perubahan produk
  Future<void> updateProduct() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final id = int.tryParse(widget.product['id']?.toString() ?? '');

    if (id == null || id <= 0) {
      showMessage('ID produk tidak valid', isError: true);
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await ProductService.updateProduct(
        id: id,
        name: nameController.text.trim(),
        category: categoryController.text.trim(),
        description: descriptionController.text.trim(),
        price: double.parse(priceController.text.trim().replaceAll(',', '.')),
        stock: int.parse(stockController.text.trim()),
        imageUrl: imageController.text.trim(),
      );

      if (!mounted) return;

      showMessage('Produk berhasil diperbarui');

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      showMessage('Gagal memperbarui produk: $e', isError: true);
    }
  }

  // Menampilkan pesan
  void showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : AppTheme.navy,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Widget input
  Widget buildInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool requiredField = false,
    bool isPrice = false,
    bool isStock = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,

        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.white,

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppTheme.blue, width: 1.5),
          ),
        ),

        validator: (value) {
          final text = value?.trim() ?? '';

          if (requiredField && text.isEmpty) {
            return '$label wajib diisi';
          }

          if (isPrice && text.isNotEmpty) {
            final number = double.tryParse(text.replaceAll(',', '.'));

            if (number == null || number < 0) {
              return 'Masukkan harga yang valid';
            }
          }

          if (isStock && text.isNotEmpty) {
            final number = int.tryParse(text);

            if (number == null || number < 0) {
              return 'Stok harus berupa bilangan bulat positif';
            }
          }

          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,

      appBar: AppBar(
        backgroundColor: AppTheme.background,
        foregroundColor: AppTheme.navy,
        elevation: 0,

        title: const Text(
          'Edit Produk',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ubah Informasi Produk',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.navy,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Perbarui informasi produk sesuai kebutuhan.',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),

              const SizedBox(height: 25),

              // NAMA PRODUK
              buildInput(
                controller: nameController,
                label: 'Nama Produk',
                icon: Icons.inventory_2_outlined,
                requiredField: true,
              ),

              // KATEGORI
              buildInput(
                controller: categoryController,
                label: 'Kategori',
                icon: Icons.category_outlined,
                requiredField: true,
              ),

              // DESKRIPSI
              buildInput(
                controller: descriptionController,
                label: 'Deskripsi Produk',
                icon: Icons.description_outlined,
                maxLines: 4,
              ),

              // HARGA
              buildInput(
                controller: priceController,
                label: 'Harga Produk',
                hint: 'Contoh: 5000',
                icon: Icons.payments_outlined,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                requiredField: true,
                isPrice: true,
              ),

              // STOK
              buildInput(
                controller: stockController,
                label: 'Stok Produk',
                hint: 'Contoh: 50',
                icon: Icons.warehouse_outlined,
                keyboardType: TextInputType.number,
                requiredField: true,
                isStock: true,
              ),

              // URL GAMBAR
              buildInput(
                controller: imageController,
                label: 'URL Gambar Produk',
                hint: 'Masukkan URL gambar',
                icon: Icons.image_outlined,
              ),

              const SizedBox(height: 8),

              // PREVIEW GAMBAR
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: imageController,

                builder: (context, value, child) {
                  final url = value.text.trim();

                  if (url.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return Container(
                    width: double.infinity,
                    height: 180,
                    margin: const EdgeInsets.only(bottom: 20),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),

                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),

                      child: Image.network(
                        url,
                        fit: BoxFit.contain,

                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Text(
                              'Gambar tidak dapat ditampilkan',
                              style: TextStyle(color: Colors.grey),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 15),

              // TOMBOL SIMPAN
              SizedBox(
                width: double.infinity,
                height: 54,

                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : updateProduct,

                  icon: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.save_outlined),

                  label: Text(
                    isSaving ? 'Menyimpan Perubahan...' : 'Simpan Perubahan',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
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

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
