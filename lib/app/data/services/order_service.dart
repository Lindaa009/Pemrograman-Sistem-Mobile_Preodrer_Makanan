import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/order_model.dart';

/// Pesanan disimpan di koleksi 'orders' (dibuat oleh aplikasi pembeli),
/// dengan field stallId = uid penjual.
class OrderService {
  final _col = FirebaseFirestore.instance.collection('orders');

  Stream<List<OrderModel>> watch(String stallId) => _col
      .where('stallId', isEqualTo: stallId)
      .snapshots()
      .map((s) {
        final list = s.docs.map((d) => OrderModel.fromMap(d.id, d.data())).toList();
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return list;
      });

  /// Mengubah status. Notifikasi push ke pembeli dikirim oleh Cloud Function
  /// yang memantau perubahan field 'status' (lihat README).
  Future<void> updateStatus(String id, String status) => _col.doc(id).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
}
