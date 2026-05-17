import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mad/models/user_settings.dart' as settings_model;
import 'package:mad/providers/index.dart';
import 'package:mad/screens/index.dart';
import 'package:mad/services/index.dart';
import 'package:mad/utils/app_themes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService().initialize();

  final settingsProvider = SettingsProvider();
  final cycleProvider = CycleProvider();

  await settingsProvider.initialize();
  await cycleProvider.initialize(settingsProvider);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(value: settingsProvider),
        ChangeNotifierProvider<CycleProvider>.value(value: cycleProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        return MaterialApp(
          title: 'Luna Cycle',
          theme: AppThemes.lightTheme(),
          darkTheme: AppThemes.darkTheme(),
          themeMode: _getThemeModeValue(settingsProvider.settings.themeMode),
          home: const MainApp(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }

  ThemeMode _getThemeModeValue(settings_model.ThemeMode mode) {
    switch (mode) {
      case settings_model.ThemeMode.light:
        return ThemeMode.light;
      case settings_model.ThemeMode.dark:
        return ThemeMode.dark;
      case settings_model.ThemeMode.system:
        return ThemeMode.system;
    }
  }
}

/// Main app with bottom navigation
class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  int _selectedIndex = 0;
  DateTime? _logScreenDate;

  void _goToTab(int index, {DateTime? logDate}) {
    setState(() {
      _selectedIndex = index;
      _logScreenDate = logDate;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(onLogToday: () => _goToTab(2)),
      CalendarScreen(
        onLogDate: (date) => _goToTab(2, logDate: date),
      ),
      LogTodayScreen(
        key: ValueKey(_logScreenDate?.toIso8601String() ?? 'today'),
        initialDate: _logScreenDate,
        onSaved: () => _goToTab(0),
      ),
      const InsightsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => _goToTab(index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.edit_note),
            label: 'Log',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.insights),
            label: 'Insights',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
