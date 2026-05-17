import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mad/models/index.dart';
import 'package:mad/providers/index.dart';
import 'package:mad/utils/app_constants.dart';
import 'package:mad/utils/date_utils.dart' as app_date;
import 'package:mad/widgets/app_card.dart';

/// Log screen for period flow, symptoms, and mood on a selected date.
class LogTodayScreen extends StatefulWidget {
  const LogTodayScreen({
    super.key,
    this.initialDate,
    this.onSaved,
  });

  final DateTime? initialDate;
  final VoidCallback? onSaved;

  @override
  State<LogTodayScreen> createState() => _LogTodayScreenState();
}

class _LogTodayScreenState extends State<LogTodayScreen> {
  final _notesController = TextEditingController();
  late DateTime _logDate;
  bool _isPeriodDay = false;
  String? _selectedFlow;
  String? _selectedMood;
  final Set<String> _selectedSymptoms = {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final initial = widget.initialDate ?? now;
    _logDate = DateTime(initial.year, initial.month, initial.day);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadExisting());
  }

  void _loadExisting() {
    final cycleProvider = context.read<CycleProvider>();
    final entry = cycleProvider.getCycleEntryForDate(_logDate);
    final log = cycleProvider.getSymptomLogForDate(_logDate);

    setState(() {
      _isPeriodDay = entry?.isPeriodDay ?? false;
      if (entry?.flowIntensity != null) {
        _selectedFlow = AppConstants.flowLabels[entry!.flowIntensity!.name];
      }
      _selectedMood = log?.mood;
      _selectedSymptoms.clear();
      if (log != null) {
        for (final symptom in log.symptoms) {
          _selectedSymptoms.add(symptom.displayName);
        }
      }
      _notesController.text = entry?.notes ?? log?.notes ?? '';
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isToday = app_date.DateUtils.isSameDay(_logDate, DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Text(isToday ? 'Log Today' : 'Log Entry'),
        centerTitle: true,
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCard(
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            app_date.DateUtils.formatDate(_logDate),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: _pickDate,
                          child: const Text('Change'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Period day'),
                    subtitle: const Text('Mark this day as part of your period'),
                    value: _isPeriodDay,
                    onChanged: (value) {
                      setState(() {
                        _isPeriodDay = value;
                        if (!value) _selectedFlow = null;
                      });
                    },
                  ),
                  if (_isPeriodDay) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Flow intensity',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    FlowIntensitySelector(
                      selectedFlow: _selectedFlow ?? '',
                      onFlowSelected: (flow) {
                        setState(() => _selectedFlow = flow);
                      },
                    ),
                  ],
                  const SizedBox(height: 24),
                  Text(
                    'Symptoms',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.commonSymptoms
                        .map(
                          (symptom) => SymptomChip(
                            label: symptom,
                            emoji: _symptomEmoji(symptom),
                            selected: _selectedSymptoms.contains(symptom),
                            onTap: () {
                              setState(() {
                                if (_selectedSymptoms.contains(symptom)) {
                                  _selectedSymptoms.remove(symptom);
                                } else {
                                  _selectedSymptoms.add(symptom);
                                }
                              });
                            },
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                  Text('Mood', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  MoodSelector(
                    selectedMood: _selectedMood,
                    onMoodSelected: (mood) {
                      setState(() => _selectedMood = mood);
                    },
                  ),
                  const SizedBox(height: 24),
                  Text('Notes', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Add any additional notes...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveLog,
                      child: const Text('Save Entry'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _logDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _logDate = DateTime(picked.year, picked.month, picked.day);
        _loaded = false;
      });
      _loadExisting();
    }
  }

  String _symptomEmoji(String symptom) {
    const emojis = {
      'Cramps': '🤕',
      'Bloating': '🤢',
      'Headache': '😵',
      'Backache': '🔙',
      'Fatigue': '😴',
      'Mood Changes': '😢',
      'Acne': '💧',
      'Nausea': '🤮',
    };
    return emojis[symptom] ?? '❓';
  }

  SymptomType? _symptomFromLabel(String label) {
    for (final type in SymptomType.values) {
      if (type.displayName == label) return type;
    }
    return null;
  }

  Future<void> _saveLog() async {
    final cycleProvider = context.read<CycleProvider>();
    final notes = _notesController.text.trim();

    if (_isPeriodDay) {
      FlowIntensity? flow;
      if (_selectedFlow != null && _selectedFlow!.isNotEmpty) {
        flow = switch (_selectedFlow) {
          'Light' => FlowIntensity.light,
          'Medium' => FlowIntensity.medium,
          'Heavy' => FlowIntensity.heavy,
          _ => null,
        };
      }
      await cycleProvider.markPeriodDay(
        _logDate,
        flowIntensity: flow,
        notes: notes.isNotEmpty ? notes : null,
      );
    } else {
      await cycleProvider.clearPeriodDay(_logDate);
    }

    final symptoms = _selectedSymptoms
        .map(_symptomFromLabel)
        .whereType<SymptomType>()
        .toList();

    if (symptoms.isNotEmpty || _selectedMood != null || notes.isNotEmpty) {
      final existing = cycleProvider.getSymptomLogForDate(_logDate);
      final log = SymptomLog(
        id: existing?.id,
        date: _logDate,
        symptoms: symptoms,
        mood: _selectedMood,
        notes: notes.isNotEmpty ? notes : null,
      );
      await cycleProvider.saveSymptomLog(log);
    } else {
      final existing = cycleProvider.getSymptomLogForDate(_logDate);
      if (existing != null) {
        await cycleProvider.deleteSymptomLog(existing.id);
      }
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Entry saved successfully!')),
    );
    widget.onSaved?.call();
  }
}
