import '../database/db_helper.dart';
import '../models/order.dart';

class OrderRepository {
  final _dbHelper = DBHelper.instance;

  Future<int> insert(FoodOrder order) async {
    final db = await _dbHelper.database;
    return db.transaction((txn) async {
      for (final item in order.items) {
        final productId = (item['productId'] as num?)?.toInt();
        final quantity = (item['quantity'] as num?)?.toInt() ?? 0;
        if (productId == null || quantity <= 0) {
          throw StateError('Data item pesanan tidak valid.');
        }

        final updatedRows = await txn.rawUpdate(
          'UPDATE products '
          'SET stock = stock - ? '
          'WHERE id = ? AND stock >= ?',
          [quantity, productId, quantity],
        );
        if (updatedRows == 0) {
          throw StateError('Stok makanan tidak mencukupi.');
        }
      }

      return txn.insert('orders', order.toMap()..remove('id'));
    });
  }

  Future<List<FoodOrder>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query('orders', orderBy: 'id DESC');
    return rows.map((e) => FoodOrder.fromMap(e)).toList();
  }

  Future<FoodOrder?> getById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query('orders', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return FoodOrder.fromMap(rows.first);
  }

  Future<int> updateStatus(int id, String status) async {
    final db = await _dbHelper.database;
    return db.update(
      'orders',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> rateOrder(int id, int rating) async {
    final db = await _dbHelper.database;
    return db.update(
      'orders',
      {'rating': rating},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteById(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      'orders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> getNewOrderCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM orders WHERE isSeen = 0',
    );
    return (result.first['count'] as int?) ?? 0;
  }

  Future<void> markOrdersSeen() async {
    final db = await _dbHelper.database;
    await db.update('orders', {'isSeen': 1}, where: 'isSeen = 0');
  }
}
