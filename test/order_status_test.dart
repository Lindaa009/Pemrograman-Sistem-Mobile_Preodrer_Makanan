import 'package:flutter_test/flutter_test.dart';
import 'package:preorder_ma/app/data/models/order_model.dart';

void main() {
  group('OrderStatus.next', () {
    test('memajukan status yang masih berjalan', () {
      expect(OrderStatus.next(OrderStatus.menunggu), OrderStatus.diproses);
      expect(OrderStatus.next(OrderStatus.diproses), OrderStatus.siap);
      expect(OrderStatus.next(OrderStatus.siap), OrderStatus.selesai);
    });

    test('tidak memajukan status akhir', () {
      expect(OrderStatus.next(OrderStatus.selesai), isNull);
      expect(OrderStatus.next(OrderStatus.ditolak), isNull);
    });
  });

  group('OrderStatus.nextLabel', () {
    test('menampilkan label tindakan sesuai status', () {
      expect(OrderStatus.nextLabel(OrderStatus.menunggu), 'Terima pesanan');
      expect(OrderStatus.nextLabel(OrderStatus.diproses), 'Tandai siap');
      expect(OrderStatus.nextLabel(OrderStatus.siap), 'Tandai selesai');
    });

    test('tidak menampilkan tindakan untuk status akhir', () {
      expect(OrderStatus.nextLabel(OrderStatus.selesai), '');
      expect(OrderStatus.nextLabel(OrderStatus.ditolak), '');
    });
  });
}
