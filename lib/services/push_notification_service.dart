import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'notification_service.dart';

class PushNotificationService {
  static bool terkonfigurasi = false;
  static String? token;

  static Future<void> init() async {
    try {
      await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      token = await messaging.getToken();
      terkonfigurasi = token != null && token!.isNotEmpty;

      FirebaseMessaging.onMessage.listen((message) {
        final notif = message.notification;
        if (notif != null) {
          NotificationService().tampilkan(
            id: 201,
            judul: notif.title ?? 'SmartFix',
            isi: notif.body ?? '',
          );
        }
      });
    } catch (_) {
      terkonfigurasi = false;
      token = null;
    }
  }
}
