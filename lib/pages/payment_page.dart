import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/order_service.dart';
import '../theme/app_theme.dart';

class PaymentPage extends StatefulWidget {
  final String orderCode;
  const PaymentPage({super.key, required this.orderCode});
  @override
  State<PaymentPage> createState()=>_PaymentPageState();
}
class _PaymentPageState extends State<PaymentPage> {
  bool loading=true, opening=false;
  String status='pending', message='';
  @override void initState(){super.initState(); _prepare();}
  Future<void> _prepare() async {
    setState(()=>loading=true);
    try {
      final data=await OrderService.createPayment(widget.orderCode);
      status=data['payment_status']?.toString() ?? 'pending';
      final raw=data['redirect_url']?.toString() ?? '';
      if(raw.isNotEmpty) await _open(raw);
      message='Selesaikan pembayaran pada halaman Midtrans. Setelah itu periksa status pembayaran.';
    } catch(e){message=e.toString();}
    if(mounted)setState(()=>loading=false);
  }
  Future<void> _open(String value) async {
    final uri=Uri.tryParse(value);
    if(uri==null || !uri.hasScheme) throw Exception('URL pembayaran tidak valid');
    setState(()=>opening=true);
    final ok=await launchUrl(uri,mode:LaunchMode.externalApplication);
    if(mounted)setState(()=>opening=false);
    if(!ok) throw Exception('Tidak dapat membuka halaman pembayaran');
  }
  Future<void> _refresh() async {
    setState(()=>loading=true);
    try {
      final data=await OrderService.getPaymentStatus(widget.orderCode);
      status=data['payment_status']?.toString() ?? status;
      message='Status pembayaran: $status';
    }catch(e){message=e.toString();}
    if(mounted)setState(()=>loading=false);
  }
  @override Widget build(BuildContext context)=>Scaffold(
    backgroundColor:AppTheme.background,
    appBar:AppBar(title:const Text('Pembayaran'),backgroundColor:AppTheme.navy,foregroundColor:Colors.white),
    body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(
      mainAxisAlignment:MainAxisAlignment.center,children:[
        const Icon(Icons.payment,size:72,color:AppTheme.navy),
        const SizedBox(height:18),
        const Text('Pembayaran Midtrans',style:TextStyle(fontSize:21,fontWeight:FontWeight.bold)),
        const SizedBox(height:8),
        Text('Kode pesanan: ${widget.orderCode}',textAlign:TextAlign.center),
        const SizedBox(height:16),
        Text('Status: $status',style:const TextStyle(fontWeight:FontWeight.bold)),
        const SizedBox(height:12),
        if(loading) const CircularProgressIndicator(),
        Text(message,textAlign:TextAlign.center),
        const SizedBox(height:20),
        SizedBox(width:double.infinity,child:ElevatedButton(
          onPressed:loading?null:_prepare,child:const Text('Buka / Ulangi Pembayaran'))),
        SizedBox(width:double.infinity,child:OutlinedButton(
          onPressed:loading?null:_refresh,child:const Text('Periksa Status Pembayaran'))),
        TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Kembali'))
      ]))),
  );
}
