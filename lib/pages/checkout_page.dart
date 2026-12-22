import '../widgets/shipping_picker.dart';
import '../services/store_api.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import '../services/cart_service.dart';
import '../services/order_service.dart';
import 'payment_page.dart';

class CheckoutPage extends StatefulWidget {
  final String customerName;
  final String customerEmail;
  final String customerPhone;

  const CheckoutPage({
    super.key,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  String paymentMethod = 'Midtrans';

  ShippingChoice? shipping;

  Future<void> selectShipping() async {
    FocusScope.of(context).unfocus();
    final selected = await showModalBottomSheet<ShippingChoice>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppTheme.background,
      builder: (_) => const ShippingPicker(),
    );
    if (!mounted || selected == null) return;
    setState(() => shipping = selected);
  }

  bool isLoading = false;
  bool isLoadingData = true;

  String get customerKey {
    final email = widget.customerEmail.trim().toLowerCase();
    final safeEmail = email.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');

    return 'customer_$safeEmail';
  }

  @override
  void initState() {
    super.initState();

    nameController.text = widget.customerName;
    emailController.text = widget.customerEmail;

    loadCustomerData();
  }

  // Mengambil nomor HP dari akun dan alamat dari penyimpanan lokal.
  Future<void> loadCustomerData() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    final key = customerKey;

    phoneController.text = widget.customerPhone.isNotEmpty
        ? widget.customerPhone
        : prefs.getString('${key}_phone') ?? '';

    addressController.text = prefs.getString('${key}_address') ?? '';

    setState(() {
      isLoadingData = false;
    });
  }

  // Menyimpan data pelanggan setelah pesanan berhasil.
  Future<void> saveCustomerData() async {
    final prefs = await SharedPreferences.getInstance();
    final key = customerKey;

    await prefs.setString('${key}_name', nameController.text.trim());

    await prefs.setString('${key}_phone', phoneController.text.trim());

    await prefs.setString('${key}_address', addressController.text.trim());
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  String formatRupiah(dynamic value) {
    final price = double.tryParse(value.toString()) ?? 0;
    return 'Rp${price.toStringAsFixed(0)}';
  }

  Future<void> processCheckout() async {
    if (isLoading || !_formKey.currentState!.validate()) return;
    if (CartService.instance.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Keranjang masih kosong')));
      return;
    }
    final choice = shipping;
    if (choice == null) { await selectShipping(); return; }
    setState(() => isLoading = true);
    try {
      final result = await OrderService.checkout(
        customerName:nameController.text.trim(),
        customerEmail:emailController.text.trim(),
        customerPhone:phoneController.text.trim(),
        shippingAddress:addressController.text.trim(),
        paymentMethod:'Midtrans',
        quoteId:choice.quote,
        rateIndex:choice.rate['index'] as int,
      );
      if (!mounted) return;
      if (result['success'] != true) throw Exception(result['message'] ?? 'Checkout gagal');
      final orderCode=result['order_code']?.toString() ?? '';
      if (orderCode.isEmpty) throw Exception('Kode pesanan tidak diterima server');
      CartService.instance.clearCart();
      try { await saveCustomerData(); } catch (_) {}
      setState(()=>isLoading=false);
      await Navigator.push(context,MaterialPageRoute(
        builder:(_)=>PaymentPage(orderCode:orderCode)));
    } catch(e) {
      if (!mounted) return;
      setState(()=>isLoading=false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content:Text('Checkout/pembayaran: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isLoading,
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: const Text('Checkout'),
          backgroundColor: AppTheme.navy,
          foregroundColor: AppTheme.white,
        ),
        body: isLoadingData
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informasi Pelanggan',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.navy,
                        ),
                      ),
                      const SizedBox(height: 18),

                      buildField(
                        controller: nameController,
                        label: 'Nama Lengkap',
                        icon: Icons.person_outline,
                      ),

                      buildField(
                        controller: emailController,
                        label: 'Email',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email wajib diisi';
                          }

                          if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                              .hasMatch(value.trim())) {
                            return 'Format email tidak valid';
                          }

                          return null;
                        },
                      ),

                      buildField(
                        controller: phoneController,
                        label: 'Nomor Telepon',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nomor telepon wajib diisi';
                          }

                          if (!RegExp(r'^[0-9+]{10,15}$')
                              .hasMatch(value.trim())) {
                            return 'Nomor telepon tidak valid';
                          }

                          return null;
                        },
                      ),

                      buildField(
                        controller: addressController,
                        label: 'Alamat Pengiriman',
                        icon: Icons.location_on_outlined,
                        maxLines: 3,
                      ),

                      Material(
                        color: AppTheme.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: AppTheme.gray),
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.local_shipping_outlined),
                          title: Text(shipping?.service ?? 'Pilih Pengiriman'),
                          subtitle: shipping == null
                              ? null
                              : Text(
                                  [
                                    shipping!.label,
                                    '${shipping!.weight} g',
                                    shipping!.etd,
                                  ].where((s) => s.isNotEmpty).join(' • '),
                                ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: isLoading ? null : selectShipping,
                        ),
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        'Metode Pembayaran',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.navy,
                        ),
                      ),
                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.gray),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: paymentMethod,
                            isExpanded: true,
                            items: const [
                              DropdownMenuItem(
                                value: 'Midtrans',
                                child: Text('Pembayaran Online (Midtrans Sandbox)'),
                              ),
                            ],
                            onChanged: isLoading
                                ? null
                                : (value) {
                                    if (value != null) {
                                      setState(() {
                                        paymentMethod = value;
                                      });
                                    }
                                  },
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total Item'),
                                Text(
                                  '${CartService.instance.totalItems}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total Berat'),
                                Text(
                                  shipping != null
                                      ? '${shipping!.weight} g'
                                      : CartService.instance.totalWeightLabel,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            if (shipping != null) ...[
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Subtotal'),
                                  Text(formatRupiah(shipping!.subtotal)),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Ongkos Kirim'),
                                  Text(
                                    formatRupiah(
                                      shipping!.rate['shipping_cost'],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Pembayaran',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  formatRupiah(
                                    shipping?.rate['total_amount'] ??
                                        CartService.instance.totalPrice,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.navy,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : processCheckout,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.navy,
                            foregroundColor: AppTheme.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Buat Pesanan',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        readOnly: isLoading || controller == emailController,
        onChanged: controller == addressController
            ? (_) {
                if (shipping != null) setState(() => shipping = null);
              }
            : null,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator:
            validator ??
            (value) {
              if (value == null || value.trim().isEmpty) {
                return '$label wajib diisi';
              }
              return null;
            },
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
