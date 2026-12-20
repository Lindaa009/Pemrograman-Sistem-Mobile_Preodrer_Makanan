import 'package:get/get.dart';

import '../data/models/menu_item.dart';
import '../data/models/order_model.dart';
import '../data/services/auth_service.dart';
import '../data/services/order_service.dart';
import '../utils/firebase_error.dart';
import '../utils/phone_utils.dart';
import 'menu_manage_controller.dart';
import 'order_controller.dart';

class OrderFormRules {
  static int calculateTotal(
    Iterable<MenuItem> menus,
    Map<String, int> quantities,
  ) {
    final menusById = {for (final menu in menus) menu.id: menu};
    return quantities.entries.fold(0, (total, entry) {
      final menu = menusById[entry.key];
      return total + (menu?.price ?? 0) * entry.value;
    });
  }

  static String? validate({
    required String buyerName,
    String buyerPhone = '',
    required Map<String, int> quantities,
    required Iterable<MenuItem> menus,
    required String pickupTime,
  }) {
    if (buyerName.trim().isEmpty) return 'Nama pelanggan wajib diisi';
    final phoneError = validateBuyerPhone(buyerPhone);
    if (phoneError != null) return phoneError;
    if (!quantities.values.any((qty) => qty > 0)) {
      return 'Pilih minimal satu menu';
    }
    if (pickupTime.trim().isEmpty) return 'Jam wajib diisi';

    final menusById = {for (final menu in menus) menu.id: menu};
    for (final entry in quantities.entries) {
      if (entry.value <= 0) continue;
      final menu = menusById[entry.key];
      if (menu == null || !menu.active) {
        return 'Menu tidak tersedia. Perbarui daftar menu.';
      }
      if (menu.remaining < entry.value) {
        final remaining = menu.remaining < 0 ? 0 : menu.remaining;
        return 'Kuota ${menu.name} tersisa $remaining';
      }
    }
    return null;
  }
}

class OrderFormController extends GetxController {
  final OrderService _service;
  final AuthService _auth;
  final MenuManageController _menuController;

  OrderFormController(this._service, this._auth, this._menuController);

  static const sources = ['WhatsApp', 'Telepon', 'Langsung'];

  final buyerName = ''.obs;
  final buyerPhone = ''.obs;
  final cart = <String, int>{}.obs;
  final pickupType = 'ambil'.obs;
  final pickupTime = ''.obs;
  final note = ''.obs;
  final source = sources.first.obs;
  final isSubmitting = false.obs;

  List<MenuItem> get menus => _menuController.menus;
  List<MenuItem> get availableMenus =>
      menus.where((menu) => menu.active && menu.remaining > 0).toList();
  bool get isLoadingMenus => _menuController.isLoading.value;
  String? get menuError => _menuController.errorMessage.value;
  int get total => OrderFormRules.calculateTotal(menus, cart);

  void retryMenus() => _menuController.retry();

  void setBuyerName(String value) => buyerName.value = value;
  void setBuyerPhone(String value) => buyerPhone.value = value;
  void setPickupTime(String value) => pickupTime.value = value;
  void setNote(String value) => note.value = value;
  void setPickupType(String value) => pickupType.value = value;
  void setSource(String value) => source.value = value;

  void changeQuantity(MenuItem menu, int change) {
    final current = cart[menu.id] ?? 0;
    final updated = current + change;
    if (updated <= 0) {
      cart.remove(menu.id);
      return;
    }
    if (updated > menu.remaining || !menu.active) return;
    cart[menu.id] = updated;
  }

  Future<void> submit() async {
    if (isSubmitting.value) return;
    final validationError = OrderFormRules.validate(
      buyerName: buyerName.value,
      buyerPhone: buyerPhone.value,
      quantities: cart,
      menus: menus,
      pickupTime: pickupTime.value,
    );
    if (validationError != null) {
      Get.snackbar('Periksa pesanan', validationError);
      return;
    }

    isSubmitting.value = true;
    try {
      final menusById = {for (final menu in menus) menu.id: menu};
      final items = cart.entries.where((entry) => entry.value > 0).map((entry) {
        final menu = menusById[entry.key]!;
        return {
          'menuId': menu.id,
          'name': menu.name,
          'qty': entry.value,
          'price': menu.price,
        };
      }).toList();
      final phone = normalizePhoneNumber(buyerPhone.value);
      final orderId = await _service.createOrder(
        stallId: _auth.uid,
        buyerName: buyerName.value,
        buyerPhone: phone,
        items: items,
        pickupType: pickupType.value,
        pickupTime: pickupTime.value.trim(),
        note: note.value,
        source: source.value,
      );
      final created = OrderModel(
        id: orderId,
        buyerName: buyerName.value.trim(),
        buyerPhone: phone,
        items: items,
        total: total,
        pickupType: pickupType.value,
        pickupTime: pickupTime.value.trim(),
        note: note.value.trim(),
        source: source.value,
        status: OrderStatus.menunggu,
        createdAt: DateTime.now(),
      );
      Get.back<void>();
      Get.snackbar('Berhasil', 'Pesanan berhasil dicatat');
      // Tawarkan konfirmasi WhatsApp siap kirim bila nomor pembeli diisi.
      if (isValidPhoneNumber(phone) && Get.isRegistered<OrderController>()) {
        Get.find<OrderController>().offerWhatsApp(created);
      }
    } catch (error) {
      final message = error is StateError
          ? error.message.toString()
          : firebaseErrorMessage(error);
      Get.snackbar('Gagal mencatat pesanan', message);
    } finally {
      isSubmitting.value = false;
    }
  }
}
