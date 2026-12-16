import 'dart:async';

import 'package:get/get.dart';

import '../data/models/menu_item.dart';
import '../data/services/auth_service.dart';
import '../data/services/local_db_service.dart';
import '../data/services/menu_service.dart';

class MenuManageController extends GetxController {
  final MenuService _service;
  final LocalDbService _local;
  final AuthService _auth;
  MenuManageController(this._service, this._local, this._auth);

  final menus = <MenuItem>[].obs;
  final isLoading = true.obs;
  final errorMessage = RxnString();
  final isSaving = false.obs;
  final poOpen = true.obs;

  StreamSubscription<List<MenuItem>>? _sub;

  int get totalRemaining => menus.fold(0, (s, m) => s + m.remaining);

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    isLoading.value = true;
    errorMessage.value = null;
    // 1) tampilkan data tersimpan di HP dulu (jalan tanpa internet)
    menus.assignAll(await _local.getMenus());
    // 2) lalu ikuti data terbaru dari Firestore
    _sub?.cancel();
    _sub = _service.watch(_auth.uid).listen((items) async {
      menus.assignAll(items);
      isLoading.value = false;
      await _local.replaceMenus(items);
    }, onError: (_) {
      isLoading.value = false;
      errorMessage.value =
          menus.isEmpty ? 'Gagal memuat menu' : 'Offline: menampilkan data tersimpan';
    });
    Future.delayed(const Duration(seconds: 6), () => isLoading.value = false);
  }

  Future<void> retry() => _load();

  Future<bool> save(MenuItem item, {required bool isNew}) async {
    isSaving.value = true;
    try {
      isNew ? await _service.create(_auth.uid, item) : await _service.update(_auth.uid, item);
      return true;
    } catch (_) {
      Get.snackbar('Gagal', 'Menu tidak tersimpan. Coba lagi.');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> remove(MenuItem item) async {
    try {
      await _service.delete(_auth.uid, item.id);
    } catch (_) {
      Get.snackbar('Gagal', 'Menu tidak terhapus.');
    }
  }

  Future<void> togglePo(bool open) async {
    poOpen.value = open;
    try {
      await _service.setStallOpen(_auth.uid, open);
    } catch (_) {
      poOpen.value = !open;
      Get.snackbar('Gagal', 'Status PO tidak berubah.');
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
