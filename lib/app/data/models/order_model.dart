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

  static String nextLabel(String s) =>
      const {
        menunggu: 'Terima pesanan',
        diproses: 'Tandai siap',
        siap: 'Tandai selesai',
      }[s] ??
      '';
}

class OrderModel {
  final String id;
  final String buyerName;
  final String buyerPhone;
  final List<Map<String, dynamic>> items; // {menuId, name, qty, price}
  final int total;
  final String pickupType; // ambil | antar
  final String pickupTime;
  final String note;
  final String source;
  final String status;
  final DateTime createdAt;

  /// Waktu status terakhir berubah. Untuk pesanan selesai = waktu selesai.
  final DateTime? updatedAt;

  const OrderModel({
    required this.id,
    required this.buyerName,
    this.buyerPhone = '',
    required this.items,
    required this.total,
    required this.pickupType,
    required this.pickupTime,
    required this.note,
    this.source = '',
    required this.status,
    required this.createdAt,
    this.updatedAt,
  });

  String get summary =>
      items.map((i) => '${i['qty']}x ${i['name']}').join(', ');

  Map<String, dynamic> toMap() => {
        'buyerName': buyerName,
        'buyerPhone': buyerPhone,
        'items': items,
        'total': total,
        'pickupType': pickupType,
        'pickupTime': pickupTime,
        'note': note,
        'source': source,
        'status': status,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory OrderModel.fromMap(String id, Map<String, dynamic> m) => OrderModel(
        id: id,
        buyerName: (m['buyerName'] ?? '-') as String,
        buyerPhone: (m['buyerPhone'] ?? '') as String,
        items: (m['items'] as List<dynamic>? ?? []).map((value) {
          final item = Map<String, dynamic>.from(value as Map);
          return {
            ...item,
            'menuId': (item['menuId'] ?? '').toString(),
            'name': (item['name'] ?? '').toString(),
            'qty': (item['qty'] as num?)?.toInt() ?? 0,
            'price': (item['price'] as num?)?.toInt() ?? 0,
          };
        }).toList(),
        total: (m['total'] as num?)?.toInt() ?? 0,
        pickupType: (m['pickupType'] ?? 'ambil') as String,
        pickupTime: (m['pickupTime'] ?? '') as String,
        note: (m['note'] ?? '') as String,
        source: (m['source'] ?? '') as String,
        status: (m['status'] ?? OrderStatus.menunggu) as String,
        createdAt: (m['createdAt'] is Timestamp)
            ? (m['createdAt'] as Timestamp).toDate()
            : (m['createdAt'] is DateTime)
                ? m['createdAt'] as DateTime
                : DateTime.now(),
        updatedAt: m['updatedAt'] is Timestamp
            ? (m['updatedAt'] as Timestamp).toDate()
            : null,
      );
}
