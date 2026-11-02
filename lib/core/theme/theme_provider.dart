import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const String prefKey = 'sanaa_theme_mode';
  final SharedPreferences? _prefs;
  ThemeMode _themeMode;

  ThemeProvider({
    SharedPreferences? prefs,
    ThemeMode initialMode = ThemeMode.light,
  })  : _prefs = prefs,
        _themeMode = _parseThemeMode(prefs?.getString(prefKey)) ?? initialMode;

  static ThemeMode? _parseThemeMode(String? raw) {
    if (raw == 'dark') return ThemeMode.dark;
    if (raw == 'light') return ThemeMode.light;
    if (raw == 'system') return ThemeMode.system;
    return null;
  }

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  void toggleTheme() {
    final next = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    setThemeMode(next);
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode != mode) {
      _themeMode = mode;
      _saveThemeMode(mode);
      notifyListeners();
    }
  }

  Future<void> _saveThemeMode(ThemeMode mode) async {
    final val = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };
    await _prefs?.setString(prefKey, val);
  }
}
