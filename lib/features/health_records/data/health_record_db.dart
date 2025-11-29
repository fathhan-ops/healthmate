import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'health_record_model.dart';

class HealthRecordDb {
  // Singleton pattern (one DB instance)
  static final HealthRecordDb instance = HealthRecordDb._init();
  static Database? _database;

  HealthRecordDb._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('health_records.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE health_records(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT,
        steps INTEGER,
        calories INTEGER,
        water INTEGER
      )
    ''');
  }

  Future<int> insertRecord(HealthRecord record) async {
    final db = await database;
    return await db.insert('health_records', record.toMap());
  }

  Future<List<HealthRecord>> getAllRecords() async {
    final db = await database;
    final result = await db.query('health_records', orderBy: 'date DESC');
    return result.map((e) => HealthRecord.fromMap(e)).toList();
  }

  Future<int> updateRecord(HealthRecord record) async {
    final db = await database;
    return await db.update(
      'health_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<int> deleteRecord(int id) async {
    final db = await database;
    return await db.delete('health_records', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<HealthRecord>> getRecordsByDate(String date) async {
    final db = await database;
    final result = await db.query(
      'health_records',
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'date DESC',
    );
    return result.map((e) => HealthRecord.fromMap(e)).toList();
  }
}
