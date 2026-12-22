import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/order_service.dart';
import 'invoice_page.dart';
import 'payment_page.dart';

class OrderHistoryPage extends StatefulWidget {
  final String email;

  const OrderHistoryPage({
    super.key,
    required this.email,
  });

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  late Future<List<dynamic>> ordersFuture;

  @override
  void initState() {
    super.initState();
    ordersFuture = OrderService.getOrderHistory(
      email: widget.email,
    );
  }

  String formatRupiah(dynamic price) {
    final value = double.tryParse(price.toString()) ?? 0;
    return 'Rp${value.toStringAsFixed(0)}';
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Selesai':
        return Colors.green;
      case 'Dikirim':
        return Colors.blue;
      case 'Diproses':
        return Colors.orange;
      case 'Dibatalkan':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void refreshHistory() {
    setState(() {
      ordersFuture = OrderService.getOrderHistory(
        email: widget.email,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Riwayat Pesanan'),
        backgroundColor: AppTheme.navy,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: refreshHistory,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Gagal memuat riwayat pesanan',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: refreshHistory,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final orders = snapshot.data ?? [];

          if (orders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 80,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Belum Ada Pesanan',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Pesanan yang kamu buat akan muncul di sini.',
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              refreshHistory();
              await ordersFuture;
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                final status = order['status']?.toString() ?? '-';
                final items = order['items'] as List<dynamic>? ?? [];

                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            const Icon(
                              Icons.receipt_long,
                              color: Colors.blue,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: getStatusColor(status)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  color: getStatusColor(status),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Text(
                          order['order_code']?.toString() ?? '-',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          'Tanggal: ${order['created_at'] ?? '-'}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),

                        const Divider(height: 25),

                        const Text(
                          'Detail Produk',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        ...items.map((item) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item['product_name']} x${item['quantity']}',
                                  ),
                                ),
                                Text(
                                  formatRupiah(item['subtotal']),
                                ),
                              ],
                            ),
                          );
                        }),

                        const Divider(height: 25),

                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Pembayaran',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              formatRupiah(order['total_amount']),
                              style: TextStyle(
                                color: AppTheme.navy,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        Text('Subtotal: ${formatRupiah(order['subtotal'] ?? 0)}',
                          style: const TextStyle(fontSize: 12)),
                        Text('Ongkos kirim: ${formatRupiah(order['shipping_cost'] ?? 0)}',
                          style: const TextStyle(fontSize: 12)),
                        Text('Pengiriman: ${order['courier'] ?? '-'} / ${order['service'] ?? '-'}',
                          style: const TextStyle(fontSize: 12)),
                        Text('Alamat: ${order['shipping_address'] ?? '-'}',
                          style: const TextStyle(fontSize: 12)),
                        Text('Pembayaran: ${order['payment_method'] ?? '-'}',
                          style: const TextStyle(fontSize: 12)),

                        const SizedBox(height: 8),
                        Text('Status pembayaran: ${order['payment_status'] ?? 'unpaid'}',
                          style: const TextStyle(fontSize: 12)),
                        if (['pending', 'unpaid'].contains(
                          (order['payment_status'] ?? '').toString().toLowerCase()))
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => PaymentPage(
                                  orderCode: order['order_code'].toString()))),
                              icon: const Icon(Icons.payment),
                              label: const Text('Lanjutkan Pembayaran'),
                            ),
                          ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => InvoicePage(
                                orderCode: order['order_code'].toString()))),
                            icon: const Icon(Icons.receipt_long),
                            label: const Text('Lihat Invoice'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
