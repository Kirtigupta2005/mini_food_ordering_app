import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../utils/show_message.dart';

String deviceId = '';

Future<void> startNotifications() async {
  if (kIsWeb) return;

  try {
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();

    messaging.onRegistered.listen((id) {
      deviceId = id;
      debugPrint('Firebase ID: $id');
    });
    await messaging.register();

    FirebaseMessaging.onMessage.listen((message) {
      showMessage(message.notification?.body ?? 'New notification');
    });
  } catch (e) {
    debugPrint('Firebase error: $e');
  }
}
