import 'package:flutter/material.dart';
import '../storage/settings_storage.dart';

class ThemeState extends ChangeNotifier {
  ThemeState(this._storage);

  final SettingsStorage _storage;
  ThemeMode _mode = ThemeMode.light;
  bool _reminderEnabled = true;
  String _defaultReminderTime = '20:00';

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;
  bool get reminderEnabled => _reminderEnabled;
  String get defaultReminderTime => _defaultReminderTime;

  Future<void> load() async {
    final dark = await _storage.getDarkMode();
    final remEnabled = await _storage.getReminderEnabled();
    final remTime = await _storage.getDefaultReminderTime();
    _mode = dark ? ThemeMode.dark : ThemeMode.light;
    _reminderEnabled = remEnabled;
    _defaultReminderTime = remTime;
  }

  void setDark(bool value) {
    final newMode = value ? ThemeMode.dark : ThemeMode.light;
    if (newMode == _mode) return;
    _mode = newMode;
    notifyListeners();
    _storage.setDarkMode(value);
  }

  void setReminderEnabled(bool value) {
    if (value == _reminderEnabled) return;
    _reminderEnabled = value;
    notifyListeners();
    _storage.setReminderEnabled(value);
  }

  void setDefaultReminderTime(String time) {
    if (time == _defaultReminderTime) return;
    _defaultReminderTime = time;
    notifyListeners();
    _storage.setDefaultReminderTime(time);
  }
}
