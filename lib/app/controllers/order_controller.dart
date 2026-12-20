import 'dart:async';

import 'package:get/get.dart';

import '../data/models/order_model.dart';
import '../data/services/auth_service.dart';
import '../data/services/notification_service.dart';
import '../data/services/order_service.dart';
import '../data/services/whatsapp_service.dart';
import '../utils/message_templates.dart';
import '../utils/phone_utils.dart';
import '../views/widgets/whatsapp_sheet.dart';

class OrderController extends GetxController {
  final OrderService _service;
  final AuthService _auth;
  final NotificationService _notifications;
  final WhatsAppService _whatsApp;
  OrderController(
      this._service, this._auth, this._notifications, this._whatsApp);

  final orders = <OrderModel>[].obs;
  final isLoading = true.obs;
  final errorMessage = RxnString();
  final filter = OrderStatus.menunggu.obs;

  StreamSubscription<List<OrderModel>>? _sub;
  final _notifiedOrderIds = <String>{};
  bool _receivedInitialSnapshot = false;

  List<OrderModel> get filtered =>
      orders.where((o) => o.status == filter.value).toList();

  int countOf(String status) => orders.where((o) => o.status == status).length;

  int get todayCount {
    final n = DateTime.now();
    return orders
        .where((o) =>
            o.createdAt.year == n.year &&
            o.createdAt.month == n.month &&
            o.createdAt.day == n.day)
        .length;
  }

  OrderModel? byId(String id) => orders.firstWhereOrNull((o) => o.id == id);

  @override
  void onInit() {
    super.onInit();
    listen();
  }

  void listen() {
    isLoading.value = true;
    errorMessage.value = null;
    _sub?.cancel();
    _sub = _service.watch(_auth.uid).listen((list) {
      if (_receivedInitialSnapshot) {
        for (final order in list) {
          if (order.source.isEmpty &&
              order.status == OrderStatus.menunggu &&
              _notifiedOrderIds.add(order.id)) {
            unawaited(_notifications.showNewOrder(order));
          }
        }
      } else {
        _notifiedOrderIds.addAll(list.map((order) => order.id));
        _receivedInitialSnapshot = true;
      }
      orders.assignAll(list);
      isLoading.value = false;
    }, onError: (_) {
      isLoading.value = false;
      errorMessage.value = 'Gagal memuat pesanan';
    });
  }

  Future<void> advance(OrderModel o) async {
    final next = OrderStatus.next(o.status);
    if (next == null) return;
    await _change(o, next);
  }

  Future<void> reject(OrderModel o) => _change(o, OrderStatus.ditolak);

  String get stallName {
    final displayName = _auth.currentUser?.displayName?.trim();
    return displayName == null || displayName.isEmpty
        ? 'Dapur Rumahan'
        : displayName;
  }

  /// Tombol "Hubungi via WhatsApp": buka pratinjau pesan siap kirim.
  void contactBuyer(OrderModel order) => offerWhatsApp(order);

  /// Tampilkan pesan WhatsApp yang sudah disiapkan sesuai status pesanan.
  /// Penjual boleh mengedit, lalu cukup menekan kirim.
  void offerWhatsApp(OrderModel order) {
    if (!isValidPhoneNumber(order.buyerPhone)) {
      Get.snackbar(
        'Nomor WhatsApp tidak tersedia',
        'Tambahkan nomor WhatsApp yang valid pada pesanan ini.',
      );
      return;
    }
    Get.bottomSheet<void>(
      WhatsAppSheet(
        recipientName: order.buyerName,
        recipientPhone: order.buyerPhone,
        initialMessage: orderWhatsAppMessage(order, stallName: stallName),
        onSend: (message) => sendWhatsApp(order.buyerPhone, message),
      ),
      isScrollControlled: true,
      backgroundColor: Get.theme.colorScheme.surface,
    );
  }

  /// Membuka WhatsApp dengan pesan terisi. Mengembalikan true jika terbuka.
  Future<bool> sendWhatsApp(String phone, String message) async {
    try {
      final opened = await _whatsApp.openChat(phone, message);
      if (!opened) {
        Get.snackbar(
          'WhatsApp tidak dapat dibuka',
          'Periksa nomor dan pastikan WhatsApp terpasang, lalu coba lagi.',
        );
      }
      return opened;
    } catch (_) {
      Get.snackbar(
        'WhatsApp tidak dapat dibuka',
        'Terjadi kendala saat membuka tautan WhatsApp.',
      );
      return false;
    }
  }

  Future<void> _change(OrderModel o, String status) async {
    try {
      await _service.updateStatus(o.id, status);
      unawaited(_notifications.showStatusChanged(_withStatus(o, status)));
      Get.back();
      Get.snackbar('Berhasil', 'Status pesanan diperbarui');
      final updated = _withStatus(o, status);
      if (isValidPhoneNumber(updated.buyerPhone)) offerWhatsApp(updated);
    } catch (_) {
      Get.snackbar('Gagal', 'Status tidak berubah. Periksa koneksi.');
    }
  }

  OrderModel _withStatus(OrderModel order, String status) => OrderModel(
        id: order.id,
        buyerName: order.buyerName,
        buyerPhone: order.buyerPhone,
        items: order.items,
        total: order.total,
        pickupType: order.pickupType,
        pickupTime: order.pickupTime,
        note: order.note,
        source: order.source,
        status: status,
        createdAt: order.createdAt,
      );

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
