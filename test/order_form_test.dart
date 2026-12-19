import 'package:flutter_test/flutter_test.dart';
import 'package:preorder_ma/app/controllers/order_form_controller.dart';
import 'package:preorder_ma/app/data/models/menu_item.dart';

void main() {
  const menu = MenuItem(
    id: 'nasi',
    name: 'Nasi Box',
    price: 15000,
    quota: 4,
    sold: 1,
  );

  group('OrderFormRules.calculateTotal', () {
    test('menghitung total dari harga dan jumlah setiap menu', () {
      expect(
        OrderFormRules.calculateTotal(
          [menu, const MenuItem(id: 'teh', name: 'Teh', price: 3000, quota: 5)],
          {'nasi': 2, 'teh': 1},
        ),
        33000,
      );
    });
  });

  group('OrderFormRules.validate', () {
    String? validate({
      String name = 'Pelanggan',
      Map<String, int> quantities = const {'nasi': 1},
      List<MenuItem> menus = const [menu],
      String time = '10:30',
    }) =>
        OrderFormRules.validate(
          buyerName: name,
          quantities: quantities,
          menus: menus,
          pickupTime: time,
        );

    test('memeriksa nama, minimal satu menu, dan jam wajib', () {
      expect(validate(name: ''), 'Nama pelanggan wajib diisi');
      expect(validate(quantities: {}), 'Pilih minimal satu menu');
      expect(validate(time: ''), 'Jam wajib diisi');
    });

    test('menolak jumlah melebihi sisa kuota dan menerima batas yang pas', () {
      expect(
        validate(quantities: const {'nasi': 4}),
        'Kuota Nasi Box tersisa 3',
      );
      expect(validate(quantities: const {'nasi': 3}), isNull);
    });
  });
}
