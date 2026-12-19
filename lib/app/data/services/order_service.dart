import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/order_model.dart';

class OrderService {
  final _col = FirebaseFirestore.instance.collection('orders');
  CollectionReference<Map<String, dynamic>> _menus(String stallId) =>
      FirebaseFirestore.instance
          .collection('stalls')
          .doc(stallId)
          .collection('menus');

  Stream<List<OrderModel>> watch(String stallId) =>
      _col.where('stallId', isEqualTo: stallId).snapshots().map((s) {
        final list =
            s.docs.map((d) => OrderModel.fromMap(d.id, d.data())).toList();
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return list;
      });

  Future<String> createOrder({
    required String stallId,
    required String buyerName,
    required String buyerPhone,
    required List<Map<String, dynamic>> items,
    required String pickupType,
    required String pickupTime,
    required String note,
    required String source,
  }) async {
    final orderRef = _col.doc();
    final quantities = <String, int>{};
    final menuRefs = <String, DocumentReference<Map<String, dynamic>>>{};
    for (final item in items) {
      final menuId = (item['menuId'] ?? '').toString();
      final qty = (item['qty'] as num?)?.toInt() ?? 0;
      if (menuId.isEmpty || qty < 1) {
        throw StateError('Data menu pesanan tidak valid.');
      }
      menuRefs[menuId] = _menus(stallId).doc(menuId);
      quantities.update(
        menuId,
        (current) => current + qty,
        ifAbsent: () => qty,
      );
    }
    if (menuRefs.isEmpty) throw StateError('Pilih minimal satu menu.');

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final menuSnapshots = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      for (final entry in menuRefs.entries) {
        menuSnapshots[entry.key] = await transaction.get(entry.value);
      }

      final orderItems = <Map<String, dynamic>>[];
      var total = 0;
      for (final entry in quantities.entries) {
        final menuId = entry.key;
        final qty = entry.value;
        final snapshot = menuSnapshots[menuId]!;
        if (!snapshot.exists) {
          throw StateError('Menu tidak ditemukan. Perbarui daftar menu.');
        }
        final menu = snapshot.data()!;
        final name = (menu['name'] ?? 'Menu').toString();
        final quota = (menu['quota'] as num?)?.toInt() ?? 0;
        final sold = (menu['sold'] as num?)?.toInt() ?? 0;
        final remaining = quota - sold;
        if ((menu['active'] ?? true) != true) {
          throw StateError('Menu $name sudah tidak tersedia.');
        }
        if (remaining < qty) {
          throw StateError(
              'Kuota $name tersisa ${remaining < 0 ? 0 : remaining}');
        }
        final price = (menu['price'] as num?)?.toInt() ?? 0;
        orderItems.add({
          'menuId': menuId,
          'name': name,
          'qty': qty,
          'price': price,
        });
        total += price * qty;
      }

      for (final item in orderItems) {
        final menuId = item['menuId'] as String;
        final menuRef = menuRefs[menuId]!;
        final current = menuSnapshots[menuId]!.data()!;
        final sold = (current['sold'] as num?)?.toInt() ?? 0;
        transaction.update(menuRef, {'sold': sold + (item['qty'] as int)});
      }
      transaction.set(orderRef, {
        'stallId': stallId,
        'buyerName': buyerName.trim(),
        'buyerPhone': buyerPhone,
        'items': orderItems,
        'total': total,
        'pickupType': pickupType,
        'pickupTime': pickupTime,
        'note': note.trim(),
        'source': source,
        'status': OrderStatus.menunggu,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
    return orderRef.id;
  }

  Future<void> updateStatus(String id, String status) async {
    final orderRef = _col.doc(id);
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final orderSnapshot = await transaction.get(orderRef);
      if (!orderSnapshot.exists) {
        throw StateError('Pesanan tidak ditemukan.');
      }

      final order = orderSnapshot.data()!;
      final previousStatus =
          (order['status'] ?? OrderStatus.menunggu).toString();
      final menuQuantities = <String, int>{};
      if (status == OrderStatus.ditolak &&
          previousStatus != OrderStatus.ditolak) {
        final items = order['items'] as List<dynamic>? ?? [];
        for (final value in items) {
          final item = Map<String, dynamic>.from(value as Map);
          final menuId = (item['menuId'] ?? '').toString();
          final qty = (item['qty'] as num?)?.toInt() ?? 0;
          if (menuId.isNotEmpty && qty > 0) {
            menuQuantities.update(
              menuId,
              (current) => current + qty,
              ifAbsent: () => qty,
            );
          }
        }
      }

      final stallId = (order['stallId'] ?? '').toString();
      final menuRefs = menuQuantities.map(
        (menuId, _) => MapEntry(menuId, _menus(stallId).doc(menuId)),
      );
      final menuSnapshots = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      for (final entry in menuRefs.entries) {
        menuSnapshots[entry.key] = await transaction.get(entry.value);
      }

      for (final entry in menuQuantities.entries) {
        final snapshot = menuSnapshots[entry.key]!;
        if (!snapshot.exists) {
          throw StateError(
              'Menu ${entry.key} tidak ditemukan; status tidak berubah.');
        }
        final sold = (snapshot.data()!['sold'] as num?)?.toInt() ?? 0;
        transaction.update(menuRefs[entry.key]!, {
          'sold': sold > entry.value ? sold - entry.value : 0,
        });
      }
      transaction.update(orderRef, {
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
