import 'package:flutter/material.dart';

import '../services/store_api.dart';
import '../services/cart_service.dart';
import '../theme/app_theme.dart';

class ShippingChoice {
  final String quote, label;
  final int weight;
  final double subtotal;
  final Map<String, dynamic> rate;

  ShippingChoice(Map<String, dynamic> data, this.rate)
    : quote = data['quote_id'],
      label = data['destination_label'],
      weight = data['weight_grams'],
      subtotal = double.parse(data['subtotal'].toString());
  String get service =>
      "${rate['courier'].toString().toUpperCase()} • ${rate['service']}";
  String get etd => rate['etd']?.toString() ?? '';
}

class ShippingPicker extends StatefulWidget {
  const ShippingPicker({super.key});

  @override
  State<ShippingPicker> createState() => _ShippingPickerState();
}

class _ShippingPickerState extends State<ShippingPicker> {
  final search = TextEditingController();
  List<dynamic> places = [];
  Map<String, dynamic>? place;
  List<ShippingChoice> choices = [];
  String courier = 'jne';
  String? error;
  bool busy = false;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> run() async {
    if (busy) return;
    FocusScope.of(context).unfocus();
    final destination = place;
    final keyword = search.text.trim();
    if (destination == null && keyword.length < 3) {
      setState(() => error = 'Ketik minimal 3 karakter.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
      places = [];
      choices = [];
    });
    try {
      if (destination == null) {
        final result = await StoreApi.request(
          'shipping/destinations.php',
          query: {'search': keyword},
        );
        if (!mounted) return;
        places = result as List;
        if (places.isEmpty) {
          error = 'Tujuan tidak ditemukan. Coba kode pos atau nama kelurahan.';
        }
      } else {
        final result = await StoreApi.request(
          'shipping/cost.php',
          method: 'POST',
          body: {
            'destination': destination,
            'courier': courier,
            'fingerprint': CartService.instance.fingerprint,
          },
        );
        if (!mounted) return;
        choices = (result['rates'] as List)
            .map((r) => ShippingChoice(result, r))
            .toList();
        if (choices.isEmpty) error = 'Tidak ada layanan. Pilih kurir lain.';
      }
    } catch (e) {
      error = e.toString();
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Pengiriman',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.navy,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Total Berat: ${choices.isNotEmpty ? "${choices.first.weight} g" : CartService.instance.totalWeightLabel}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.navy,
                ),
              ),
              const SizedBox(height: 10),
              if (place == null) ...[
                TextField(
                  controller: search,
                  enabled: !busy,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => run(),
                  onChanged: (_) => setState(() {
                    places = [];
                    error = null;
                  }),
                  decoration: InputDecoration(
                    labelText: 'Kelurahan atau kode pos',
                    suffixIcon: IconButton(
                      tooltip: 'Cari tujuan',
                      onPressed: busy ? null : run,
                      icon: const Icon(Icons.search),
                    ),
                  ),
                ),
                for (final p in places)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(p['label']),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => setState(() {
                      place = p;
                      places = [];
                      error = null;
                    }),
                  ),
              ] else ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(place!['label']),
                  trailing: TextButton(
                    onPressed: busy
                        ? null
                        : () => setState(() {
                            place = null;
                            choices = [];
                            error = null;
                          }),
                    child: const Text('Ubah'),
                  ),
                ),
                DropdownButton<String>(
                  value: courier,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 'jne', child: Text('JNE')),
                    DropdownMenuItem(value: 'jnt', child: Text('J&T Express')),
                    DropdownMenuItem(value: 'sicepat', child: Text('SiCepat')),
                  ],
                  onChanged: busy
                      ? null
                      : (v) => setState(() {
                          courier = v!;
                          choices = [];
                          error = null;
                        }),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: busy ? null : run,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.navy,
                  ),
                  child: const Text('Cek Ongkir'),
                ),
                for (final c in choices)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(c.service),
                    subtitle: Text(
                      c.etd.isEmpty
                          ? '${c.weight} g'
                          : '${c.weight} g • ${c.etd}',
                    ),
                    trailing: Text(
                      "Rp${c.rate['shipping_cost']}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onTap: () => Navigator.pop(context, c),
                  ),
              ],
              if (busy)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
