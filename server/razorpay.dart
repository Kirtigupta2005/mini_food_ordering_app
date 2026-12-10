import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

final Map<String, dynamic> keys = jsonDecode(
  File.fromUri(Platform.script.resolve('razorpay_keys.json'))
      .readAsStringSync(),
);

Future<Map<String, dynamic>> createRazorpayOrder(double amount) async {
  final login = '${keys['key_id']}:${keys['key_secret']}';
  final response = await http.post(
    Uri.parse('https://api.razorpay.com/v1/orders'),
    headers: {
      'Authorization': 'Basic ${base64Encode(utf8.encode(login))}',
      'Content-Type': 'application/json',
    },
    body: jsonEncode({'amount': (amount * 100).round(), 'currency': 'INR'}),
  );

  final data = jsonDecode(response.body);
  if (response.statusCode != 200) {
    return {'error': 'Razorpay: ${data['error']['description']}'};
  }
  return {
    'key': keys['key_id'],
    'razorpay_order_id': data['id'],
    'amount': data['amount'],
  };
}

bool isSignatureCorrect(
  String razorpayOrderId,
  String paymentId,
  String signature,
) {
  final hmac = Hmac(sha256, utf8.encode(keys['key_secret']));
  final mySignature = hmac.convert(utf8.encode('$razorpayOrderId|$paymentId'));
  return mySignature.toString() == signature;
}
