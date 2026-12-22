import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../services/product_service.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final categoryController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();
  final imageController = TextEditingController();

  bool isSaving = false;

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

  // Menyimpan produk ke database melalui API
  Future<void> saveProduct() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await ProductService.createProduct(
        name: nameController.text.trim(),
        category: categoryController.text.trim(),
        description: descriptionController.text.trim(),
        price: double.parse(priceController.text.trim().replaceAll(',', '.')),
        stock: int.parse(stockController.text.trim()),
        imageUrl: imageController.text.trim(),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menambahkan produk: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // Widget input form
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
          'Tambah Produk',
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
                'Informasi Produk',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.navy,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Lengkapi informasi produk yang ingin ditambahkan.',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),

              const SizedBox(height: 25),

              // Nama produk
              buildInput(
                controller: nameController,
                label: 'Nama Produk',
                hint: 'Contoh: Beras Premium 5 kg',
                icon: Icons.inventory_2_outlined,
                requiredField: true,
              ),

              // Kategori
              buildInput(
                controller: categoryController,
                label: 'Kategori',
                hint: 'Contoh: Sembako, Makanan, Minuman, atau Rumah Tangga',
                icon: Icons.category_outlined,
                requiredField: true,
              ),

              // Deskripsi
              buildInput(
                controller: descriptionController,
                label: 'Deskripsi Produk',
                hint: 'Masukkan deskripsi produk',
                icon: Icons.description_outlined,
                maxLines: 4,
              ),

              // Harga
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

              // Stok
              buildInput(
                controller: stockController,
                label: 'Stok Produk',
                hint: 'Contoh: 50',
                icon: Icons.warehouse_outlined,
                keyboardType: TextInputType.number,
                requiredField: true,
                isStock: true,
              ),

              // URL gambar
              buildInput(
                controller: imageController,
                label: 'URL Gambar Produk',
                hint: 'https://example.com/gambar.jpg',
                icon: Icons.image_outlined,
              ),

              const SizedBox(height: 8),

              // Preview gambar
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

              // Tombol simpan
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : saveProduct,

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
                    isSaving ? 'Menyimpan...' : 'Simpan Produk',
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
