import 'dart:convert';
import 'package:http/http.dart' as http;
import 'store_api.dart';

class OrderService {
  static const String baseUrl = '${StoreApi.base}/orders';

  static Future<Map<String, dynamic>> checkout({
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    required String shippingAddress,
    required String paymentMethod,
    required String quoteId,
    required int rateIndex,
  }) async {
    final data = await StoreApi.request('orders/checkout.php', method: 'POST',
      body: {'customer_name':customerName,'customer_email':customerEmail,
        'customer_phone':customerPhone,'shipping_address':shippingAddress,
        'payment_method':paymentMethod,'quote_id':quoteId,'rate_index':rateIndex});
    return {'success':true,...Map<String,dynamic>.from(data)};
  }

  static Future<Map<String,dynamic>> createPayment(String orderCode) async {
    final data = await StoreApi.request('payment/create.php', method:'POST',
      body:{'order_code':orderCode});
    return Map<String,dynamic>.from(data);
  }

  static Future<Map<String,dynamic>> getPaymentStatus(String orderCode) async {
    final data = await StoreApi.request('payment/status.php',query:{'order_code':orderCode});
    return Map<String,dynamic>.from(data);
  }

  static Future<List<dynamic>> getOrderHistory({required String email}) async {
    final data = await StoreApi.request('orders/history.php');
    if (data is List) return data;
    return [];
  }

  static Future<Map<String,dynamic>> getInvoice(String orderCode) async {
    final data = await StoreApi.request('orders/invoice.php',query:{'order_code':orderCode});
    return Map<String,dynamic>.from(data);
  }
}
