/// Enum for different phases of the menstrual cycle
enum CyclePhaseType {
  period,
  follicular,
  ovulation,
  luteal,
}

/// Extension to get readable phase names and colors
extension CyclePhaseTypeExtension on CyclePhaseType {
  String get displayName {
    const displayNames = {
      CyclePhaseType.period: 'Period',
      CyclePhaseType.follicular: 'Follicular',
      CyclePhaseType.ovulation: 'Ovulation',
      CyclePhaseType.luteal: 'Luteal',
    };
    return displayNames[this] ?? 'Unknown';
  }

  String get description {
    const descriptions = {
      CyclePhaseType.period:
          'Menstruation phase - shedding of uterine lining',
      CyclePhaseType.follicular: 'Follicular phase - hormone levels rise',
      CyclePhaseType.ovulation: 'Ovulation phase - most fertile window',
      CyclePhaseType.luteal: 'Luteal phase - preparing for next cycle',
    };
    return descriptions[this] ?? 'Unknown phase';
  }
}

/// Model class representing the current cycle phase
class CyclePhase {
  final CyclePhaseType type;
  final DateTime startDate;
  final DateTime endDate;
  final int cycleDay;
  final bool isFertileWindow;
  final bool isOvulationDay;

  CyclePhase({
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.cycleDay,
    this.isFertileWindow = false,
    this.isOvulationDay = false,
  });

  /// Duration of this phase in days
  int get durationInDays => endDate.difference(startDate).inDays + 1;

  @override
  String toString() {
    return 'CyclePhase(type: $type, cycleDay: $cycleDay, durationInDays: $durationInDays)';
  }
}
