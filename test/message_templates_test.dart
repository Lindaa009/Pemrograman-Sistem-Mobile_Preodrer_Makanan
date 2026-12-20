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

  group('orderWhatsAppMessage', () {
    test('formatRupiah memakai pemisah ribuan', () {
      expect(formatRupiah(0), 'Rp0');
      expect(formatRupiah(900), 'Rp900');
      expect(formatRupiah(30000), 'Rp30.000');
      expect(formatRupiah(1250000), 'Rp1.250.000');
    });

    test('konfirmasi pesanan baru memuat item, total, dan jam', () {
      final message = orderWhatsAppMessage(
        orderWithStatus(OrderStatus.menunggu),
        stallName: 'Warung Nusa',
      );
      expect(message, contains('Halo Ayu'));
      expect(message, contains('*Warung Nusa*'));
      expect(message, contains('2x Nasi Box (Rp30.000)'));
      expect(message, contains('*Total: Rp30.000*'));
      expect(message, contains('Jam pengambilan: 10:30'));
    });

    test('isi pesan berbeda untuk setiap status', () {
      final messages = {
        for (final status in OrderStatus.all)
          status: orderWhatsAppMessage(
            orderWithStatus(status),
            stallName: 'Warung Nusa',
          ),
      };
      expect(messages.values.toSet().length, OrderStatus.all.length);
      expect(messages[OrderStatus.diproses], contains('sedang kami siapkan'));
      expect(messages[OrderStatus.siap], contains('siap diambil'));
      expect(messages[OrderStatus.selesai], contains('terima kasih'));
      expect(messages[OrderStatus.ditolak], contains('mohon maaf'));
    });

    test('pesanan antar memakai kata pengantaran', () {
      final order = OrderModel(
        id: 'order-2',
        buyerName: 'Budi',
        items: const [
          {'menuId': 'nasi', 'name': 'Nasi Box', 'qty': 1, 'price': 15000},
        ],
        total: 15000,
        pickupType: 'antar',
        pickupTime: '12:00',
        note: 'Tanpa sambal',
        status: OrderStatus.siap,
        createdAt: DateTime(2026),
      );
      final message = orderWhatsAppMessage(order, stallName: 'Warung Nusa');
      expect(message, contains('Jam pengantaran: 12:00'));
      expect(message, contains('segera kami antar'));
      expect(message, contains('Catatan: Tanpa sambal'));
    });

    test('status selesai dan ditolak tidak mengulang jam dan catatan', () {
      for (final status in [OrderStatus.selesai, OrderStatus.ditolak]) {
        final message = orderWhatsAppMessage(
          orderWithStatus(status),
          stallName: 'Warung Nusa',
        );
        expect(message, isNot(contains('Jam pengambilan')));
      }
    });
  });
}
