import 'dart:async';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../data/models/menu_item.dart';
import '../data/services/auth_service.dart';
import '../data/services/image_picker_service.dart';
import '../data/services/local_db_service.dart';
import '../data/services/menu_service.dart';
import '../data/services/whatsapp_service.dart';
import '../utils/firebase_error.dart';
import '../utils/message_templates.dart';

class MenuManageController extends GetxController {
  static const _maxPhotoBytes = 300 * 1024;

  final MenuService _service;
  final LocalDbService _local;
  final AuthService _auth;
  final ImagePickerService _imagePicker;
  final WhatsAppService _whatsApp;
  MenuManageController(
    this._service,
    this._local,
    this._auth,
    this._imagePicker,
    this._whatsApp,
  );

  final menus = <MenuItem>[].obs;
  final isLoading = true.obs;
  final errorMessage = RxnString();
  final isSaving = false.obs;
  final isUploadingStallPhoto = false.obs;
  final selectedImage = Rxn<XFile>();
  final selectedImageBytes = Rxn<Uint8List>();
  final poOpen = true.obs;
  final stallPhotoBase64 = RxnString();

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

    // 1) tampilkan data tersimpan di HP dulu (aman kalau SQLite tidak didukung)
    try {
      menus.assignAll(await _local.getMenus());
    } catch (_) {}

    // 2) baca status PO dari Firestore
    try {
      final stall = await _service.getStall(_auth.uid);
      poOpen.value = (stall?['poOpen'] ?? true) as bool;
      stallPhotoBase64.value = stall?['photoBase64'] as String?;
    } catch (e) {
      errorMessage.value = firebaseErrorMessage(e);
    }

    // 3) ikuti data terbaru dari Firestore
    _sub?.cancel();
    _sub = _service.watch(_auth.uid).listen(
      (items) async {
        menus.assignAll(items);
        isLoading.value = false;
        errorMessage.value = null;
        try {
          await _local.replaceMenus(items);
        } catch (_) {}
      },
      onError: (Object error) {
        isLoading.value = false;
        errorMessage.value = isFirebasePermissionDenied(error) || menus.isEmpty
            ? firebaseErrorMessage(error)
            : 'Tidak terhubung: menampilkan data tersimpan';
      },
    );
    Future.delayed(const Duration(seconds: 6), () => isLoading.value = false);
  }

  Future<void> retry() => _load();

  Future<void> shareTodaysMenu() async {
    final displayName = _auth.currentUser?.displayName?.trim();
    final stallName = displayName == null || displayName.isEmpty
        ? 'Dapur Rumahan'
        : displayName;
    final message = menuTodayMessage(stallName: stallName, menus: menus);
    try {
      await _whatsApp.shareText(message);
    } catch (_) {
      Get.snackbar(
        'Gagal membagikan menu',
        'Menu hari ini tidak dapat dibagikan. Coba lagi.',
      );
    }
  }

  Future<bool> pickImage(ImageSource source) async {
    try {
      final image = await _imagePicker.pick(source);
      if (image == null) return false;
      final bytes = await image.readAsBytes();
      if (!_isPhotoSizeAllowed(bytes)) {
        selectedImage.value = null;
        selectedImageBytes.value = null;
        return false;
      }
      selectedImage.value = image;
      selectedImageBytes.value = bytes;
      return true;
    } on PlatformException catch (error) {
      Get.snackbar('Gagal memilih foto', _imagePickerErrorMessage(error));
      return false;
    } catch (_) {
      Get.snackbar(
        'Gagal memilih foto',
        'Foto tidak dapat dipilih. Periksa izin kamera atau galeri.',
      );
      return false;
    }
  }

  Future<void> pickMenuImageFromCamera() async {
    await pickImage(ImageSource.camera);
  }

  Future<void> pickMenuImageFromGallery() async {
    await pickImage(ImageSource.gallery);
  }

  Future<void> pickStorePhotoFromCamera() =>
      _pickStorePhoto(ImageSource.camera);

  Future<void> pickStorePhotoFromGallery() =>
      _pickStorePhoto(ImageSource.gallery);

  Future<void> _pickStorePhoto(ImageSource source) async {
    if (await pickImage(source)) await saveStallPhoto();
  }

  String _imagePickerErrorMessage(PlatformException error) =>
      switch (error.code) {
        'camera_access_denied' =>
          'Izin kamera ditolak. Aktifkan izin kamera di pengaturan aplikasi.',
        'photo_access_denied' ||
        'photo_access_restricted' =>
          'Izin galeri ditolak. Aktifkan izin foto di pengaturan aplikasi.',
        'no_available_camera' ||
        'no_camera_available' =>
          'Kamera tidak tersedia di perangkat ini.',
        _ => 'Foto tidak dapat dipilih. Periksa izin kamera atau galeri.',
      };

  bool _isPhotoSizeAllowed(Uint8List bytes) {
    if (bytes.lengthInBytes <= _maxPhotoBytes) return true;
    Get.snackbar(
      'Foto terlalu besar',
      'Foto terlalu besar, pilih foto lain atau ambil ulang',
    );
    return false;
  }

  Future<bool> save(
    MenuItem item, {
    required bool isNew,
    Uint8List? photoBytes,
  }) async {
    if (photoBytes != null && !_isPhotoSizeAllowed(photoBytes)) return false;
    isSaving.value = true;
    try {
      isNew
          ? await _service.create(_auth.uid, item, photoBytes: photoBytes)
          : await _service.update(_auth.uid, item, photoBytes: photoBytes);
      selectedImage.value = null;
      selectedImageBytes.value = null;
      return true;
    } catch (e) {
      Get.snackbar('Gagal menyimpan menu', firebaseErrorMessage(e));
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> saveStallPhoto() async {
    final photoBytes = selectedImageBytes.value;
    if (photoBytes == null || !_isPhotoSizeAllowed(photoBytes)) return;
    isUploadingStallPhoto.value = true;
    try {
      stallPhotoBase64.value =
          await _service.saveStallPhoto(_auth.uid, photoBytes);
      selectedImage.value = null;
      selectedImageBytes.value = null;
      Get.snackbar('Berhasil', 'Foto profil toko diperbarui.');
    } catch (e) {
      Get.snackbar('Gagal mengunggah foto toko', firebaseErrorMessage(e));
    } finally {
      isUploadingStallPhoto.value = false;
    }
  }

  Future<bool> saveForm({
    MenuItem? editing,
    required String name,
    required String price,
    required String quota,
  }) {
    final item = MenuItem(
      id: editing?.id ?? '',
      name: name.trim(),
      price: int.parse(price.trim()),
      quota: int.parse(quota.trim()),
      sold: editing?.sold ?? 0,
      active: editing?.active ?? true,
      imageUrl: editing?.imageUrl,
      photoBase64: editing?.photoBase64,
    );
    return save(
      item,
      isNew: editing == null,
      photoBytes: selectedImageBytes.value,
    );
  }

  void clearSelectedImage() {
    selectedImage.value = null;
    selectedImageBytes.value = null;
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
