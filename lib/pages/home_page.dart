import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../services/product_service.dart';
import '../services/cart_service.dart';
import '../widgets/product_image.dart';

import 'product_detail_page.dart';
import 'profile_page.dart';
import 'cart_page.dart';
import 'add_product_page.dart';

class HomePage extends StatefulWidget {
  final String customerName;
  final String customerEmail;
  final String customerPhone;

  const HomePage({
    super.key,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<dynamic>> productsFuture;

  final TextEditingController searchController = TextEditingController();

  String searchQuery = '';
  String selectedCategory = 'Semua';

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // =====================================================
  // MENGAMBIL PRODUK DARI API
  // =====================================================

  void loadProducts() {
    productsFuture = ProductService.getProducts();
  }

  void reloadProducts() {
    if (!mounted) return;

    setState(() {
      loadProducts();
    });
  }

  Future<void> refreshProducts() async {
    reloadProducts();

    try {
      await productsFuture;
    } catch (_) {
      // Error ditampilkan melalui FutureBuilder.
    }
  }

  // =====================================================
  // PENCARIAN DAN FILTER KATEGORI
  // =====================================================

  List<dynamic> filterProducts(List<dynamic> products) {
    return products.where((product) {
      final name = (product['name'] ?? '').toString().toLowerCase();

      final category = (product['category'] ?? '').toString().toLowerCase();

      final query = searchQuery.trim().toLowerCase();

      final matchesSearch = name.contains(query) || category.contains(query);

      bool matchesCategory = true;

      if (selectedCategory == 'Lainnya') {
        matchesCategory = !{
          'sembako',
          'makanan',
          'minuman',
          'rumah tangga',
        }.contains(category);
      } else if (selectedCategory != 'Semua') {
        matchesCategory = category == selectedCategory.toLowerCase();
      }

      return matchesSearch && matchesCategory;
    }).toList();
  }

  // =====================================================
  // TAMBAH PRODUK
  // =====================================================

  Future<void> openAddProduct() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const AddProductPage()),
    );

    if (!mounted) return;

    if (result == true) {
      reloadProducts();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk berhasil ditambahkan'),
          backgroundColor: AppTheme.coral,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // =====================================================
  // DETAIL PRODUK
  // =====================================================

  Future<void> openProductDetail(Map<String, dynamic> product) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailPage(
          product: product,
          customerName: widget.customerName,
          customerEmail: widget.customerEmail,
          customerPhone: widget.customerPhone,
        ),
      ),
    );

    if (!mounted) return;

    // Memperbarui katalog setelah edit atau hapus.
    reloadProducts();
  }

  // =====================================================
  // KERANJANG
  // =====================================================

  void openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartPage(
          customerName: widget.customerName,
          customerEmail: widget.customerEmail,
          customerPhone: widget.customerPhone,
        ),
      ),
    );
  }

  // =====================================================
  // PROFIL
  // =====================================================

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfilePage(
          customerName: widget.customerName,
          customerEmail: widget.customerEmail,
          customerPhone: widget.customerPhone,
        ),
      ),
    );
  }

  // =====================================================
  // FORMAT HARGA
  // =====================================================

  String formatPrice(dynamic value) {
    final price = double.tryParse(value.toString()) ?? 0;
    return price.toStringAsFixed(0);
  }

  // =====================================================
  // TAMPILAN UTAMA
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,

      // APP BAR
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppTheme.background,
        elevation: 0,

        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.paleGreen,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.storefront_rounded,
                color: AppTheme.navy,
                size: 23,
              ),
            ),
            const SizedBox(width: 11),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Warung Madura',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.navy,
                      fontSize: 17,
                    ),
                  ),
                  Text(
                    'TOKO HARIAN • BELANJA HEMAT',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppTheme.muted,
                      fontSize: 9,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        actions: [
          // KERANJANG
          AnimatedBuilder(
            animation: CartService.instance,
            builder: (context, child) {
              final totalItems = CartService.instance.totalItems;

              return Stack(
                children: [
                  IconButton(
                    onPressed: openCart,
                    icon: const Icon(
                      Icons.shopping_cart_outlined,
                      color: AppTheme.navy,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.paleGreen,
                    ),
                  ),

                  if (totalItems > 0)
                    Positioned(
                      right: 5,
                      top: 5,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppTheme.gold,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          '$totalItems',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppTheme.navy,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          // PROFIL
          IconButton(
            onPressed: openProfile,
            icon: const Icon(Icons.person_outline, color: AppTheme.navy),
            style: IconButton.styleFrom(backgroundColor: AppTheme.paleGreen),
          ),
        ],
      ),

      // TOMBOL TAMBAH PRODUK
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openAddProduct,
        backgroundColor: AppTheme.navy,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Tambah Produk',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      // BODY
      body: RefreshIndicator(
        onRefresh: refreshProducts,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildWelcomeBanner(),
                  const SizedBox(height: 24),
                  TextField(
                    controller: searchController,
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari sembako, camilan, dan lainnya...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                searchController.clear();
                                setState(() {
                                  searchQuery = '';
                                });
                              },
                              icon: const Icon(Icons.close),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Belanja berdasarkan kategori',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildCategory(Icons.apps, 'Semua'),
                        const SizedBox(width: 10),
                        _buildCategory(Icons.rice_bowl_outlined, 'Sembako'),
                        const SizedBox(width: 10),
                        _buildCategory(Icons.fastfood_outlined, 'Makanan'),
                        const SizedBox(width: 10),
                        _buildCategory(Icons.local_drink_outlined, 'Minuman'),
                        const SizedBox(width: 10),
                        _buildCategory(
                          Icons.cleaning_services_outlined,
                          'Rumah Tangga',
                        ),
                        const SizedBox(width: 10),
                        _buildCategory(Icons.more_horiz, 'Lainnya'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pilihan buat kamu',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.ink,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Temukan kebutuhan harian favoritmu',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppTheme.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Muat ulang produk',
                        onPressed: reloadProducts,
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: AppTheme.navy,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: AppTheme.paleGreen,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // DATA PRODUK API
                  FutureBuilder<List<dynamic>>(
                    future: productsFuture,

                    builder: (context, snapshot) {
                      // LOADING
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(30),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      // ERROR
                      if (snapshot.hasError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),

                            child: Column(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                  size: 45,
                                ),

                                const SizedBox(height: 10),

                                const Text(
                                  'Gagal memuat produk',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  '${snapshot.error}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                ElevatedButton.icon(
                                  onPressed: reloadProducts,
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Coba Lagi'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      // DATA PRODUK
                      final allProducts = snapshot.data ?? [];

                      final products = filterProducts(allProducts);

                      // KOSONG
                      if (products.isEmpty) {
                        final isCatalogEmpty = allProducts.isEmpty;
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 32,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppTheme.gray),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 68,
                                height: 68,
                                decoration: BoxDecoration(
                                  color: AppTheme.paleGreen,
                                  borderRadius: BorderRadius.circular(22),
                                ),
                                child: Icon(
                                  isCatalogEmpty
                                      ? Icons.storefront_outlined
                                      : Icons.search_off_rounded,
                                  color: AppTheme.navy,
                                  size: 34,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                isCatalogEmpty
                                    ? 'Katalog sedang disiapkan'
                                    : 'Produk tidak ditemukan',
                                style: const TextStyle(
                                  color: AppTheme.ink,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                isCatalogEmpty
                                    ? 'Produk pilihan segera hadir di sini.'
                                    : 'Coba kata kunci atau kategori lainnya.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppTheme.muted,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      // GRID PRODUK
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth >= 900
                              ? 4
                              : constraints.maxWidth >= 600
                              ? 3
                              : 2;
                          return GridView.builder(
                            itemCount: products.length,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: columns == 2 ? 0.72 : 0.82,
                                ),
                            itemBuilder: (context, index) {
                              final product = Map<String, dynamic>.from(
                                products[index],
                              );
                              return _buildProduct(product);
                            },
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.navy, AppTheme.blue],
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -8,
            top: 8,
            child: Icon(
              Icons.shopping_basket_rounded,
              size: 112,
              color: AppTheme.white.withValues(alpha: 0.12),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.gold,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'TOKO HARIAN ANDALANMU',
                  style: TextStyle(
                    color: AppTheme.navy,
                    fontSize: 10,
                    letterSpacing: 1,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 17),
              const Text(
                'Belanja harian,\nlebih praktis.',
                style: TextStyle(
                  color: AppTheme.white,
                  fontSize: 27,
                  height: 1.15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                'Halo, ${widget.customerName}. Temukan kebutuhan rumahmu di sini.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppTheme.white.withValues(alpha: 0.85),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              const Row(
                children: [
                  Icon(
                    Icons.local_offer_outlined,
                    color: AppTheme.gold,
                    size: 16,
                  ),
                  SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      'Hemat, lengkap, dekat dari rumah',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppTheme.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =====================================================
  // WIDGET KATEGORI
  // =====================================================

  Widget _buildCategory(IconData icon, String name) {
    final isSelected = selectedCategory == name;

    return ChoiceChip(
      selected: isSelected,
      showCheckmark: false,
      onSelected: (_) {
        setState(() {
          selectedCategory = name;
        });
      },
      avatar: Icon(
        icon,
        size: 18,
        color: isSelected ? AppTheme.white : AppTheme.blue,
      ),
      label: Text(name),
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.white : AppTheme.ink,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        fontSize: 12,
      ),
      backgroundColor: AppTheme.white,
      selectedColor: AppTheme.navy,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      side: BorderSide(color: isSelected ? AppTheme.navy : AppTheme.gray),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    );
  }

  // =====================================================
  // KARTU PRODUK
  // =====================================================

  Widget _buildProduct(Map<String, dynamic> product) {
    final String name = (product['name'] ?? 'Produk').toString();

    final String category = (product['category'] ?? '').toString();

    final String stock = (product['stock'] ?? '0').toString();

    final String imageUrl = (product['image_url'] ?? '').toString().trim();

    final String price = formatPrice(product['price'] ?? 0);
    final int availableStock = int.tryParse(stock) ?? 0;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        openProductDetail(product);
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.gray),
          boxShadow: [
            BoxShadow(
              color: AppTheme.navy.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: ProductImage(
                      url: imageUrl,
                      fit: BoxFit.cover,
                      placeholder: _buildImagePlaceholder(),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.paleGold,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        category.isEmpty ? 'Produk' : category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.coral,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: AppTheme.ink,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Rp$price',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  availableStock > 0
                      ? Icons.check_circle
                      : Icons.remove_circle_outline,
                  size: 13,
                  color: availableStock > 0 ? AppTheme.blue : AppTheme.muted,
                ),
              ],
            ),
            Text(
              availableStock > 0 ? 'Stok tersedia' : 'Stok habis',
              style: const TextStyle(color: AppTheme.muted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // PLACEHOLDER GAMBAR
  // =====================================================

  Widget _buildImagePlaceholder() {
    return Container(
      color: AppTheme.background,

      child: const Center(
        child: Icon(Icons.inventory_2_outlined, size: 65, color: AppTheme.blue),
      ),
    );
  }
}
