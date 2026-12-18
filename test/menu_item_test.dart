import 'package:flutter_test/flutter_test.dart';
import 'package:preorder_ma/app/data/models/menu_item.dart';

void main() {
  test('menu photo is optional and survives Firestore map conversion', () {
    const item = MenuItem(
      id: 'menu-1',
      name: 'Nasi goreng',
      price: 15000,
      quota: 10,
      imageUrl: 'https://example.com/menu.jpg',
      photoBase64: 'aGVsbG8=',
    );

    final restored = MenuItem.fromMap(item.id, item.toMap());
    expect(restored.imageUrl, item.imageUrl);
    expect(restored.photoBase64, item.photoBase64);

    final withoutPhoto = MenuItem.fromMap(
      'menu-2',
      const MenuItem(
        id: 'menu-2',
        name: 'Teh',
        price: 5000,
        quota: 5,
      ).toMap(),
    );
    expect(withoutPhoto.imageUrl, isNull);
    expect(withoutPhoto.photoBase64, isNull);
  });
}
