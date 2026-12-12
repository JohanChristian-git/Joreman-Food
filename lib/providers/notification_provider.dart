import 'package:flutter/foundation.dart';
import '../data/database/db_helper.dart';
import '../data/models/notification_item.dart';

class NotificationProvider extends ChangeNotifier {
  final _dbHelper = DBHelper.instance;
  List<NotificationItem> _notifications = [];

  List<NotificationItem> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> load() async {
    final db = await _dbHelper.database;
    final rows = await db.query('notifications', orderBy: 'id DESC');
    _notifications = rows.map((e) => NotificationItem.fromMap(e)).toList();
    notifyListeners();
  }

  Future<void> add(String title, String message,
      {String type = 'general'}) async {
    final db = await _dbHelper.database;
    await db.insert('notifications', {
      'title': title,
      'message': message,
      'type': type,
      'createdAt': DateTime.now().toIso8601String(),
      'isRead': 0,
    });
    await load();
  }

  Future<void> markAllRead() async {
    final db = await _dbHelper.database;
    await db.update('notifications', {'isRead': 1});
    await load();
  }

  Future<void> deleteById(int id) async {
    final db = await _dbHelper.database;
    await db.delete('notifications', where: 'id = ?', whereArgs: [id]);
    await load();
  }

  Future<void> deleteSelected(List<int> ids) async {
    if (ids.isEmpty) return;

    final db = await _dbHelper.database;
    final placeholders = List.filled(ids.length, '?').join(', ');
    await db.delete(
      'notifications',
      where: 'id IN ($placeholders)',
      whereArgs: ids,
    );
    await load();
  }

  Future<void> deleteAll() async {
    final db = await _dbHelper.database;
    await db.delete('notifications');
    await load();
  }
}
