import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/menu_item.dart';

/// CRUD menu di Firestore: stalls/{uid}/menus/{id}
class MenuService {
  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      FirebaseFirestore.instance
          .collection('stalls')
          .doc(uid)
          .collection('menus');

  Stream<List<MenuItem>> watch(String uid) => _col(uid)
      .snapshots()
      .map((s) => s.docs.map((d) => MenuItem.fromMap(d.id, d.data())).toList());

  Future<void> create(
    String uid,
    MenuItem item, {
    Uint8List? photoBytes,
  }) async {
    final doc = _col(uid).doc();
    final data = item.toMap();
    if (photoBytes != null) {
      data['photoBase64'] = base64Encode(photoBytes);
    }
    await doc.set(data);
  }

  Future<void> update(
    String uid,
    MenuItem item, {
    Uint8List? photoBytes,
  }) async {
    final data = item.toMap();
    if (photoBytes != null) {
      data['photoBase64'] = base64Encode(photoBytes);
    }
    await _col(uid).doc(item.id).update(data);
  }

  Future<void> delete(String uid, String id) => _col(uid).doc(id).delete();

  Future<void> setStallOpen(String uid, bool open) => FirebaseFirestore.instance
      .collection('stalls')
      .doc(uid)
      .set({'poOpen': open}, SetOptions(merge: true));

  Future<Map<String, dynamic>?> getStall(String uid) async {
    final doc =
        await FirebaseFirestore.instance.collection('stalls').doc(uid).get();
    return doc.data();
  }

  Future<String> saveStallPhoto(String uid, Uint8List photoBytes) async {
    final photoBase64 = base64Encode(photoBytes);
    await FirebaseFirestore.instance
        .collection('stalls')
        .doc(uid)
        .set({'photoBase64': photoBase64}, SetOptions(merge: true));
    return photoBase64;
  }
}
