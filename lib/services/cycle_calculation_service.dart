import 'package:mad/models/index.dart';

/// Service class for cycle-related calculations
/// Implements the standard fertility calculation algorithms
class CycleCalculationService {
  /// Calculates average cycle length from past cycles
  /// Returns the average or default cycle length
  static int calculateAverageCycleLength(
    List<CycleEntry> entries, {
    int defaultLength = 28,
  }) {
    if (entries.isEmpty) return defaultLength;

    final periodStarts = _periodBlockStarts(entries);

    if (periodStarts.length < 2) return defaultLength;

    // Calculate differences between cycle starts
    int totalDays = 0;
    for (int i = 1; i < periodStarts.length; i++) {
      totalDays +=
          periodStarts[i].difference(periodStarts[i - 1]).inDays;
    }

    return (totalDays / (periodStarts.length - 1)).round();
  }

  /// Calculates average period duration from past cycles
  static int calculateAveragePeriodDuration(
    List<CycleEntry> entries, {
    int defaultDuration = 5,
  }) {
    if (entries.isEmpty) return defaultDuration;

    // Group period entries by cycle
    final cycles = <List<CycleEntry>>[];
    List<CycleEntry> currentCycle = [];

    for (final entry in entries) {
      if (entry.isPeriodDay) {
        if (currentCycle.isNotEmpty &&
            entry.date.difference(currentCycle.last.date).inDays > 1) {
          cycles.add(currentCycle);
          currentCycle = [];
        }
        currentCycle.add(entry);
      }
    }
    if (currentCycle.isNotEmpty) {
      cycles.add(currentCycle);
    }

    if (cycles.isEmpty) return defaultDuration;

    // Average duration
    int totalDuration = 0;
    for (final cycle in cycles) {
      totalDuration += cycle.length;
    }

    return (totalDuration / cycles.length).round();
  }

  /// Calculates the current cycle day based on last period start
  static int getCurrentCycleDay(
    List<CycleEntry> entries, {
    required int cycleLength,
  }) {
    if (entries.isEmpty) return 1;

    final lastPeriodStart = _lastPeriodStart(entries);

    if (lastPeriodStart == null) return 1;

    final today = DateTime.now();
    final dayDifference = today.difference(lastPeriodStart).inDays;

    // If more than a cycle has passed, assume we're on day 1
    if (dayDifference >= cycleLength) {
      return (dayDifference % cycleLength) + 1;
    }

    return dayDifference + 1;
  }

  /// Predicts next period start date
  static DateTime predictNextPeriod(
    List<CycleEntry> entries, {
    required int cycleLength,
  }) {
    if (entries.isEmpty) {
      return DateTime.now().add(Duration(days: cycleLength));
    }

    final lastPeriodStart = _lastPeriodStart(entries);

    if (lastPeriodStart == null) {
      return DateTime.now().add(Duration(days: cycleLength));
    }

    return lastPeriodStart.add(Duration(days: cycleLength));
  }

  /// Calculates ovulation date (typically 14 days before next period)
  static DateTime calculateOvulationDate(
    DateTime nextPeriod, {
    int daysBeforePeriod = 14,
  }) {
    return nextPeriod.subtract(Duration(days: daysBeforePeriod));
  }

  /// Calculates fertile window (5 days before ovulation + ovulation day)
  static ({DateTime startDate, DateTime endDate}) calculateFertileWindow(
    DateTime ovulationDate, {
    int daysBeforeOvulation = 5,
  }) {
    final startDate =
        ovulationDate.subtract(Duration(days: daysBeforeOvulation));
    return (startDate: startDate, endDate: ovulationDate.add(const Duration(days: 1)));
  }

  /// Determines the cycle phase for a given date
  static CyclePhaseType determineCyclePhase(
    DateTime date, {
    required DateTime currentPeriodStart,
    required int cycleLength,
    required int periodDuration,
    required int ovulationDay,
  }) {
    // Calculate days into current cycle
    final dayInCycle =
        date.difference(currentPeriodStart).inDays + 1;

    // Period phase (first N days)
    if (dayInCycle <= periodDuration) {
      return CyclePhaseType.period;
    }

    // Ovulation phase (day before to day after ovulation)
    if (dayInCycle >= (ovulationDay - 1) &&
        dayInCycle <= (ovulationDay + 1)) {
      return CyclePhaseType.ovulation;
    }

    // Follicular phase (before ovulation, after period)
    if (dayInCycle < ovulationDay) {
      return CyclePhaseType.follicular;
    }

    // Luteal phase (after ovulation)
    return CyclePhaseType.luteal;
  }

  /// Checks if a date is in the fertile window
  static bool isInFertileWindow(
    DateTime date, {
    required DateTime ovulationDate,
    int daysBeforeOvulation = 5,
  }) {
    final windowStart =
        ovulationDate.subtract(Duration(days: daysBeforeOvulation));
    final windowEnd = ovulationDate.add(const Duration(days: 1));

    return date.isAfter(windowStart) && date.isBefore(windowEnd) ||
        _isSameDay(date, windowStart) ||
        _isSameDay(date, windowEnd);
  }

  /// Checks if a date is the ovulation day
  static bool isOvulationDay(DateTime date, DateTime ovulationDate) {
    return _isSameDay(date, ovulationDate);
  }

  static List<DateTime> _periodBlockStarts(List<CycleEntry> entries) {
    final days = entries
        .where((e) => e.isPeriodDay)
        .map((e) => DateTime(e.date.year, e.date.month, e.date.day))
        .toSet()
        .toList()
      ..sort();

    if (days.isEmpty) return [];

    final starts = <DateTime>[days.first];
    for (var i = 1; i < days.length; i++) {
      if (days[i].difference(days[i - 1]).inDays > 1) {
        starts.add(days[i]);
      }
    }
    return starts;
  }

  static DateTime? lastPeriodStart(List<CycleEntry> entries) =>
      _lastPeriodStart(entries);

  static DateTime? _lastPeriodStart(List<CycleEntry> entries) {
    final starts = _periodBlockStarts(entries);
    if (starts.isEmpty) return null;
    return starts.last;
  }

  /// Helper to check if two dates are the same day
  static bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  /// Gets the most common symptoms from logs
  static Map<SymptomType, int> getSymptomFrequency(
    List<SymptomLog> logs,
  ) {
    final frequency = <SymptomType, int>{};

    for (final log in logs) {
      for (final symptom in log.symptoms) {
        frequency[symptom] = (frequency[symptom] ?? 0) + 1;
      }
    }

    return frequency;
  }

  /// Calculates average mood for a date range
  static double getAverageMood(
    List<SymptomLog> logs,
    DateTime startDate,
    DateTime endDate,
  ) {
    final relevantLogs = logs
        .where((log) =>
            !log.date.isBefore(startDate) && !log.date.isAfter(endDate))
        .toList();

    if (relevantLogs.isEmpty) return 0;

    final totalMood =
        relevantLogs.fold<int>(0, (sum, log) => sum + (log.moodIntensity ?? 0));

    return totalMood / relevantLogs.length;
  }
}
