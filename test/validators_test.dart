import 'package:flutter_test/flutter_test.dart';
import 'package:preorder_ma/app/utils/validators.dart';

void main() {
  group('Validators.required', () {
    test('menolak nilai kosong', () {
      expect(Validators.required(null, 'Nama'), 'Nama wajib diisi');
      expect(Validators.required('  ', 'Nama'), 'Nama wajib diisi');
    });
  });

  group('Validators.positiveInt', () {
    test('menolak nol, angka negatif, dan teks bukan angka', () {
      expect(Validators.positiveInt('0', 'Harga'), 'Harga minimal 1');
      expect(Validators.positiveInt('-2', 'Harga'), 'Harga minimal 1');
      expect(Validators.positiveInt('abc', 'Harga'), 'Harga minimal 1');
    });

    test('menerima angka positif', () {
      expect(Validators.positiveInt(' 12 ', 'Harga'), isNull);
    });
  });
}
