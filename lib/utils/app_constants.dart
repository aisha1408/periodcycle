
/// Application-wide constants and strings
class AppConstants {
  // App info
  static const String appName = 'Luna Cycle';
  static const String appVersion = '1.0.0';

  // Cycle calculation defaults
  static const int defaultCycleLength = 28;
  static const int defaultPeriodDuration = 5;
  static const int defaultOvulationDay = 14;
  static const int fertileWindowDays = 5; // Days before ovulation

  // UI constants
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 12.0;
  static const double defaultElevation = 2.0;

  // Notification constants
  static const String periodReminderChannel = 'period_reminder';
  static const String ovulationReminderChannel = 'ovulation_reminder';

  // Sample symptoms for logging
  static const List<String> commonSymptoms = [
    'Cramps',
    'Bloating',
    'Headache',
    'Backache',
    'Fatigue',
    'Mood Changes',
    'Acne',
    'Nausea',
  ];

  // Mood options
  static const List<String> moodOptions = [
    '😊 Great',
    '😐 Good',
    '😕 Okay',
    '😢 Sad',
    '😤 Frustrated',
    '😰 Anxious',
  ];

  // Flow intensity labels
  static const Map<String, String> flowLabels = {
    'light': 'Light',
    'medium': 'Medium',
    'heavy': 'Heavy',
  };

  // Date format strings
  static const String dateFormat = 'MMM d, yyyy';
  static const String monthYearFormat = 'MMMM yyyy';
  static const String timeFormat = 'HH:mm';
}

/// Common padding sizes
class Insets {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
}

/// Common border radius sizes
class BorderRadiusValues {
  static const double sm = 4.0;
  static const double md = 8.0;
  static const double lg = 12.0;
  static const double xl = 16.0;
  static const double round = 50.0;
}
