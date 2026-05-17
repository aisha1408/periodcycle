import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:mad/models/index.dart';
import 'package:mad/providers/index.dart';
import 'package:mad/services/cycle_calculation_service.dart';
import 'package:mad/utils/app_themes.dart';
import 'package:mad/utils/date_utils.dart' as app_date;
import 'package:mad/widgets/app_card.dart';

/// Calendar view with period, fertile, and ovulation markers from real data.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, this.onLogDate});

  final void Function(DateTime date)? onLogDate;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _focusedDay;
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _selectedDay = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        centerTitle: true,
      ),
      body: Consumer<CycleProvider>(
        builder: (context, cycleProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCard(
                  padding: 8,
                  child: TableCalendar(
                    firstDay: DateTime.utc(2020, 1, 1),
                    lastDay: DateTime.utc(2035, 12, 31),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (day) =>
                        _selectedDay != null &&
                        app_date.DateUtils.isSameDay(day, _selectedDay!),
                    calendarFormat: _calendarFormat,
                    onFormatChanged: (format) {
                      setState(() => _calendarFormat = format);
                    },
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                      });
                      _showDayActions(context, cycleProvider, selectedDay);
                    },
                    onPageChanged: (focusedDay) {
                      _focusedDay = focusedDay;
                    },
                    calendarStyle: CalendarStyle(
                      todayDecoration: BoxDecoration(
                        color: AppColors.softPink.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      selectedDecoration: const BoxDecoration(
                        color: AppColors.primaryRose,
                        shape: BoxShape.circle,
                      ),
                      markerDecoration: const BoxDecoration(
                        color: AppColors.periodRed,
                        shape: BoxShape.circle,
                      ),
                    ),
                    eventLoader: (day) {
                      if (_dayMarkers(cycleProvider, day).isEmpty) {
                        return const [];
                      }
                      return ['marker'];
                    },
                    calendarBuilders: CalendarBuilders(
                      markerBuilder: (context, day, events) {
                        if (events.isEmpty) return null;
                        final markers = _dayMarkers(cycleProvider, day);
                        return Positioned(
                          bottom: 1,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: markers
                                .take(3)
                                .map(
                                  (color) => Container(
                                    width: 6,
                                    height: 6,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_selectedDay != null)
                  _SelectedDaySummary(
                    date: _selectedDay!,
                    cycleProvider: cycleProvider,
                    onEdit: () =>
                        widget.onLogDate?.call(_selectedDay!),
                  ),
                const SizedBox(height: 16),
                _buildLegend(context),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Color> _dayMarkers(CycleProvider provider, DateTime day) {
    final normalized = DateTime(day.year, day.month, day.day);
    final markers = <Color>[];

    if (provider.isPeriodDay(normalized)) {
      markers.add(AppColors.periodRed);
    }
    if (CycleCalculationService.isOvulationDay(
      normalized,
      provider.ovulationDate,
    )) {
      markers.add(AppColors.ovulationYellow);
    } else if (CycleCalculationService.isInFertileWindow(
      normalized,
      ovulationDate: provider.ovulationDate,
    )) {
      markers.add(AppColors.fertileOrange);
    }

    return markers;
  }

  void _showDayActions(
    BuildContext context,
    CycleProvider provider,
    DateTime day,
  ) {
    final isPeriod = provider.isPeriodDay(day);

    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                app_date.DateUtils.formatDate(day),
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () async {
                  await provider.markPeriodDay(day);
                  if (sheetContext.mounted) Navigator.pop(sheetContext);
                  if (context.mounted) setState(() {});
                },
                icon: const Icon(Icons.water_drop),
                label: Text(isPeriod ? 'Update period day' : 'Mark as period'),
              ),
              if (isPeriod) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    await provider.clearPeriodDay(day);
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                    if (context.mounted) setState(() {});
                  },
                  icon: const Icon(Icons.clear),
                  label: const Text('Remove period mark'),
                ),
              ],
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  widget.onLogDate?.call(day);
                },
                icon: const Icon(Icons.edit_note),
                label: const Text('Log symptoms & mood'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegend(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Legend', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          _legendItem('Period day', AppColors.periodRed),
          _legendItem('Fertile window', AppColors.fertileOrange),
          _legendItem('Ovulation', AppColors.ovulationYellow),
        ],
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Text(label),
        ],
      ),
    );
  }
}

class _SelectedDaySummary extends StatelessWidget {
  const _SelectedDaySummary({
    required this.date,
    required this.cycleProvider,
    this.onEdit,
  });

  final DateTime date;
  final CycleProvider cycleProvider;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final entry = cycleProvider.getCycleEntryForDate(date);
    final log = cycleProvider.getSymptomLogForDate(date);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            app_date.DateUtils.formatDate(date),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (entry?.isPeriodDay == true)
            Text(
              'Period${entry?.flowIntensity != null ? ' · ${entry!.flowIntensity!.name}' : ''}',
              style: const TextStyle(color: AppColors.periodRed),
            )
          else
            const Text('Not marked as period'),
          if (log != null && log.symptoms.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Symptoms: ${log.symptoms.map((s) => s.displayName).join(', ')}'),
          ],
          if (log?.mood != null) ...[
            const SizedBox(height: 4),
            Text('Mood: ${log!.mood}'),
          ],
          if (onEdit != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onEdit,
                child: const Text('Edit log'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
