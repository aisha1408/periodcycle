import 'package:flutter_test/flutter_test.dart';
import 'package:mad/models/cycle_entry.dart';
import 'package:mad/services/cycle_calculation_service.dart';

void main() {
  test('empty entries use default cycle length', () {
    expect(
      CycleCalculationService.calculateAverageCycleLength([]),
      28,
    );
  });

  test('period block starts are detected for cycle length', () {
    final entries = [
      CycleEntry(
        date: DateTime(2026, 1, 1),
        isPeriodDay: true,
      ),
      CycleEntry(
        date: DateTime(2026, 1, 2),
        isPeriodDay: true,
      ),
      CycleEntry(
        date: DateTime(2026, 1, 29),
        isPeriodDay: true,
      ),
    ];

    expect(
      CycleCalculationService.calculateAverageCycleLength(entries),
      28,
    );
  });

  test('next period is predicted from last period start', () {
    final entries = [
      CycleEntry(
        date: DateTime(2026, 4, 1),
        isPeriodDay: true,
      ),
    ];

    final next = CycleCalculationService.predictNextPeriod(
      entries,
      cycleLength: 28,
    );

    expect(next, DateTime(2026, 4, 29));
  });
}
