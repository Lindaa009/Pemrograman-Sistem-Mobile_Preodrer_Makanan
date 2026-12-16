import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/menu_item.dart';

/// Cache menu di SQLite supaya menu tetap bisa dibuka tanpa koneksi.
class LocalDbService {
  Database? _db;

  Future<Database> get _database async => _db ??= await openDatabase(
        join(await getDatabasesPath(), 'preorder.db'),
        version: 1,
        onCreate: (db, v) => db.execute('''
          CREATE TABLE menus(
            id TEXT PRIMARY KEY, name TEXT, price INTEGER,
            quota INTEGER, sold INTEGER, active INTEGER)'''),
      );

  Future<void> replaceMenus(List<MenuItem> items) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete('menus');
      for (final i in items) {
        await txn.insert('menus', {
          'id': i.id,
          'name': i.name,
          'price': i.price,
          'quota': i.quota,
          'sold': i.sold,
          'active': i.active ? 1 : 0,
        });
      }
    });
  }

  Future<List<MenuItem>> getMenus() async {
    final rows = await (await _database).query('menus', orderBy: 'name');
    return rows
        .map((r) => MenuItem(
              id: r['id'] as String,
              name: r['name'] as String,
              price: r['price'] as int,
              quota: r['quota'] as int,
              sold: r['sold'] as int,
              active: (r['active'] as int) == 1,
            ))
        .toList();
  }
}
