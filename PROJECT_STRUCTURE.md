# Luna Cycle - Period & Fertility Tracker App

A comprehensive Flutter-based period and fertility tracking application with cycle predictions, symptom logging, and insightful analytics.

## 📋 Project Overview

Luna Cycle helps users track their menstrual cycle, log symptoms, predict fertile windows, and understand their cycle patterns through beautiful data visualization. Built with Flutter, it offers a soft, feminine design with dark mode support and complete local data privacy.

## 🎯 Core Features

### 1. **Period & Cycle Logging**
- Log period start/end dates
- Track flow intensity (light, medium, heavy)
- Add notes for each period
- Automatic cycle detection

### 2. **Symptom Tracking**
- Daily symptom logging (cramps, bloating, headache, fatigue, mood, acne, etc.)
- Symptom severity levels
- Mood tracking with emoji selection
- Custom notes per day

### 3. **Fertility Predictions**
- Automatic cycle length calculation based on historical data
- Ovulation day estimation (standard 14-day rule + adjustable)
- Fertile window calculation (5 days before ovulation)
- Customizable cycle parameters in settings

### 4. **Calendar View**
- Monthly calendar with color-coded days:
  - 🩸 Period days (red)
  - 💚 Fertile window (orange)
  - 🎯 Ovulation day (yellow)
  - 🌱 Safe days (green)
- Quick day navigation and logging

### 5. **Insights & Analytics**
- Average cycle length and period duration
- Common symptom trends
- Mood patterns over time
- Cycle statistics and trends
- Charts powered by fl_chart

### 6. **Customizable Settings**
- Theme selection (light/dark/system)
- Soft color palette toggle
- Custom cycle length override
- Adjustable ovulation day
- Notification preferences
- Data export and reset options

## 📁 Project Structure

```
lib/
├── main.dart                      # App entry point and root widget
├── models/                        # Data models
│   ├── cycle_entry.dart          # Period entry model
│   ├── symptom_log.dart          # Symptom tracking model
│   ├── user_settings.dart        # User preferences model
│   ├── cycle_phase.dart          # Cycle phase enum and model
│   └── index.dart                # Barrel export file
├── providers/                     # State management (Provider)
│   ├── cycle_provider.dart       # Main cycle logic provider
│   ├── settings_provider.dart    # Settings management provider
│   └── index.dart                # Barrel export file
├── screens/                       # UI Screens
│   ├── home_screen.dart          # Dashboard with cycle status
│   ├── calendar_screen.dart      # Monthly calendar view
│   ├── log_today_screen.dart     # Daily entry form
│   ├── insights_screen.dart      # Analytics and trends
│   ├── settings_screen.dart      # App configuration
│   └── index.dart                # Barrel export file
├── widgets/                       # Reusable UI components
│   ├── app_card.dart             # Card widget and components
│   │   ├── AppCard              # Custom card widget
│   │   ├── CycleStatusCard      # Status display
│   │   ├── CalendarDayCell      # Calendar cell
│   │   ├── SymptomChip          # Symptom selector
│   │   ├── FlowIntensitySelector # Flow selector
│   │   └── MoodSelector         # Mood picker
│   └── index.dart                # Barrel export file
├── services/                      # Business logic and data access
│   ├── cycle_calculation_service.dart  # Cycle algorithms
│   ├── storage_service.dart      # Data persistence (Hive)
│   ├── notification_service.dart # Local notifications
│   └── index.dart                # Barrel export file
└── utils/                         # Utility functions and constants
    ├── app_themes.dart           # Theme definitions
    ├── app_constants.dart        # App-wide constants
    ├── date_utils.dart           # Date formatting utilities
    └── index.dart                # Barrel export file
```

## 🔧 Tech Stack

### Core Framework
- **Flutter** (3.11.5+) - UI framework
- **Dart** - Programming language

### State Management
- **Provider (6.1.5+1)** - Reactive state management

### Local Storage
- **Hive (2.2.3+)** - Local database for fast persistence
- **hive_flutter** - Flutter integration for Hive
- **sqflite** (optional) - Alternative SQL-based storage

### UI/UX
- **table_calendar (3.1.3+)** - Calendar widget
- **fl_chart (0.68.0+)** - Charts and graphs
- **Material 3** - Modern design system

### Notifications & Utilities
- **flutter_local_notifications (17.2.4+)** - Local push notifications
- **intl (0.19.0+)** - Internationalization and formatting
- **uuid (4.0.0+)** - ID generation

## 🎨 Design Features

### Color Palette
- **Primary Rose**: #C2185B (soft pink)
- **Lavender**: #B39DDB (secondary color)
- **Period Red**: #D32F2F
- **Fertile Orange**: #FFA726
- **Ovulation Yellow**: #FFEB3B
- **Safe Green**: #66BB6A

### Typography
- Modern Material 3 typography
- Soft, rounded edges throughout
- Feminine yet professional design
- Full dark mode support

## 📱 Screens Overview

### 1. Home Screen
- Current cycle day and phase
- Fertility status indicators
- Next period prediction
- Average statistics cards
- Quick access to logging

### 2. Calendar Screen
- Monthly view with marked cycle phases
- Color-coded calendar cells
- Legend showing phase indicators
- Month navigation

### 3. Log Today Screen
- Flow intensity selector (light/medium/heavy)
- Multi-select symptoms with severity
- Mood emoji selector
- Notes text field
- Save entry button

### 4. Insights Screen
- Cycle statistics (length, duration, count)
- Common symptoms frequency
- Mood trends chart placeholder
- Cycle insights and observations

### 5. Settings Screen
- Cycle length configuration
- Ovulation day adjustment
- Theme mode selection
- Soft color palette toggle
- Notification preferences
- Data management (reset/export)

## 🔄 Data Models

### CycleEntry
```dart
- id: String (UUID)
- date: DateTime
- flowIntensity: FlowIntensity (light/medium/heavy)
- isPeriodDay: bool
- notes: String?
- createdAt: DateTime
- updatedAt: DateTime
```

### SymptomLog
```dart
- id: String (UUID)
- date: DateTime
- symptoms: List<SymptomType>
- severity: Map<SymptomType, SymptomSeverity>
- mood: String?
- moodIntensity: int? (1-5 scale)
- notes: String?
- createdAt: DateTime
- updatedAt: DateTime
```

### UserSettings
```dart
- id: String
- averageCycleLength: int?
- averagePeriodDuration: int?
- ovulationDay: int (default: 14)
- notificationsEnabled: bool
- notificationHourOfDay: int?
- themeMode: ThemeMode
- useSoftColors: bool
- lastUpdated: DateTime
```

## 🧮 Cycle Calculation Logic

### Key Algorithms

1. **Average Cycle Length**
   - Calculates from at least 2 complete cycles
   - Formula: (total days) / (number of cycles - 1)
   - Default: 28 days

2. **Ovulation Date**
   - Standard: 14 days before next predicted period
   - Customizable in settings
   - Formula: next_period_date - ovulation_day

3. **Fertile Window**
   - 5 days before ovulation + ovulation day + 1 day after
   - Formula: [ovulation_date - 5 days, ovulation_date + 1 day]
   - High fertility period

4. **Cycle Phases**
   - Period: Day 1-5 (customizable)
   - Follicular: Post-period to ovulation
   - Ovulation: Day 13-15 (customizable)
   - Luteal: Post-ovulation to period start

## 💾 Data Persistence

### Storage Strategy
- **Primary**: Hive (fast, reliable local database)
- **Format**: JSON-serializable models
- **Backup**: Export to JSON string
- **Privacy**: 100% local storage, no cloud sync

### Stored Entities
- `cycle_entries` - All period logs
- `symptom_logs` - All symptom records
- `user_settings` - User preferences

## 🔔 Notifications (Future Enhancement)

```dart
- Period start reminders
- Ovulation window alerts
- Daily mood/symptom prompts
- Customizable reminder time
```

## 📊 Sample Statistics Calculations

```
const sampleCycles = [
  {date: '2024-01-01', flow: 'heavy', isPeriod: true},
  {date: '2024-01-02', flow: 'heavy', isPeriod: true},
  // ...
  {date: '2024-01-29', flow: 'light', isPeriod: true},
];

averageCycleLength = 28 days
averagePeriodDuration = 5 days
nextPeriod = 2024-02-28
ovulationDate = 2024-02-14
fertileWindow = 2024-02-09 to 2024-02-15
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.11.5+
- Dart SDK 3.11.5+

### Installation

1. **Clone/Setup the project**
```bash
cd mad
flutter pub get
```

2. **Run the app**
```bash
flutter run
```

3. **Build for production**
```bash
flutter build apk      # Android
flutter build ios      # iOS
flutter build web      # Web
```

## 📝 Usage Guide

### Logging Your Period
1. Navigate to "Log Today"
2. Select flow intensity
3. Add notes if needed
4. Tap "Save Entry"

### Tracking Symptoms
1. Go to "Log Today"
2. Select symptoms by tapping chips
3. Choose severity if needed
4. Add mood and notes
5. Save entry

### Viewing Predictions
1. Check "Home" for next period
2. View "Calendar" for visual timeline
3. Adjust settings for accuracy

### Customizing Cycle
1. Go to "Settings"
2. Enter custom cycle length
3. Adjust ovulation day
4. Changes apply immediately

## 🔄 Provider State Management

### CycleProvider
- Manages cycle entries and symptom logs
- Calculates cycle metrics
- Emits notifications on data changes
- Handles CRUD operations for cycle data

### SettingsProvider
- Manages user preferences
- Persists settings to storage
- Notifies UI of theme/setting changes
- Handles settings initialization

## 🎯 Future Enhancements

- [ ] Hive database implementation (currently in-memory)
- [ ] fl_chart integration for trending
- [ ] flutter_local_notifications implementation
- [ ] Sync across devices (optional backend)
- [ ] Export to PDF or CSV
- [ ] Period prediction algorithm refinement
- [ ] Wearable integration
- [ ] Companion app for partners
- [ ] Pregnancy mode
- [ ] Community sharing (anonymous)

## 🤝 Contributing

Contributions are welcome! Please:
1. Create a feature branch
2. Make your changes
3. Test thoroughly
4. Submit a pull request

## 📄 License

MIT License - See LICENSE file for details

## 🙏 Acknowledgments

- Flutter community for amazing packages
- Medical references for cycle calculations
- Inspiration from existing period tracker apps

## 📞 Support

For issues, questions, or feature requests, please file an issue in the repository.

---

**Luna Cycle** - Track your cycle with grace and confidence 🌙💚
