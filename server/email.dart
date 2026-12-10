import 'dart:convert';
import 'dart:io';

import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

Future<void> sendOrderEmail(Map<String, dynamic> order, String email) async {
  final text =
      'Hi ${order['name']},\n\n'
      'Your order is confirmed.\n\n'
      'Order ID: ${order['order_id']}\n'
      'Amount: Rs. ${order['amount'].toStringAsFixed(2)}\n'
      'Payment Status: ${order['payment_status']}\n\n'
      'Thank you for ordering!';

  final file = File.fromUri(Platform.script.resolve('email_keys.json'));
  if (!file.existsSync()) {
    stdout.writeln('email_keys.json not found, so email was not sent:\n$text');
    return;
  }

  try {
    final keys = jsonDecode(file.readAsStringSync());
    final message = Message()
      ..from = Address(keys['email'], 'Food Ordering App')
      ..recipients.add(email)
      ..subject = 'Order ${order['order_id']} confirmed'
      ..text = text;
    await send(message, gmail(keys['email'], keys['app_password']));
    stdout.writeln('Email sent to $email');
  } catch (error) {
    stdout.writeln('Email failed: $error');
  }
}
