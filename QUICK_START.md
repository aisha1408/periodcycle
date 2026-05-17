# ⚡ Quick Start Guide - Luna Cycle

## 🎯 Get Running in 5 Minutes

### Step 1: Navigate to Project (30 seconds)
```bash
cd c:\Users\aisha\Desktop\mad\mad
```

### Step 2: Verify Dependencies (already installed)
```bash
flutter pub get
```

### Step 3: Run the App (immediate)
```bash
flutter run
```

> **Choose your device/emulator** if prompted

---

## 🧪 First Things to Test

### Home Screen
- ✅ Verify cycle day displays
- ✅ Check phase emoji appears
- ✅ Confirm next period prediction shows
- ✅ Tap "Log Today" button

### Log Today Screen
- ✅ Select flow intensity
- ✅ Click symptoms (creates ripple)
- ✅ Select mood emoji
- ✅ Add notes
- ✅ Tap Save (should show snackbar)

### Calendar Screen
- ✅ Navigate months with arrows
- ✅ Verify calendar grid displays
- ✅ Check legend shows at bottom

### Insights Screen
- ✅ View statistics cards
- ✅ Scroll to see all content
- ✅ Observe placeholder chart

### Settings Screen
- ✅ Toggle switches work
- ✅ Enter custom cycle length
- ✅ Observe input validation
- ✅ Try theme switching (top-right menu)

---

## 🎨 Test Theme Switching

### Light Mode
```
AppBar: Rose background
Cards: White background
Text: Dark gray
```

### Dark Mode
```
AppBar: Dark card color
Cards: Darker gray
Text: Light gray
Status: Rose/Lavender accents
```

---

## 📝 Add Sample Data (Manual)

1. Open **Log Today**
2. Select **Medium** flow
3. Check **Cramps** and **Bloating**
4. Select **Okay** mood
5. Add note: "Sample period entry"
6. Tap **Save Entry**
7. Go to **Home** - should update calculations

---

## 🐛 Common Issues

### **Hot Reload Not Working**
```bash
# Full restart needed
flutter run
# Or press 'R' in terminal
```

### **Seeing Lint Errors**
- These are from missing Hive adapters (future enhancement)
- App still runs fine
- Can be fixed with: `flutter pub run build_runner build`

### **Navigation Not Working**
- Check bottom nav bar at bottom of screen
- Tap different icons to switch screens

### **No Data Showing**
- Data is stored in-memory (not persistent between app restarts)
- This is expected until Hive is implemented
- See `IMPLEMENTATION_GUIDE.md` step 2 for persistence

---

## 📱 File Structure Quick Reference

```
lib/
├── main.dart              ← App entry point
├── models/               ← Data structures
├── providers/            ← State management
├── screens/              ← 5 app screens
├── widgets/              ← Reusable components
├── services/             ← Business logic
└── utils/                ← Colors, themes, constants
```

---

## 🎓 Understanding the Code

### Models (Data)
```dart
// cycle_entry.dart
CycleEntry(date, flowIntensity, isPeriodDay, notes)

// symptom_log.dart  
SymptomLog(date, symptoms, mood, notes)

// user_settings.dart
UserSettings(cycleLength, ovulationDay, theme, ...)
```

### Providers (State)
```dart
// cycle_provider.dart - Main logic
CycleProvider.currentCycleDay
CycleProvider.nextPeriodPrediction
CycleProvider.isInFertileWindow

// settings_provider.dart - User config
SettingsProvider.settings
SettingsProvider.setThemeMode()
```

### Services (Logic)
```dart
// cycle_calculation_service.dart - Algorithms
CycleCalculationService.calculateAverageCycleLength()
CycleCalculationService.calculateOvulationDate()

// storage_service.dart - Data persistence
StorageService.saveCycleEntry()
StorageService.getCycleEntries()
```

---

## 🚀 Next: Implement Persistence

When ready to save data between sessions:

1. Open `services/storage_service.dart`
2. Uncomment Hive imports
3. Implement Hive box operations (see comments)
4. Test data saves correctly

---

## 📊 App Flow

```
Splash Screen (main.dart)
    ↓
Theme Setup with Provider
    ↓
MultiProvider (Cycle + Settings)
    ↓
Bottom Navigation (5 Screens)
    ├─ Home (Dashboard)
    ├─ Calendar (Month View)
    ├─ Log Today (Entry Form)
    ├─ Insights (Analytics)
    └─ Settings (Configuration)
```

---

## 🎯 Feature Status Board

| Feature | Works? | Notes |
|---------|--------|-------|
| UI Rendering | ✅ | All screens display |
| Navigation | ✅ | Bottom nav works |
| Theme Switching | ✅ | Light/dark modes |
| Calculations | ✅ | All algorithms active |
| State Management | ✅ | Provider working |
| Form Input | ✅ | All inputs functional |
| Data Storage | ⏳ | In-memory only |
| Charts | ⏳ | Placeholder ready |
| Notifications | ⏳ | Framework ready |

---

## 💾 Data Currently Lost On Restart?

**Yes, currently.** This is expected because:
- Data is stored in-memory
- Hive persistence not yet implemented
- See `IMPLEMENTATION_GUIDE.md` for Hive setup

---

## 🔍 Debugging Tips

### View All Data
In terminal during app run, press:
- `p` - Toggle perf overlay
- `i` - Toggle widget inspector
- `L` - Show rendering perf
- `P` - Toggle WidgetBox outlines
- `q` - Quit

### Check Provider State
In any widget:
```dart
final cycle = context.read<CycleProvider>();
print(cycle.currentCycleDay);
print(cycle.averageCycleLength);
```

### View Console Logs
```bash
flutter logs
# Shows all debug prints
```

---

## 📚 Documentation Files

Read in order:
1. `README.md` - Overview
2. `COMPLETED_SUMMARY.md` - This file
3. `PROJECT_STRUCTURE.md` - Architecture deep-dive
4. `IMPLEMENTATION_GUIDE.md` - Next steps

---

## ✅ Final Checklist

Before you start development:

- [ ] Run `flutter pub get`
- [ ] Run `flutter run` successfully
- [ ] Navigate between 5 screens
- [ ] Test theme switching
- [ ] Understand Provider pattern
- [ ] Read PROJECT_STRUCTURE.md
- [ ] Understand model classes
- [ ] Familiar with services layer

---

## 🎉 You're Ready!

The app is **fully functional** and ready for:
1. Testing the UI/UX
2. Adding more features
3. Implementing persistence
4. Building and deploying

**Enjoy building! 🚀**

---

**Questions?** Check:
- Inline code comments
- `IMPLEMENTATION_GUIDE.md` for common issues
- `PROJECT_STRUCTURE.md` for architecture questions
