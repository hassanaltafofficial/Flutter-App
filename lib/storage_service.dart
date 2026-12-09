import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class StoredTask {
  const StoredTask({required this.id, required this.title});

  final int id;
  final String title;

  factory StoredTask.fromRow(Map<String, Object?> row) {
    return StoredTask(id: row['id'] as int, title: row['title'] as String);
  }
}

class TaskDatabase {
  TaskDatabase._();

  static final TaskDatabase instance = TaskDatabase._();

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;

    final databasePath = path.join(await getDatabasesPath(), 'storage_lab.db');
    final opened = await openDatabase(
      databasePath,
      version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL
          )
        ''');
      },
    );
    _database = opened;
    return opened;
  }

  Future<List<StoredTask>> fetchTasks() async {
    final rows = await (await database).query('tasks', orderBy: 'id DESC');
    return rows.map(StoredTask.fromRow).toList(growable: false);
  }

  Future<void> addTask(String title) async {
    await (await database).insert('tasks', {'title': title});
  }

  Future<void> deleteTask(int id) async {
    await (await database).delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
}

class HiveNoteStore {
  static const boxName = 'storage_lab_notes';

  static Future<Box<dynamic>> openBox() async {
    if (Hive.isBoxOpen(boxName)) return Hive.box<dynamic>(boxName);

    await Hive.initFlutter();
    if (Hive.isBoxOpen(boxName)) return Hive.box<dynamic>(boxName);
    return Hive.openBox<dynamic>(boxName);
  }
}
