/// Enum for theme preferences
enum ThemeMode {
  light,
  dark,
  system,
}

/// Model class for user settings and preferences
class UserSettings {
  final String id;
  final int? averageCycleLength; // User can override calculated average
  final int? averagePeriodDuration;
  final int ovulationDay; // Day relative to cycle start (default 14)
  final bool notificationsEnabled;
  final int? notificationHourOfDay; // 0-23
  final ThemeMode themeMode;
  final bool useSoftColors; // Use soft feminine color palette
  final DateTime lastUpdated;

  UserSettings({
    this.id = 'default_user',
    this.averageCycleLength,
    this.averagePeriodDuration,
    this.ovulationDay = 14,
    this.notificationsEnabled = true,
    this.notificationHourOfDay = 9,
    this.themeMode = ThemeMode.system,
    this.useSoftColors = true,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  /// Creates a copy with optional field overrides
  UserSettings copyWith({
    String? id,
    int? averageCycleLength,
    int? averagePeriodDuration,
    int? ovulationDay,
    bool? notificationsEnabled,
    int? notificationHourOfDay,
    ThemeMode? themeMode,
    bool? useSoftColors,
    DateTime? lastUpdated,
  }) {
    return UserSettings(
      id: id ?? this.id,
      averageCycleLength: averageCycleLength ?? this.averageCycleLength,
      averagePeriodDuration:
          averagePeriodDuration ?? this.averagePeriodDuration,
      ovulationDay: ovulationDay ?? this.ovulationDay,
      notificationsEnabled:
          notificationsEnabled ?? this.notificationsEnabled,
      notificationHourOfDay:
          notificationHourOfDay ?? this.notificationHourOfDay,
      themeMode: themeMode ?? this.themeMode,
      useSoftColors: useSoftColors ?? this.useSoftColors,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  /// Converts to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'averageCycleLength': averageCycleLength,
      'averagePeriodDuration': averagePeriodDuration,
      'ovulationDay': ovulationDay,
      'notificationsEnabled': notificationsEnabled,
      'notificationHourOfDay': notificationHourOfDay,
      'themeMode': themeMode.name,
      'useSoftColors': useSoftColors,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  /// Creates from JSON
  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      id: json['id'] as String? ?? 'default_user',
      averageCycleLength: json['averageCycleLength'] as int?,
      averagePeriodDuration: json['averagePeriodDuration'] as int?,
      ovulationDay: json['ovulationDay'] as int? ?? 14,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      notificationHourOfDay: json['notificationHourOfDay'] as int?,
      themeMode: json['themeMode'] != null
          ? ThemeMode.values.byName(json['themeMode'] as String)
          : ThemeMode.system,
      useSoftColors: json['useSoftColors'] as bool? ?? true,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'] as String)
          : DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'UserSettings(averageCycleLength: $averageCycleLength, ovulationDay: $ovulationDay, theme: $themeMode)';
  }
}
