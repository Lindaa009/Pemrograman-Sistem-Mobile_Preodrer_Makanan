import 'package:firebase_core/firebase_core.dart';

bool isFirebasePermissionDenied(Object error) =>
    error is FirebaseException && error.code == 'permission-denied';

String firebaseErrorMessage(Object error) {
  if (error is FirebaseException) {
    if (error.plugin == 'cloud_firestore' &&
        error.code == 'permission-denied') {
      return 'Firestore menolak penyimpanan data. Periksa Firestore Rules untuk UID akun ini.';
    }
    if (error.code == 'unauthenticated') {
      return 'Sesi login berakhir. Masuk kembali lalu coba lagi.';
    }
    return 'Terjadi kendala saat mengakses Firebase. Periksa koneksi lalu coba lagi.';
  }
  return 'Terjadi kesalahan. Silakan coba lagi.';
}
