import 'package:flutter/foundation.dart';
import 'package:mad/models/index.dart';
import 'package:mad/services/index.dart';

/// Provider for managing app settings and preferences
class SettingsProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();

  UserSettings _settings = UserSettings();

  UserSettings get settings => _settings;

  /// Initializes settings from storage
  Future<void> initialize() async {
    _settings = await _storage.getSettings();
    notifyListeners();
  }

  /// Updates theme mode
  Future<void> setThemeMode(ThemeMode mode) async {
    _settings = _settings.copyWith(themeMode: mode);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  /// Toggles notifications
  Future<void> setNotificationsEnabled(bool enabled) async {
    _settings = _settings.copyWith(notificationsEnabled: enabled);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  /// Updates notification time
  Future<void> setNotificationHour(int hour) async {
    _settings = _settings.copyWith(notificationHourOfDay: hour);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  /// Toggles soft color palette
  Future<void> setSoftColors(bool enabled) async {
    _settings = _settings.copyWith(useSoftColors: enabled);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  /// Updates all settings at once
  Future<void> updateSettings(UserSettings newSettings) async {
    _settings = newSettings;
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  /// Resets settings to default
  Future<void> resetToDefaults() async {
    _settings = UserSettings();
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  /// Updates ovulation day setting
  Future<void> setOvulationDay(int day) async {
    _settings = _settings.copyWith(ovulationDay: day);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  /// Overrides average period duration
  Future<void> setAveragePeriodDuration(int duration) async {
    _settings = _settings.copyWith(averagePeriodDuration: duration);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  /// Overrides average cycle length
  Future<void> setAverageCycleLength(int length) async {
    _settings = _settings.copyWith(averageCycleLength: length);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }
}
