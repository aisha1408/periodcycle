import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:mad/models/index.dart';

/// Local persistence for cycle entries, symptom logs, and settings.
class StorageService {
  static final StorageService _instance = StorageService._internal();

  factory StorageService() => _instance;

  StorageService._internal();

  static const String _boxName = 'luna_cycle_box';
  static const String _cycleEntriesKey = 'cycle_entries';
  static const String _symptomLogsKey = 'symptom_logs';
  static const String _settingsKey = 'settings';

  Box<String>? _box;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      await Hive.initFlutter();
    } catch (_) {
      // Fallback for unit/widget tests without platform channels.
      if (!Hive.isBoxOpen(_boxName)) {
        Hive.init('hive_data');
      }
    }
    _box = await Hive.openBox<String>(_boxName);
    _initialized = true;
  }

  Future<void> _ensureReady() async {
    if (!_initialized) {
      await initialize();
    }
  }

  // === Cycle Entry Operations ===

  Future<void> saveCycleEntry(CycleEntry entry) async {
    await _ensureReady();
    final entries = await getCycleEntries();
    final normalizedDate = _dateOnly(entry.date);
    entries.removeWhere(
      (e) =>
          _dateOnly(e.date) == normalizedDate ||
          e.id == entry.id,
    );
    entries.add(
      entry.copyWith(
        date: normalizedDate,
        updatedAt: DateTime.now(),
      ),
    );
    await _persistCycleEntries(entries);
  }

  Future<List<CycleEntry>> getCycleEntries() async {
    await _ensureReady();
    final raw = _box!.get(_cycleEntriesKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => CycleEntry.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<CycleEntry?> getCycleEntry(String id) async {
    final entries = await getCycleEntries();
    try {
      return entries.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<CycleEntry?> getCycleEntryForDate(DateTime date) async {
    final entries = await getCycleEntries();
    final target = _dateOnly(date);
    try {
      return entries.firstWhere((e) => _dateOnly(e.date) == target);
    } catch (_) {
      return null;
    }
  }

  Future<List<CycleEntry>> getCycleEntriesForDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final entries = await getCycleEntries();
    return entries
        .where(
          (e) =>
              !e.date.isBefore(_dateOnly(startDate)) &&
              !e.date.isAfter(_dateOnly(endDate)),
        )
        .toList();
  }

  Future<void> deleteCycleEntry(String id) async {
    await _ensureReady();
    final entries = await getCycleEntries();
    entries.removeWhere((e) => e.id == id);
    await _persistCycleEntries(entries);
  }

  // === Symptom Log Operations ===

  Future<void> saveSymptomLog(SymptomLog log) async {
    await _ensureReady();
    final logs = await getSymptomLogs();
    final normalizedDate = _dateOnly(log.date);
    logs.removeWhere(
      (l) =>
          _dateOnly(l.date) == normalizedDate ||
          l.id == log.id,
    );
    logs.add(
      log.copyWith(
        date: normalizedDate,
        updatedAt: DateTime.now(),
      ),
    );
    await _persistSymptomLogs(logs);
  }

  Future<List<SymptomLog>> getSymptomLogs() async {
    await _ensureReady();
    final raw = _box!.get(_symptomLogsKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => SymptomLog.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<SymptomLog?> getSymptomLog(String id) async {
    final logs = await getSymptomLogs();
    try {
      return logs.firstWhere((l) => l.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<SymptomLog?> getSymptomLogForDate(DateTime date) async {
    final logs = await getSymptomLogs();
    final target = _dateOnly(date);
    try {
      return logs.firstWhere((l) => _dateOnly(l.date) == target);
    } catch (_) {
      return null;
    }
  }

  Future<List<SymptomLog>> getSymptomLogsForDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final logs = await getSymptomLogs();
    return logs
        .where(
          (l) =>
              !l.date.isBefore(_dateOnly(startDate)) &&
              !l.date.isAfter(_dateOnly(endDate)),
        )
        .toList();
  }

  Future<void> deleteSymptomLog(String id) async {
    await _ensureReady();
    final logs = await getSymptomLogs();
    logs.removeWhere((l) => l.id == id);
    await _persistSymptomLogs(logs);
  }

  // === User Settings Operations ===

  Future<void> saveSettings(UserSettings settings) async {
    await _ensureReady();
    await _box!.put(
      _settingsKey,
      jsonEncode(settings.copyWith(lastUpdated: DateTime.now()).toJson()),
    );
  }

  Future<UserSettings> getSettings() async {
    await _ensureReady();
    final raw = _box!.get(_settingsKey);
    if (raw == null || raw.isEmpty) {
      return UserSettings();
    }
    return UserSettings.fromJson(
      Map<String, dynamic>.from(jsonDecode(raw) as Map),
    );
  }

  // === Utility Methods ===

  Future<String> exportAllData() async {
    final data = {
      'cycleEntries': (await getCycleEntries()).map((e) => e.toJson()).toList(),
      'symptomLogs': (await getSymptomLogs()).map((l) => l.toJson()).toList(),
      'settings': (await getSettings()).toJson(),
      'exportDate': DateTime.now().toIso8601String(),
    };
    return jsonEncode(data);
  }

  Future<void> clearAllData() async {
    await _ensureReady();
    await _box!.delete(_cycleEntriesKey);
    await _box!.delete(_symptomLogsKey);
    await _box!.delete(_settingsKey);
  }

  Future<Map<String, dynamic>> getStatistics() async {
    final entries = await getCycleEntries();
    final logs = await getSymptomLogs();

    return {
      'totalCycleEntries': entries.length,
      'totalSymptomLogs': logs.length,
      'lastPeriodEntry': entries
          .where((e) => e.isPeriodDay)
          .fold<DateTime?>(
            null,
            (prev, curr) =>
                prev == null || curr.date.isAfter(prev) ? curr.date : prev,
          ),
    };
  }

  Future<void> _persistCycleEntries(List<CycleEntry> entries) async {
    await _box!.put(
      _cycleEntriesKey,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _persistSymptomLogs(List<SymptomLog> logs) async {
    await _box!.put(
      _symptomLogsKey,
      jsonEncode(logs.map((l) => l.toJson()).toList()),
    );
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
