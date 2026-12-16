abstract class Validators {
  static String? required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
    return ok ? null : 'Format email tidak valid';
  }

  static String? password(String? v) =>
      (v == null || v.length < 6) ? 'Kata sandi minimal 6 karakter' : null;

  static String? positiveInt(String? v, String label) {
    final n = int.tryParse((v ?? '').trim());
    return (n == null || n < 1) ? '$label minimal 1' : null;
  }
}
