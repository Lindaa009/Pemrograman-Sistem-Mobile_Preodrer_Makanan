import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/menu_item.dart';

/// CRUD menu di Firestore: stalls/{uid}/menus/{id}
class MenuService {
  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      FirebaseFirestore.instance.collection('stalls').doc(uid).collection('menus');

  Stream<List<MenuItem>> watch(String uid) => _col(uid).snapshots().map(
      (s) => s.docs.map((d) => MenuItem.fromMap(d.id, d.data())).toList());

  Future<void> create(String uid, MenuItem item) => _col(uid).add(item.toMap());

  Future<void> update(String uid, MenuItem item) =>
      _col(uid).doc(item.id).update(item.toMap());

  Future<void> delete(String uid, String id) => _col(uid).doc(id).delete();

  Future<void> setStallOpen(String uid, bool open) => FirebaseFirestore.instance
      .collection('stalls')
      .doc(uid)
      .set({'poOpen': open}, SetOptions(merge: true));
}
