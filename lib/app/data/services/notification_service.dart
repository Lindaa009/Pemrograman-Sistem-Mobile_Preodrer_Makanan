import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  Future<void> init() async {
    final fcm = FirebaseMessaging.instance;
    await fcm.requestPermission();
    // TODO: simpan token ke Firestore agar server bisa mengirim notifikasi.
    // final token = await fcm.getToken();
  }
}
