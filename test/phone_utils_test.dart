import 'package:flutter_test/flutter_test.dart';
import 'package:preorder_ma/app/utils/phone_utils.dart';

void main() {
  group('normalizePhoneNumber', () {
    test('mengubah nomor lokal Indonesia ke kode negara 62', () {
      expect(normalizePhoneNumber('08123456789'), '628123456789');
      expect(normalizePhoneNumber('8123456789'), '628123456789');
    });

    test('mempertahankan format internasional tanpa tanda plus', () {
      expect(normalizePhoneNumber('628123456789'), '628123456789');
      expect(normalizePhoneNumber('+62 812-3456-789'), '628123456789');
    });
  });

  group('isValidPhoneNumber', () {
    test('menerima kosong untuk nomor opsional dan format 9-15 digit', () {
      expect(validateBuyerPhone(''), isNull);
      expect(isValidPhoneNumber('+62 812-3456-789'), isTrue);
    });

    test('menolak karakter non-nomor dan panjang di luar batas', () {
      expect(validateBuyerPhone('08123abc'), isNotNull);
      expect(validateBuyerPhone('12345678'), isNotNull);
      expect(validateBuyerPhone('1234567890123456'), isNotNull);
    });
  });
}
