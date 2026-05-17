import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mad/providers/index.dart';
import 'package:mad/services/index.dart';
import 'package:mad/models/user_settings.dart' as settings_model;
import 'package:mad/widgets/app_card.dart';
import 'package:mad/utils/app_themes.dart';

/// Settings screen - App configuration and preferences
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _cycleLengthController;
  late TextEditingController _ovulationDayController;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsProvider>().settings;
    _cycleLengthController =
        TextEditingController(text: settings.averageCycleLength?.toString() ?? '');
    _ovulationDayController =
        TextEditingController(text: settings.ovulationDay.toString());
  }

  @override
  void dispose() {
    _cycleLengthController.dispose();
    _ovulationDayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cycle Settings Section
                Text(
                  'Cycle Settings',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Cycle Length Input
                      Text(
                        'Average Cycle Length (days)',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _cycleLengthController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'Default: 28',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onChanged: (value) {
                          final length = int.tryParse(value);
                          if (length != null && length >= 20 && length <= 45) {
                            context
                                .read<SettingsProvider>()
                                .setAverageCycleLength(length);
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // Ovulation Day Input
                      Text(
                        'Ovulation Day (cycle day)',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _ovulationDayController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'Default: 14',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onChanged: (value) {
                          final day = int.tryParse(value);
                          if (day != null && day >= 8 && day <= 21) {
                            context
                                .read<SettingsProvider>()
                                .setOvulationDay(day);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Display Settings Section
                Text(
                  'Display',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    children: [
                      // Theme Mode
                      _settingRow(
                        'Theme',
                        DropdownButton<settings_model.ThemeMode>(
                          value: settingsProvider.settings.themeMode,
                          items: settings_model.ThemeMode.values
                              .map((mode) => DropdownMenuItem<settings_model.ThemeMode>(
                                    value: mode,
                                    child: Text(mode.name.toUpperCase()),
                                  ))
                              .toList(),
                          onChanged: (mode) {
                            if (mode != null) {
                              settingsProvider.setThemeMode(mode);
                            }
                          },
                        ),
                      ),
                      const Divider(height: 20),

                      // Soft Colors Toggle
                      _settingRow(
                        'Soft Color Palette',
                        Switch(
                          value: settingsProvider.settings.useSoftColors,
                          onChanged: (value) {
                            settingsProvider.setSoftColors(value);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Notification Settings Section
                Text(
                  'Notifications',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    children: [
                      // Enable Notifications
                      _settingRow(
                        'Enable Notifications',
                        Switch(
                          value: settingsProvider.settings.notificationsEnabled,
                          onChanged: (value) {
                            settingsProvider.setNotificationsEnabled(value);
                          },
                        ),
                      ),
                      if (settingsProvider.settings.notificationsEnabled) ...[
                        const Divider(height: 20),

                        // Notification Time
                        _settingRow(
                          'Notification Time',
                          Text(
                            '${settingsProvider.settings.notificationHourOfDay}:00',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // About Section
                Text(
                  'About',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _aboutRow('App Name', 'Luna Cycle'),
                      const Divider(height: 20),
                      _aboutRow('Version', '1.0.0'),
                      const Divider(height: 20),
                      _aboutRow('Data Storage', 'Local (saved on device)'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Danger Zone
                Text(
                  'Danger Zone',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.periodRed,
                      ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => _showResetDialog(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.periodRed,
                      side: const BorderSide(color: AppColors.periodRed),
                    ),
                    child: const Text('Reset All Data'),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _settingRow(String label, Widget control) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        control,
      ],
    );
  }

  Widget _aboutRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset All Data?'),
        content: const Text(
          'This action cannot be undone. All your cycle data will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              final messenger = ScaffoldMessenger.of(context);
              final settingsProvider = context.read<SettingsProvider>();
              final cycleProvider = context.read<CycleProvider>();

              await StorageService().clearAllData();
              await settingsProvider.resetToDefaults();
              await cycleProvider.initialize(settingsProvider);

              navigator.pop();
              messenger.showSnackBar(
                const SnackBar(content: Text('All data has been reset')),
              );
            },
            child: const Text(
              'Reset',
              style: TextStyle(color: AppColors.periodRed),
            ),
          ),
        ],
      ),
    );
  }
}
