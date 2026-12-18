import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/order_model.dart';

class NotificationService {
  static const _channelId = 'pesanan';
  static const _channelName = 'Pesanan';
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    try {
      final initialized = await _notifications.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
          macOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
          web: WebInitializationSettings(),
        ),
      );
      _initialized = initialized ?? true;

      final android = _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: 'Pemberitahuan pesanan masuk dan perubahan status.',
          importance: Importance.high,
        ),
      );
      await android?.requestNotificationsPermission();
    } catch (error, stackTrace) {
      debugPrint('Gagal menyiapkan notifikasi lokal: $error\n$stackTrace');
    }

    try {
      await FirebaseMessaging.instance.requestPermission();
    } catch (error, stackTrace) {
      debugPrint('Gagal meminta izin Firebase Messaging: $error\n$stackTrace');
    }
  }

  Future<void> showNewOrder(OrderModel order) => _show(
        order,
        title: 'Pesanan baru',
        body: '${order.buyerName} memesan: ${order.summary}',
      );

  Future<void> showStatusChanged(OrderModel order) => _show(
        order,
        title: 'Status pesanan diperbarui',
        body: '${order.buyerName}: ${_statusLabel(order.status)}',
      );

  Future<void> _show(
    OrderModel order, {
    required String title,
    required String body,
  }) async {
    if (!_initialized) return;
    try {
      await _notifications.show(
        id: order.id.hashCode & 0x7fffffff,
        title: title,
        body: body,
        payload: order.id,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription:
                'Pemberitahuan pesanan masuk dan perubahan status.',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
          macOS: DarwinNotificationDetails(),
          web: WebNotificationDetails(),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Gagal menampilkan notifikasi lokal: $error\n$stackTrace');
    }
  }

  String _statusLabel(String status) => switch (status) {
        OrderStatus.menunggu => 'Menunggu',
        OrderStatus.diproses => 'Diproses',
        OrderStatus.siap => 'Siap',
        OrderStatus.selesai => 'Selesai',
        OrderStatus.ditolak => 'Ditolak',
        _ => status,
      };
}
