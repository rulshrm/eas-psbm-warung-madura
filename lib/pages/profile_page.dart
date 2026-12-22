import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import 'login_page.dart';
import 'order_history_page.dart';

class ProfilePage extends StatelessWidget {
  final String customerEmail;
  final String customerName;
  final String customerPhone;

  const ProfilePage({
    super.key,
    required this.customerEmail,
    this.customerName = 'Pelanggan Warung Madura',
    required this.customerPhone,
  });

  Future<void> handleLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Logout'),
          content: const Text('Apakah kamu yakin ingin keluar dari akun?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    final logoutResult = await AuthService.logout();

    if (logoutResult['success'] != true) {
      debugPrint('Logout API: ${logoutResult['message']}');
    }

    CartService.instance.clearCart();

    final prefs = await SharedPreferences.getInstance();

    if (prefs.getString('saved_customer_email') == customerEmail) {
      await prefs.remove('saved_customer_email');
      await prefs.remove('saved_customer_name');
      await prefs.remove('saved_customer_phone');
      await prefs.remove('saved_customer_address');
    }

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Profil Saya'),
        backgroundColor: AppTheme.navy,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 55,
              backgroundColor: AppTheme.navy,
              child: const Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 15),
            Text(
              customerName,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              customerEmail,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 30),

            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.person_outline, color: AppTheme.navy),
                      title: const Text('Informasi Akun'),
                      subtitle: Text(customerName),
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(Icons.email_outlined, color: AppTheme.navy),
                      title: const Text('Email'),
                      subtitle: Text(customerEmail),
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(Icons.phone_outlined, color: AppTheme.navy),
                      title: const Text('Nomor Telepon'),
                      subtitle: Text(
                        customerPhone.isEmpty
                            ? 'Nomor telepon belum tersedia'
                            : customerPhone,
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        Icons.receipt_long_outlined,
                        color: AppTheme.navy,
                      ),
                      title: const Text('Riwayat Pesanan'),
                      subtitle: const Text('Lihat daftar pesanan kamu'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                OrderHistoryPage(email: customerEmail),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back),
                label: const Text('Kembali ke Beranda'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.navy,
                  side: BorderSide(color: AppTheme.navy),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => handleLogout(context),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
