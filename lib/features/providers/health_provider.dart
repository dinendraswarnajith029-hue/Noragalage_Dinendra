import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/health_record.dart';
import '../db/db_helper.dart';

class HealthProvider extends ChangeNotifier {
  List<HealthRecord> _records = [];
  List<HealthRecord> get records => _records;

  /// Load all records from the database.
  Future<void> loadAll() async {
    _records = await DBHelper.queryAll();
    notifyListeners();
  }

  /// Add a new health record.
  Future<void> addRecord(HealthRecord record) async {
    await DBHelper.insert(record);
    await loadAll();
  }

  /// Update an existing record.
  Future<void> updateRecord(HealthRecord record) async {
    if (record.id == null) return;

    await DBHelper.update(record);
    await loadAll();
  }

  /// Delete a record by ID.
  Future<void> deleteRecord(int id) async {
    await DBHelper.delete(id);
    await loadAll();
  }

  /// Search records by date (format: yyyy-MM-dd).
  Future<void> searchByDate(String date) async {
    final text = date.trim();

    if (text.isEmpty) {
      await loadAll();
      return;
    }

    _records = await DBHelper.queryByDate(text);
    notifyListeners();
  }

  /// Get today's total water intake.
  Future<int> todayWaterTotal() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return DBHelper.totalWaterForDate(today);
  }
}
