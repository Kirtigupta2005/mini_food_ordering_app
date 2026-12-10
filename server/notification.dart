import 'dart:convert';
import 'dart:io';

import 'package:googleapis_auth/auth_io.dart';

Future<void> sendOrderNotification(Map<String, dynamic> order) async {
  final deviceId = order['device_id'] ?? '';
  if (deviceId.isEmpty) return;

  final file = File.fromUri(Platform.script.resolve('firebase_key.json'));
  if (!file.existsSync()) {
    stdout.writeln('firebase_key.json not found, so no notification was sent');
    return;
  }

  try {
    final keys = jsonDecode(file.readAsStringSync());
    final client = await clientViaServiceAccount(
      ServiceAccountCredentials.fromJson(keys),
      ['https://www.googleapis.com/auth/firebase.messaging'],
    );
    final project = keys['project_id'];
    final response = await client.post(
      Uri.parse(
        'https://fcm.googleapis.com/v1/projects/$project/messages:send',
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'message': {
          'fid': deviceId,
          'notification': {
            'title': 'Order Confirmed',
            'body': 'Your order #${order['order_id']} has been confirmed.',
          },
        },
      }),
    );
    client.close();
    stdout.writeln('Notification: ${response.statusCode} ${response.body}');
  } catch (error) {
    stdout.writeln('Notification failed: $error');
  }
}
