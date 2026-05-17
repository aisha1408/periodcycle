import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mad/models/index.dart';
import 'package:mad/providers/index.dart';
import 'package:mad/utils/app_themes.dart';
import 'package:mad/utils/date_utils.dart' as app_date;
import 'package:mad/widgets/app_card.dart';

/// Home/Dashboard screen - Main landing screen
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onLogToday});

  final VoidCallback? onLogToday;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Luna Cycle'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Consumer<CycleProvider>(
        builder: (context, cycleProvider, child) {
          final hasPeriodData = cycleProvider.entries.any((e) => e.isPeriodDay);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CycleStatusCard(
                  cycleDay: cycleProvider.currentCycleDay,
                  phaseType: cycleProvider.currentPhase.type.displayName,
                  phaseEmoji: _getPhaseEmoji(cycleProvider.currentPhase.type),
                  isFertile: cycleProvider.isInFertileWindow,
                  isOvulation: cycleProvider.isOvulationDay,
                ),
                if (!hasPeriodData) ...[
                  const SizedBox(height: 16),
                  AppCard(
                    backgroundColor: AppColors.softPink.withValues(alpha: 0.15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Get started',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Log your period start on the Calendar or use Log Today to begin predictions.',
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: onLogToday,
                            child: const Text('Log period'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  'Predictions',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: AppCard(
                        backgroundColor:
                            AppColors.periodRed.withValues(alpha: 0.1),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Next Period',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              app_date.DateUtils.formatDate(
                                cycleProvider.nextPeriodPrediction,
                              ),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: AppColors.periodRed),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppCard(
                        backgroundColor:
                            AppColors.ovulationYellow.withValues(alpha: 0.1),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ovulation',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              app_date.DateUtils.formatDate(
                                cycleProvider.ovulationDate,
                              ),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Your Statistics',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: AppCard(
                        child: Column(
                          children: [
                            Text(
                              'Avg Cycle Length',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${cycleProvider.averageCycleLength} days',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppCard(
                        child: Column(
                          children: [
                            Text(
                              'Avg Period Duration',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${cycleProvider.averagePeriodDuration} days',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Quick Actions',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onLogToday,
                    icon: const Icon(Icons.edit),
                    label: const Text('Log Today'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await cycleProvider.markPeriodDay(DateTime.now());
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Marked today as period day'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.water_drop_outlined),
                    label: const Text('Period started today'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _getPhaseEmoji(CyclePhaseType phaseType) {
    switch (phaseType) {
      case CyclePhaseType.period:
        return '🩸';
      case CyclePhaseType.follicular:
        return '🌱';
      case CyclePhaseType.ovulation:
        return '🎯';
      case CyclePhaseType.luteal:
        return '🌙';
    }
  }
}
