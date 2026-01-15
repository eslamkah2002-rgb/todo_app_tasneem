import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class SQLHelper {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'tasks.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE tasks (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT,
          description TEXT,
          isComplete INTEGER
        )
        ''');
      },
    );
  }

  static Future<int> insertTask(String title, String desc) async {
    final db = await database;
    return await db.insert('tasks', {
      'title': title,
      'description': desc,
      'isComplete': 0,
    });
  }

  static Future<List<Map<String, dynamic>>> getTasks() async {
    final db = await database;
    return await db.query('tasks', orderBy: 'id DESC');
  }

  static Future<int> updateTask(
      int id, String title, String desc, int isComplete) async {
    final db = await database;
    return await db.update(
      'tasks',
      {
        'title': title,
        'description': desc,
        'isComplete': isComplete,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> updateStatus(int id, int isComplete) async {
    final db = await database;
    return await db.update(
      'tasks',
      {'isComplete': isComplete},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> deleteTask(int id) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  // Bonus
  static Future<void> clearCompleted() async {
    final db = await database;
    await db.delete('tasks', where: 'isComplete = 1');
  }
}
