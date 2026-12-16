import 'dart:async';

import 'package:get/get.dart';

import '../data/models/order_model.dart';
import '../data/services/auth_service.dart';
import '../data/services/order_service.dart';

class OrderController extends GetxController {
  final OrderService _service;
  final AuthService _auth;
  OrderController(this._service, this._auth);

  final orders = <OrderModel>[].obs;
  final isLoading = true.obs;
  final errorMessage = RxnString();
  final filter = OrderStatus.menunggu.obs;

  StreamSubscription<List<OrderModel>>? _sub;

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

  Future<void> _change(OrderModel o, String status) async {
    try {
      await _service.updateStatus(o.id, status);
      Get.back();
      Get.snackbar('Berhasil', 'Status pesanan diperbarui');
    } catch (_) {
      Get.snackbar('Gagal', 'Status tidak berubah. Periksa koneksi.');
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
