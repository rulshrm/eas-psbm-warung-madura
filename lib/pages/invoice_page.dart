import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../services/order_service.dart';
import '../theme/app_theme.dart';

class InvoicePage extends StatefulWidget {
  final String orderCode;
  const InvoicePage({super.key,required this.orderCode});
  @override State<InvoicePage> createState()=>_InvoicePageState();
}
class _InvoicePageState extends State<InvoicePage>{
  late Future<Map<String,dynamic>> future;
  @override void initState(){super.initState();future=OrderService.getInvoice(widget.orderCode);}
  String rp(dynamic v)=>'Rp${(double.tryParse('$v')??0).toStringAsFixed(0)}';
  Future<void> _pdf(Map<String,dynamic> d) async {
    final doc=pw.Document();
    final items=(d['items'] as List? ?? []);
    doc.addPage(pw.Page(pageFormat:PdfPageFormat.a4,build:(ctx)=>pw.Column(
      crossAxisAlignment:pw.CrossAxisAlignment.start,children:[
        pw.Text('WARUNG MADURA',style:pw.TextStyle(fontSize:24,fontWeight:pw.FontWeight.bold)),
        pw.Text('INVOICE',style:pw.TextStyle(fontSize:18)),
        pw.SizedBox(height:16),
        pw.Text('Nomor: ${d['order_code']}'),
        pw.Text('Tanggal: ${d['created_at']}'),
        pw.Text('Pelanggan: ${d['customer_name']}'),
        pw.Text('Email: ${d['customer_email']}'),
        pw.Text('Telepon: ${d['customer_phone']}'),
        pw.Text('Alamat: ${d['shipping_address']}'),
        pw.SizedBox(height:16),
        pw.Table.fromTextArray(headers:['Produk','Harga','Qty','Subtotal'],
          data:items.map((x)=>[x['product_name'],rp(x['price']), '${x['quantity']}',rp(x['subtotal'])]).toList()),
        pw.SizedBox(height:14),
        pw.Text('Subtotal: ${rp(d['subtotal'])}'),
        pw.Text('Ongkos kirim: ${rp(d['shipping_cost'])}'),
        pw.Text('Total: ${rp(d['total_amount'])}',style:pw.TextStyle(fontWeight:pw.FontWeight.bold,fontSize:16)),
        pw.SizedBox(height:8),
        pw.Text('Kurir: ${d['courier']??'-'} / ${d['service']??'-'}'),
        pw.Text('Pembayaran: ${d['payment_method']??'-'}'),
        pw.Text('Status pembayaran: ${d['payment_status']??'-'}'),
        pw.SizedBox(height:20),
        pw.Text('Terima kasih telah berbelanja di Warung Madura.')
      ])));
    await Printing.layoutPdf(onLayout:(format)=>doc.save());
  }
  @override Widget build(BuildContext context)=>Scaffold(
    backgroundColor:AppTheme.background,
    appBar:AppBar(title:const Text('Invoice'),backgroundColor:AppTheme.navy,foregroundColor:Colors.white),
    body:FutureBuilder<Map<String,dynamic>>(future:future,builder:(context,s){
      if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
      if(s.hasError)return Center(child:Text('Gagal memuat invoice: ${s.error}'));
      final d=s.data!; final items=(d['items'] as List? ?? []);
      return ListView(padding:const EdgeInsets.all(18),children:[
        const Text('WARUNG MADURA',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:AppTheme.navy)),
        const Text('INVOICE PEMBELIAN'),
        const Divider(),
        Text('Nomor: ${d['order_code']}'),
        Text('Tanggal: ${d['created_at']}'),
        Text('Pelanggan: ${d['customer_name']}'),
        Text('Email: ${d['customer_email']}'),
        Text('Telepon: ${d['customer_phone']}'),
        Text('Alamat: ${d['shipping_address']}'),
        const Divider(),
        const Text('Detail Barang',style:TextStyle(fontWeight:FontWeight.bold)),
        ...items.map((x)=>ListTile(title:Text('${x['product_name']} x${x['quantity']}'),subtitle:Text(rp(x['price'])),trailing:Text(rp(x['subtotal'])))),
        const Divider(),
        _line('Subtotal',rp(d['subtotal'])),
        _line('Ongkos kirim',rp(d['shipping_cost'])),
        _line('Total pembayaran',rp(d['total_amount']),bold:true),
        _line('Kurir / layanan','${d['courier']??'-'} / ${d['service']??'-'}'),
        _line('Metode pembayaran','${d['payment_method']??'-'}'),
        _line('Status pembayaran','${d['payment_status']??'-'}',bold:true),
        const SizedBox(height:18),
        ElevatedButton.icon(onPressed:()=>_pdf(d),icon:const Icon(Icons.picture_as_pdf),label:const Text('Unduh / Cetak PDF'))
      ]);
    }));
  Widget _line(String a,String b,{bool bold=false})=>Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Row(
    mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Expanded(child:Text(a,style:TextStyle(fontWeight:bold?FontWeight.bold:FontWeight.normal))),Text(b,style:TextStyle(fontWeight:bold?FontWeight.bold:FontWeight.normal))]));
}
