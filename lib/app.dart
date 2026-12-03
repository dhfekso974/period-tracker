import 'package:flutter/material.dart';

import 'models/app_settings.dart';
import 'models/cycle_entry.dart';
import 'screens/calendar_screen.dart';
import 'screens/home_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/settings_screen.dart';
import 'services/export_service.dart';
import 'services/notification_service.dart';
import 'services/prediction_service.dart';
import 'services/storage_service.dart';
import 'widgets/app_theme.dart';

class PeriodApp extends StatefulWidget {
  const PeriodApp({super.key});

  @override
  State<PeriodApp> createState() => _PeriodAppState();
}

class _PeriodAppState extends State<PeriodApp> {
  List<CycleEntry> _entries = [];
  AppSettings _settings = AppSettings();
  bool _loaded = false;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final entries = await StorageService.loadEntries();
    final settings = await StorageService.loadSettings();
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _settings = settings;
      _loaded = true;
    });
  }

  Future<void> _persist() async {
    await StorageService.saveEntries(_entries);
    await StorageService.saveSettings(_settings);
    await _syncNotification();
  }

  Future<void> _syncNotification() async {
    if (!_settings.notificationEnabled) {
      await NotificationService.cancelAll();
      return;
    }
    final prediction = PredictionService.predict(_entries, _settings);
    final remindAt = prediction.center.subtract(
      Duration(days: _settings.reminderDays),
    );
    await NotificationService.scheduleReminder(remindAt);
  }

  void _saveEntry(CycleEntry entry) {
    setState(() {
      final index = _entries.indexWhere((e) => e.id == entry.id);
      if (index >= 0) {
        _entries[index] = entry;
      } else {
        _entries.add(entry);
      }
      _entries.sort((a, b) => a.start.compareTo(b.start));
      final starts = _entries.map((e) => e.start).toList()..sort();
      if (starts.isNotEmpty) {
        _settings = _settings.copyWith(lastStart: starts.last);
      }
    });
    _persist();
  }

  void _deleteEntry(String id) {
    setState(() {
      _entries.removeWhere((e) => e.id == id);
    });
    _persist();
  }

  void _updateSettings(AppSettings next) {
    setState(() => _settings = next);
    _persist();
  }

  Future<String> _export() => ExportService.exportJson(_entries, _settings);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.data(_settings.themeIndex, _settings.customColor);
    if (!_loaded) {
      return MaterialApp(
        theme: theme,
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    if (_settings.lastStart == null) {
      return MaterialApp(
        theme: theme,
        debugShowCheckedModeBanner: false,
        home: OnboardingScreen(
          onDone: (settings) {
            setState(() => _settings = settings);
            _persist();
          },
        ),
      );
    }
    return MaterialApp(
      theme: theme,
      debugShowCheckedModeBanner: false,
      home: MainShell(
        tab: _tab,
        onTabChanged: (i) => setState(() => _tab = i),
        entries: _entries,
        settings: _settings,
        onSaveEntry: _saveEntry,
        onDeleteEntry: _deleteEntry,
        onUpdateSettings: _updateSettings,
        onExport: _export,
      ),
    );
  }
}

class MainShell extends StatelessWidget {
  final int tab;
  final ValueChanged<int> onTabChanged;
  final List<CycleEntry> entries;
  final AppSettings settings;
  final ValueChanged<CycleEntry> onSaveEntry;
  final ValueChanged<String> onDeleteEntry;
  final ValueChanged<AppSettings> onUpdateSettings;
  final Future<String> Function() onExport;

  const MainShell({
    super.key,
    required this.tab,
    required this.onTabChanged,
    required this.entries,
    required this.settings,
    required this.onSaveEntry,
    required this.onDeleteEntry,
    required this.onUpdateSettings,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        entries: entries,
        settings: settings,
        onSaveEntry: onSaveEntry,
        onGoCalendar: () => onTabChanged(1),
      ),
      CalendarScreen(
        entries: entries,
        settings: settings,
        onSaveEntry: onSaveEntry,
        onDeleteEntry: onDeleteEntry,
      ),
      InsightsScreen(entries: entries, settings: settings),
      SettingsScreen(
        settings: settings,
        entries: entries,
        onUpdateSettings: onUpdateSettings,
        onExport: onExport,
        onDeleteEntry: onDeleteEntry,
      ),
    ];

    return Scaffold(
      body: SafeArea(child: pages[tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: onTabChanged,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: '首页'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined), label: '日历'),
          NavigationDestination(icon: Icon(Icons.insights_outlined), label: '洞察'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: '设置'),
        ],
      ),
    );
  }
}
