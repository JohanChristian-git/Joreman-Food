import '../database/db_helper.dart';

class AuthRepository {
  final _dbHelper = DBHelper.instance;

  /// Returns the admin's display name on success, or null if the
  /// email/password combination does not match any seeded admin account.
  Future<String?> loginAdmin(String email, String password) async {
    final db = await _dbHelper.database;
    final hash = _dbHelper.hashPassword(password);
    final rows = await db.query(
      'admins',
      where: 'email = ? AND passwordHash = ?',
      whereArgs: [email.trim().toLowerCase(), hash],
    );
    if (rows.isEmpty) return null;
    return rows.first['name'] as String;
  }
}
