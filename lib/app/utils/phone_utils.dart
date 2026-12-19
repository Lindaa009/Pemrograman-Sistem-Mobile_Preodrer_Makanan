String cleanPhoneNumber(String phone) => phone.replaceAll(RegExp(r'\D'), '');

String normalizePhoneNumber(String phone) {
  final digits = cleanPhoneNumber(phone);
  if (digits.isEmpty || digits.startsWith('62')) return digits;
  if (digits.startsWith('0')) return '62${digits.substring(1)}';
  if (digits.startsWith('8')) return '62$digits';
  return digits;
}

bool isValidPhoneNumber(String phone) {
  final value = phone.trim();
  if (value.isEmpty || !RegExp(r'^\+?[0-9\s().-]+$').hasMatch(value)) {
    return false;
  }
  final length = cleanPhoneNumber(value).length;
  return length >= 9 && length <= 15;
}

String? validateBuyerPhone(String phone) {
  if (phone.trim().isEmpty || isValidPhoneNumber(phone)) return null;
  return 'Nomor WhatsApp harus 9-15 digit angka.';
}
