import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/health_record_db.dart';
import '../data/health_record_model.dart';

/// Central state manager for all health records in the app.
///
/// Handles:
///  - Loading records from the local database
///  - Adding, updating, deleting records
///  - Filtering by date
///  - Calculating daily summary (steps / calories / water)
class HealthRecordProvider extends ChangeNotifier {
  final HealthRecordDb _db = HealthRecordDb.instance;

  /// Internal list of records (kept private for safety).
  final List<HealthRecord> _records = [];

  /// Exposed immutable view, so UI cannot accidentally modify the list.
  List<HealthRecord> get records => List.unmodifiable(_records);

  /// Simple loading flag – can be used to show a progress indicator in UI later.
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Stores last error message, if any DB operation fails.
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Convenience getter: today's date in yyyy-MM-dd format.
  String get _todayString => DateFormat('yyyy-MM-dd').format(DateTime.now());

  /// Public helper – could be used anywhere to know "today" as a String.
  String get todayDate => _todayString;

  // ---------------------------------------------------------------------------
  // Core CRUD operations
  // ---------------------------------------------------------------------------

  /// Loads all records from the database.
  Future<void> loadRecords() async {
    await _runSafely(() async {
      final loaded = await _db.getAllRecords();
      _records
        ..clear()
        ..addAll(loaded);
    });
  }

  /// Inserts a new record and refreshes the list.
  Future<void> addRecord(HealthRecord record) async {
    await _runSafely(() async {
      await _db.insertRecord(record);
      final loaded = await _db.getAllRecords();
      _records
        ..clear()
        ..addAll(loaded);
    });
  }

  /// Updates an existing record and refreshes the list.
  Future<void> updateRecord(HealthRecord record) async {
    await _runSafely(() async {
      await _db.updateRecord(record);
      final loaded = await _db.getAllRecords();
      _records
        ..clear()
        ..addAll(loaded);
    });
  }

  /// Deletes a record by ID and refreshes the list.
  Future<void> deleteRecord(int id) async {
    await _runSafely(() async {
      await _db.deleteRecord(id);
      final loaded = await _db.getAllRecords();
      _records
        ..clear()
        ..addAll(loaded);
    });
  }

  /// Filters records by a specific date (yyyy-MM-dd).
  ///
  /// If [date] is empty, all records are loaded again.
  Future<void> filterByDate(String date) async {
    if (date.isEmpty) {
      await loadRecords();
      return;
    }

    await _runSafely(() async {
      final filtered = await _db.getRecordsByDate(date);
      _records
        ..clear()
        ..addAll(filtered);
    });
  }

  // ---------------------------------------------------------------------------
  // Calculations / Summary
  // ---------------------------------------------------------------------------

  /// Calculates a summary ONLY for today's records.
  HealthRecordSummary todaySummary() {
    final todayRecords = _records.where((r) => r.date == _todayString).toList();

    int totalSteps = 0;
    int totalCalories = 0;
    int totalWater = 0;

    for (final r in todayRecords) {
      totalSteps += r.steps;
      totalCalories += r.calories;
      totalWater += r.water;
    }

    return HealthRecordSummary(
      steps: totalSteps,
      calories: totalCalories,
      water: totalWater,
    );
  }

  /// Optional: overall totals across ALL records (could be used in future).
  HealthRecordSummary overallSummary() {
    int totalSteps = 0;
    int totalCalories = 0;
    int totalWater = 0;

    for (final r in _records) {
      totalSteps += r.steps;
      totalCalories += r.calories;
      totalWater += r.water;
    }

    return HealthRecordSummary(
      steps: totalSteps,
      calories: totalCalories,
      water: totalWater,
    );
  }

  // ---------------------------------------------------------------------------
  // Internal helper to handle loading + error state
  // ---------------------------------------------------------------------------

  Future<void> _runSafely(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
    } catch (e) {
      // In a real project you might log [e] somewhere.
      _errorMessage = 'Something went wrong while updating records.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

/// Simple data holder used by Dashboard & other UI parts
/// so they don’t need to know *how* values were calculated.
class HealthRecordSummary {
  final int steps;
  final int calories;
  final int water;

  const HealthRecordSummary({
    required this.steps,
    required this.calories,
    required this.water,
  });
}
