import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../data/services/auth_service.dart';
import 'menu_manage_controller.dart';
import 'order_controller.dart';
import '../routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthService _auth;
  AuthController(this._auth);

  final isLoading = false.obs;
  final errorMessage = RxnString();

  String get stallName => _auth.currentUser?.displayName ?? 'Dapur Rumahan';
  String get email => _auth.currentUser?.email ?? '';

  Future<void> login(String email, String password) => _run(() async {
        await _auth.login(email, password);
      });

  Future<void> register(String email, String password, String stall) =>
      _run(() => _auth.register(email, password, stall));

  Future<void> logout() async {
    await _auth.logout();
    // buang data penjual sebelumnya agar tidak tercampur akun lain
    Get.delete<MenuManageController>(force: true);
    Get.delete<OrderController>(force: true);
    Get.offAllNamed(Routes.login);
  }

  Future<void> _run(Future<void> Function() action) async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      await action();
      Get.offAllNamed(Routes.home);
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _message(e.code);
    } catch (_) {
      errorMessage.value = 'Terjadi kesalahan. Periksa koneksi internet.';
    } finally {
      isLoading.value = false;
    }
  }

  String _message(String code) => switch (code) {
        'invalid-credential' || 'wrong-password' || 'user-not-found' =>
          'Email atau kata sandi salah',
        'email-already-in-use' => 'Email sudah terdaftar',
        'network-request-failed' => 'Tidak ada koneksi internet',
        _ => 'Gagal masuk ($code)',
      };
}
