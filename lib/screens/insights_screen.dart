import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mad/models/index.dart';
import 'package:mad/providers/index.dart';
import 'package:mad/widgets/app_card.dart';
import 'package:mad/utils/app_themes.dart';

/// Insights screen - Statistics and trends
class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
        centerTitle: true,
      ),
      body: Consumer2<CycleProvider, SettingsProvider>(
        builder: (context, cycleProvider, settingsProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cycle Statistics
                Text(
                  'Cycle Statistics',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    children: [
                      _statRow(
                        'Average Cycle Length',
                        '${cycleProvider.averageCycleLength} days',
                      ),
                      const Divider(height: 20),
                      _statRow(
                        'Average Period Duration',
                        '${cycleProvider.averagePeriodDuration} days',
                      ),
                      const Divider(height: 20),
                      _statRow(
                        'Cycles Recorded',
                        '${cycleProvider.recordedCycleCount}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Common Symptoms
                Text(
                  'Common Symptoms',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                _buildCommonSymptoms(cycleProvider),
                const SizedBox(height: 24),

                // Cycle Insights
                Text(
                  'Your Cycle Insights',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _insightBullet(
                        '${cycleProvider.currentPhase.type.displayName} phase typically lasts ${cycleProvider.averagePeriodDuration} days',
                      ),
                      const SizedBox(height: 12),
                      _insightBullet(
                        'Your fertile window occurs around day ${settingsProvider.settings.ovulationDay}',
                      ),
                      const SizedBox(height: 12),
                      _insightBullet(
                        'You have recorded data for ${cycleProvider.entries.length} days',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Trend Chart Placeholder
                Text(
                  'Mood Trends',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        'Chart Placeholder\n(fl_chart integration)',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primaryRose,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildCommonSymptoms(CycleProvider cycleProvider) {
    final symptoms = cycleProvider.getCommonSymptoms();

    if (symptoms.isEmpty) {
      return AppCard(
        child: Text(
          'No symptoms recorded yet',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: symptoms.entries
          .toList()
          .take(6)
          .map((entry) => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.softPink.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${entry.value}'),
                    const SizedBox(width: 6),
                    Text(entry.key.displayName),
                  ],
                ),
              ))
          .toList(),
    );
  }

  Widget _insightBullet(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 4, right: 8),
          child: Text('•', style: TextStyle(fontSize: 18)),
        ),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14, height: 1.4),
          ),
        ),
      ],
    );
  }
}
