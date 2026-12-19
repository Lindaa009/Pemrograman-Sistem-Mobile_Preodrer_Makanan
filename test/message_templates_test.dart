import 'package:flutter_test/flutter_test.dart';
import 'package:preorder_ma/app/data/models/menu_item.dart';
import 'package:preorder_ma/app/data/models/order_model.dart';
import 'package:preorder_ma/app/utils/message_templates.dart';

void main() {
  const statuses = {
    OrderStatus.menunggu: 'Menunggu',
    OrderStatus.diproses: 'Sedang diproses',
    OrderStatus.siap: 'Siap',
    OrderStatus.selesai: 'Selesai',
    OrderStatus.ditolak: 'Ditolak',
  };

  OrderModel orderWithStatus(String status) => OrderModel(
        id: 'order-1',
        buyerName: 'Ayu',
        items: const [
          {'menuId': 'nasi', 'name': 'Nasi Box', 'qty': 2, 'price': 15000},
        ],
        total: 30000,
        pickupType: 'ambil',
        pickupTime: '10:30',
        note: '',
        status: status,
        createdAt: DateTime(2026),
      );

  test('pesan status memuat nama, item, total, jam, warung, dan status', () {
    for (final entry in statuses.entries) {
      final message = orderStatusMessage(
        orderWithStatus(entry.key),
        stallName: 'Warung Nusa',
      );
      expect(message, contains('Ayu'));
      expect(message, contains(entry.value));
      expect(message, contains('2x Nasi Box'));
      expect(message, contains('Rp30000'));
      expect(message, contains('10:30'));
      expect(message, contains('Warung Nusa'));
    }
  });

  test('pesan menu hari ini hanya memuat menu aktif dengan sisa kuota', () {
    final message = menuTodayMessage(
      stallName: 'Warung Nusa',
      menus: const [
        MenuItem(id: 'nasi', name: 'Nasi Box', price: 15000, quota: 8, sold: 5),
        MenuItem(
          id: 'teh',
          name: 'Teh',
          price: 3000,
          quota: 4,
          sold: 4,
          active: true,
        ),
        MenuItem(
          id: 'nonaktif',
          name: 'Menu nonaktif',
          price: 10000,
          quota: 4,
          active: false,
        ),
      ],
    );

    expect(message, contains('Warung Nusa'));
    expect(message, contains('Nasi Box: Rp15000 (sisa 3)'));
    expect(message, contains('Teh: Rp3000 (sisa 0)'));
    expect(message, isNot(contains('Menu nonaktif')));
  });
}
