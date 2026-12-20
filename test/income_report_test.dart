import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:preorder_ma/app/data/models/order_model.dart';
import 'package:preorder_ma/app/utils/income_report.dart';

void main() {
  OrderModel order(
    String id,
    String status,
    int total, {
    DateTime? done,
    List<Map<String, dynamic>>? items,
  }) =>
      OrderModel(
        id: id,
        buyerName: 'Pembeli $id',
        items: items ??
            [
              {'menuId': 'nasi', 'name': 'Nasi Box', 'qty': 1, 'price': total},
            ],
        total: total,
        pickupType: 'ambil',
        pickupTime: '10:00',
        note: '',
        status: status,
        createdAt: DateTime(2026, 12, 1),
        updatedAt: done,
      );

  final now = DateTime(2026, 12, 20, 15);
  final orders = [
    order('a', OrderStatus.selesai, 30000, done: DateTime(2026, 12, 20, 9)),
    order('b', OrderStatus.selesai, 15000, done: DateTime(2026, 12, 20, 11)),
    order('c', OrderStatus.selesai, 45000, done: DateTime(2026, 12, 5)),
    order('d', OrderStatus.selesai, 20000, done: DateTime(2026, 11, 28)),
    order('e', OrderStatus.menunggu, 99000),
    order('f', OrderStatus.diproses, 99000),
    order('g', OrderStatus.siap, 99000),
    order('h', OrderStatus.ditolak, 99000),
  ];

  group('IncomeReport', () {
    test('hanya pesanan selesai yang dihitung', () {
      expect(IncomeReport.total(orders), 110000);
      expect(IncomeReport.completed(orders).length, 4);
    });

    test('penghasilan hari ini dan bulan ini', () {
      expect(IncomeReport.today(orders, now), 45000);
      expect(IncomeReport.thisMonth(orders, now), 90000);
    });

    test('tanpa updatedAt memakai tanggal pesanan dibuat', () {
      final legacy = order('x', OrderStatus.selesai, 10000);
      expect(IncomeReport.incomeDate(legacy), DateTime(2026, 12, 1));
    });

    test('kelompok per hari terurut dari yang terbaru', () {
      final days = IncomeReport.group(orders, monthly: false);
      expect(days.map((g) => g.period), [
        DateTime(2026, 12, 20),
        DateTime(2026, 12, 5),
        DateTime(2026, 11, 28),
      ]);
      expect(days.first.total, 45000);
      expect(days.first.orderCount, 2);
    });

    test('kelompok per bulan menjumlahkan semua hari di bulan itu', () {
      final months = IncomeReport.group(orders, monthly: true);
      expect(months.length, 2);
      expect(months.first.period, DateTime(2026, 12));
      expect(months.first.total, 90000);
      expect(months.last.total, 20000);
    });

    test('rincian per menu menjumlahkan porsi dan pendapatan', () {
      final data = [
        order('1', OrderStatus.selesai, 45000, done: DateTime(2026, 12, 20),
            items: [
              {'menuId': 'n', 'name': 'Nasi Bakar', 'qty': 2, 'price': 15000},
              {'menuId': 'r', 'name': 'Risol', 'qty': 3, 'price': 5000},
            ]),
        order('2', OrderStatus.selesai, 15000, done: DateTime(2026, 12, 20),
            items: [
              {'menuId': 'n', 'name': 'Nasi Bakar', 'qty': 1, 'price': 15000},
            ]),
      ];
      final group = IncomeReport.group(data, monthly: false).single;
      expect(group.itemQty['Nasi Bakar'], 3);
      expect(group.itemRevenue['Nasi Bakar'], 45000);
      expect(group.itemQty['Risol'], 3);
      expect(group.itemRevenue['Risol'], 15000);
    });

    test('tanpa pesanan selesai hasilnya kosong dan nol', () {
      final none = [order('e', OrderStatus.menunggu, 10000)];
      expect(IncomeReport.total(none), 0);
      expect(IncomeReport.group(none, monthly: false), isEmpty);
    });

    test('label tanggal berbahasa Indonesia', () {
      expect(IncomeReport.monthLabel(DateTime(2026, 12)), 'Desember 2026');
      expect(IncomeReport.dayLabel(DateTime(2026, 8, 17)), '17 Agu 2026');
    });
  });

  group('OrderModel.updatedAt', () {
    test('dibaca dari Firestore bila ada, null bila tidak ada', () {
      final base = {
        'buyerName': 'Ayu',
        'items': <Map<String, dynamic>>[],
        'total': 1000,
        'status': OrderStatus.selesai,
      };
      final withTime = OrderModel.fromMap('1', {
        ...base,
        'updatedAt': Timestamp.fromDate(DateTime(2026, 12, 20, 9)),
      });
      expect(withTime.updatedAt, DateTime(2026, 12, 20, 9));
      expect(OrderModel.fromMap('2', base).updatedAt, isNull);
    });
  });
}
