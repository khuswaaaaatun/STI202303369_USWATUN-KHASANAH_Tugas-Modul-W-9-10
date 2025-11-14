// lib/db_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelper {
  static const dbName = 'tasks.db';
  static const dbVersion = 1;
  static const table = 'tasks';

  static Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, dbName);
    return openDatabase(path, version: dbVersion, onCreate: (db, v) async {
      await db.execute('''
          CREATE TABLE $table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT,
            isCompleted INTEGER NOT NULL DEFAULT 0
          );
        ''');
    });
  }

  static Future<int> insert(Map<String, dynamic> task) async {
    final db = await _open();
    return db.insert(table, task);
  }

  // --- PAGING (Ambil 10 data per halaman) ---
  static Future<List<Map<String, dynamic>>> getAll({int limit = 10, int offset = 0}) async {
    final db = await _open();
    return db.query(
      table,
      orderBy: 'id DESC',
      limit: limit,
      offset: offset,
    );
  }
  
  // --- Tugas Lanjutan: SEARCH ---
  static Future<List<Map<String, dynamic>>> searchTasks(String query) async {
    final db = await _open();
    final String searchPattern = '%$query%';
    return db.query(
      table,
      where: 'title LIKE ? OR description LIKE ?',
      whereArgs: [searchPattern, searchPattern],
      orderBy: 'id DESC',
    );
  }

  static Future<int> update(int id, Map<String, dynamic> data) async {
    final db = await _open();
    return db.update(table, data, where: 'id=?', whereArgs: [id]);
  }

  static Future<int> delete(int id) async {
    final db = await _open();
    return db.delete(table, where: 'id=?', whereArgs: [id]);
  }
}