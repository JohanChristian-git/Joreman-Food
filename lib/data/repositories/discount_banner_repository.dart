import '../database/db_helper.dart';
import '../models/discount_banner.dart';

class DiscountBannerRepository {
  final _dbHelper = DBHelper.instance;

  Future<List<DiscountBanner>> getAll({bool activeOnly = false}) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'discount_banners',
      where: activeOnly ? 'isActive = 1' : null,
      orderBy: 'id DESC',
    );
    return rows.map(DiscountBanner.fromMap).toList();
  }

  Future<int> insert(DiscountBanner banner) async {
    final db = await _dbHelper.database;
    return db.insert('discount_banners', banner.toMap()..remove('id'));
  }

  Future<int> update(DiscountBanner banner) async {
    final db = await _dbHelper.database;
    return db.update('discount_banners', banner.toMap(),
        where: 'id = ?', whereArgs: [banner.id]);
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete('discount_banners', where: 'id = ?', whereArgs: [id]);
  }
}
