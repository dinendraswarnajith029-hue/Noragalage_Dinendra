import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../models/health_record.dart';

class DBHelper {
  static const _dbName = 'healthmate.db';
  static const _dbVersion = 1;
  static const table = 'health_records';
  static Database? _db;
  static Future<Database> get database async {
    if (_db != null) return _db!;
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, _dbName);
    _db = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
    return _db!;
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        steps INTEGER NOT NULL,
        calories INTEGER NOT NULL,
        water INTEGER NOT NULL
      )
    ''');

    final now = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final yesterday = DateFormat('yyyy-MM-dd')
        .format(DateTime.now().subtract(const Duration(days: 1)));

    await db.insert(table, {
      'date': now,
      'steps': 5000,
      'calories': 300,
      'water': 2000,
    });

    await db.insert(table, {
      'date': yesterday,
      'steps': 8000,
      'calories': 500,
      'water': 1500,
    });
  }

  static Future<int> insert(HealthRecord record) async {
    final db = await database;
    return db.insert(table, record.toMap());
  }

  static Future<List<HealthRecord>> queryAll() async {
    final db = await database;
    final maps = await db.query(
      table,
      orderBy: 'date DESC, id DESC',
    );

    return maps.map(HealthRecord.fromMap).toList();
  }

  static Future<int> update(HealthRecord record) async {
    final db = await database;

    return db.update(
      table,
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  static Future<int> delete(int id) async {
    final db = await database;

    return db.delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<List<HealthRecord>> queryByDate(String date) async {
    final db = await database;

    final maps = await db.query(
      table,
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'id DESC',
    );

    return maps.map(HealthRecord.fromMap).toList();
  }

  static Future<int> totalWaterForDate(String date) async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT SUM(water) AS total FROM $table WHERE date = ?',
      [date],
    );

    final total = result.first['total'];
    if (total == null) return 0;

    return int.tryParse(total.toString()) ?? 0;
  }
}
