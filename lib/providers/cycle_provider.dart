import 'package:flutter/foundation.dart';
import 'package:mad/models/index.dart';
import 'package:mad/providers/settings_provider.dart';
import 'package:mad/services/index.dart';
import 'package:mad/utils/app_constants.dart';

/// Provider for managing cycle-related data and calculations
/// Note: Settings are read from SettingsProvider, not stored here
class CycleProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();
  late SettingsProvider _settingsProvider;

  // Data
  List<CycleEntry> _entries = [];
  List<SymptomLog> _symptomLogs = [];

  // Calculated values
  late int _currentCycleDay;
  late DateTime _nextPeriodPrediction;
  late DateTime _ovulationDate;
  late ({DateTime startDate, DateTime endDate}) _fertileWindow;
  late CyclePhase _currentPhase;

  // Getters
  List<CycleEntry> get entries => _entries;
  List<SymptomLog> get symptomLogs => _symptomLogs;
  int get currentCycleDay => _currentCycleDay;
  DateTime get nextPeriodPrediction => _nextPeriodPrediction;
  DateTime get ovulationDate => _ovulationDate;
  ({DateTime startDate, DateTime endDate}) get fertileWindow => _fertileWindow;
  CyclePhase get currentPhase => _currentPhase;

  // Calculated properties
  int get averageCycleLength =>
      _settingsProvider.settings.averageCycleLength ??
      CycleCalculationService.calculateAverageCycleLength(
        _entries,
        defaultLength: AppConstants.defaultCycleLength,
      );

  int get averagePeriodDuration =>
      _settingsProvider.settings.averagePeriodDuration ??
      CycleCalculationService.calculateAveragePeriodDuration(
        _entries,
        defaultDuration: AppConstants.defaultPeriodDuration,
      );

  bool get isInFertileWindow =>
      CycleCalculationService.isInFertileWindow(
        DateTime.now(),
        ovulationDate: _ovulationDate,
      );

  bool get isOvulationDay =>
      CycleCalculationService.isOvulationDay(DateTime.now(), _ovulationDate);

  /// Links this provider with SettingsProvider and initializes data
  /// This should be called once during app initialization
  Future<void> initialize(SettingsProvider settingsProvider) async {
    _settingsProvider = settingsProvider;
    // Listen to settings changes
    _settingsProvider.addListener(_onSettingsChanged);
    // Load cycle data
    _entries = await _storage.getCycleEntries();
    _symptomLogs = await _storage.getSymptomLogs();
    _updateCalculations();
    notifyListeners();
  }

  /// Called when settings change in SettingsProvider
  void _onSettingsChanged() {
    _updateCalculations();
    notifyListeners();
  }

  @override
  void dispose() {
    // Clean up listener when provider is disposed
    _settingsProvider.removeListener(_onSettingsChanged);
    super.dispose();
  }

  /// Updates all calculated values
  void _updateCalculations() {
    final cycleLength = averageCycleLength;
    _currentCycleDay = CycleCalculationService.getCurrentCycleDay(
      _entries,
      cycleLength: cycleLength,
    );

    _nextPeriodPrediction = CycleCalculationService.predictNextPeriod(
      _entries,
      cycleLength: cycleLength,
    );

    _ovulationDate = CycleCalculationService.calculateOvulationDate(
      _nextPeriodPrediction,
      daysBeforePeriod: _settingsProvider.settings.ovulationDay,
    );

    _fertileWindow = CycleCalculationService.calculateFertileWindow(
      _ovulationDate,
      daysBeforeOvulation: AppConstants.fertileWindowDays,
    );

    // Calculate current phase
    final periodDuration = averagePeriodDuration;
    final lastPeriod = CycleCalculationService.lastPeriodStart(_entries);

    if (lastPeriod != null) {
      final phase = CycleCalculationService.determineCyclePhase(
        DateTime.now(),
        currentPeriodStart: lastPeriod,
        cycleLength: cycleLength,
        periodDuration: periodDuration,
        ovulationDay: _settingsProvider.settings.ovulationDay,
      );

      _currentPhase = CyclePhase(
        type: phase,
        startDate: lastPeriod,
        endDate: lastPeriod.add(Duration(days: cycleLength)),
        cycleDay: _currentCycleDay,
        isFertileWindow: isInFertileWindow,
        isOvulationDay: isOvulationDay,
      );
    } else {
      // Default phase if no period recorded
      _currentPhase = CyclePhase(
        type: CyclePhaseType.follicular,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(Duration(days: cycleLength)),
        cycleDay: 1,
        isFertileWindow: false,
        isOvulationDay: false,
      );
    }
  }

  // === Cycle Entry Operations ===

  /// Saves or updates a cycle entry
  Future<void> saveCycleEntry(CycleEntry entry) async {
    await _storage.saveCycleEntry(entry);
    _entries = await _storage.getCycleEntries();
    _updateCalculations();
    notifyListeners();
  }

  /// Deletes a cycle entry
  Future<void> deleteCycleEntry(String id) async {
    await _storage.deleteCycleEntry(id);
    _entries = await _storage.getCycleEntries();
    _updateCalculations();
    notifyListeners();
  }

  /// Marks a calendar day as a period day (optionally with flow).
  Future<void> markPeriodDay(
    DateTime date, {
    FlowIntensity? flowIntensity,
    String? notes,
  }) async {
    final normalized = DateTime(date.year, date.month, date.day);
    final existing = getCycleEntryForDate(normalized);
    final entry = (existing ?? CycleEntry(date: normalized, isPeriodDay: true))
        .copyWith(
      isPeriodDay: true,
      flowIntensity: flowIntensity ?? existing?.flowIntensity,
      notes: notes ?? existing?.notes,
      updatedAt: DateTime.now(),
    );
    await saveCycleEntry(entry);
  }

  /// Removes period marking for a date.
  Future<void> clearPeriodDay(DateTime date) async {
    final existing = getCycleEntryForDate(date);
    if (existing != null) {
      await deleteCycleEntry(existing.id);
    }
  }

  /// Whether a date is marked as a period day.
  bool isPeriodDay(DateTime date) {
    return getCycleEntryForDate(date)?.isPeriodDay ?? false;
  }

  /// Count of distinct period cycles recorded.
  int get recordedCycleCount {
    if (_entries.isEmpty) return 0;
    final periodDays = _entries.where((e) => e.isPeriodDay).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (periodDays.isEmpty) return 0;

    var cycles = 1;
    for (var i = 1; i < periodDays.length; i++) {
      if (periodDays[i].date.difference(periodDays[i - 1].date).inDays > 1) {
        cycles++;
      }
    }
    return cycles;
  }

  /// Gets a cycle entry by date
  CycleEntry? getCycleEntryForDate(DateTime date) {
    try {
      return _entries.firstWhere(
        (e) =>
            e.date.year == date.year &&
            e.date.month == date.month &&
            e.date.day == date.day,
      );
    } catch (e) {
      return null;
    }
  }

  // === Symptom Log Operations ===

  /// Saves or updates a symptom log
  Future<void> saveSymptomLog(SymptomLog log) async {
    await _storage.saveSymptomLog(log);
    _symptomLogs = await _storage.getSymptomLogs();
    notifyListeners();
  }

  /// Deletes a symptom log
  Future<void> deleteSymptomLog(String id) async {
    await _storage.deleteSymptomLog(id);
    _symptomLogs = await _storage.getSymptomLogs();
    notifyListeners();
  }

  /// Gets a symptom log by date
  SymptomLog? getSymptomLogForDate(DateTime date) {
    try {
      return _symptomLogs.firstWhere(
        (l) =>
            l.date.year == date.year &&
            l.date.month == date.month &&
            l.date.day == date.day,
      );
    } catch (e) {
      return null;
    }
  }

  // === Statistics ===

  /// Gets the most common symptoms for current cycle
  Map<SymptomType, int> getCommonSymptoms() {
    return CycleCalculationService.getSymptomFrequency(_symptomLogs);
  }

  /// Gets average mood for a date range
  double getAverageMood(DateTime startDate, DateTime endDate) {
    return CycleCalculationService.getAverageMood(_symptomLogs, startDate, endDate);
  }
}
