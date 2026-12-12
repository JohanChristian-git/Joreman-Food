import '../database/db_helper.dart';
import '../models/product.dart';

class ProductRepository {
  final _dbHelper = DBHelper.instance;

  Future<List<Product>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query('products', orderBy: 'id DESC');
    return rows.map((e) => Product.fromMap(e)).toList();
  }

  Future<List<Product>> getByCategory(String category) async {
    final db = await _dbHelper.database;
    if (category == ProductCategory.allProducts) {
      final rows = await db.query('products', orderBy: 'id DESC');
      return rows.map((e) => Product.fromMap(e)).toList();
    }
    if (category == ProductCategory.offers) {
      // Ambil hanya produk dengan diskon yang aktual (tidak kosong)
      final rows = await db.query(
        'products',
        where: 'discount IS NOT NULL AND discount > 0',
      );
      return rows.map((e) => Product.fromMap(e)).toList();
    }
    final rows = await db.query(
      'products',
      where: 'category = ?',
      whereArgs: [category],
    );
    return rows.map((e) => Product.fromMap(e)).toList();
  }

  /// Get products that have a discount (for promo section)
  Future<List<Product>> getPromoProducts() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'products',
      where: 'discount IS NOT NULL AND discount > 0',
      orderBy: 'id DESC',
    );
    return rows.map((e) => Product.fromMap(e)).toList();
  }

  Future<List<Product>> search(String query) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'products',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
    );
    return rows.map((e) => Product.fromMap(e)).toList();
  }

  Future<Product?> getById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query('products', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Product.fromMap(rows.first);
  }

  Future<int> insert(Product product) async {
    final db = await _dbHelper.database;
    return db.insert('products', product.toMap()..remove('id'));
  }

  Future<int> update(Product product) async {
    final db = await _dbHelper.database;
    return db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete('products', where: 'id = ?', whereArgs: [id]);
  }
}
