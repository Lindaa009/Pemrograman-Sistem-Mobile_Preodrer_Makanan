import 'package:cloud_firestore/cloud_firestore.dart';

class OrderStatus {
  static const menunggu = 'menunggu';
  static const diproses = 'diproses';
  static const siap = 'siap';
  static const selesai = 'selesai';
  static const ditolak = 'ditolak';

  static const all = [menunggu, diproses, siap, selesai, ditolak];

  /// Status berikutnya dan label tombolnya (null = sudah akhir).
  static String? next(String s) => const {
        menunggu: diproses,
        diproses: siap,
        siap: selesai,
      }[s];

  static String nextLabel(String s) => const {
        menunggu: 'Terima pesanan',
        diproses: 'Tandai siap',
        siap: 'Tandai selesai',
      }[s] ?? '';
}

class OrderModel {
  final String id;
  final String buyerName;
  final List<Map<String, dynamic>> items; // {name, qty, price}
  final int total;
  final String pickupType; // ambil | antar
  final String pickupTime;
  final String note;
  final String status;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.buyerName,
    required this.items,
    required this.total,
    required this.pickupType,
    required this.pickupTime,
    required this.note,
    required this.status,
    required this.createdAt,
  });

  String get summary => items.map((i) => '${i['qty']}x ${i['name']}').join(', ');

  factory OrderModel.fromMap(String id, Map<String, dynamic> m) => OrderModel(
        id: id,
        buyerName: (m['buyerName'] ?? '-') as String,
        items: List<Map<String, dynamic>>.from(
            (m['items'] ?? []).map((e) => Map<String, dynamic>.from(e))),
        total: (m['total'] as num?)?.toInt() ?? 0,
        pickupType: (m['pickupType'] ?? 'ambil') as String,
        pickupTime: (m['pickupTime'] ?? '') as String,
        note: (m['note'] ?? '') as String,
        status: (m['status'] ?? OrderStatus.menunggu) as String,
        createdAt: (m['createdAt'] is Timestamp)
            ? (m['createdAt'] as Timestamp).toDate()
            : DateTime.now(),
      );
}
