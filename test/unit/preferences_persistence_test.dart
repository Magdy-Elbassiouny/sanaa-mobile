import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furniflow_ai/core/localization/locale_provider.dart';
import 'package:furniflow_ai/core/theme/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Preferences Persistence — ThemeProvider', () {
    test('Loads default light theme when no preference is saved', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final provider = ThemeProvider(prefs: prefs);
      expect(provider.themeMode, equals(ThemeMode.light));
      expect(provider.isDarkMode, isFalse);
    });

    test('Restores dark theme mode from saved preferences', () async {
      SharedPreferences.setMockInitialValues({
        ThemeProvider.prefKey: 'dark',
      });
      final prefs = await SharedPreferences.getInstance();

      final provider = ThemeProvider(prefs: prefs);
      expect(provider.themeMode, equals(ThemeMode.dark));
      expect(provider.isDarkMode, isTrue);
    });

    test('Restores system theme mode from saved preferences', () async {
      SharedPreferences.setMockInitialValues({
        ThemeProvider.prefKey: 'system',
      });
      final prefs = await SharedPreferences.getInstance();

      final provider = ThemeProvider(prefs: prefs);
      expect(provider.themeMode, equals(ThemeMode.system));
    });

    test('Toggling and setting theme persists value to SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final provider = ThemeProvider(prefs: prefs);
      provider.toggleTheme();

      expect(provider.themeMode, equals(ThemeMode.dark));
      expect(prefs.getString(ThemeProvider.prefKey), equals('dark'));

      provider.setThemeMode(ThemeMode.system);
      expect(provider.themeMode, equals(ThemeMode.system));
      expect(prefs.getString(ThemeProvider.prefKey), equals('system'));
    });
  });

  group('Preferences Persistence — LocaleProvider', () {
    test('Defaults to Arabic (ar) when no preference is saved', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final provider = LocaleProvider(prefs: prefs);
      expect(provider.locale.languageCode, equals('ar'));
      expect(provider.isArabic, isTrue);
    });

    test('Restores English (en) from saved preferences', () async {
      SharedPreferences.setMockInitialValues({
        LocaleProvider.prefKey: 'en',
      });
      final prefs = await SharedPreferences.getInstance();

      final provider = LocaleProvider(prefs: prefs);
      expect(provider.locale.languageCode, equals('en'));
      expect(provider.isArabic, isFalse);
    });

    test('Toggling and setting locale persists value to SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final provider = LocaleProvider(prefs: prefs);
      provider.toggleLocale();

      expect(provider.locale.languageCode, equals('en'));
      expect(prefs.getString(LocaleProvider.prefKey), equals('en'));

      provider.setLocale(const Locale('ar'));
      expect(provider.locale.languageCode, equals('ar'));
      expect(prefs.getString(LocaleProvider.prefKey), equals('ar'));
    });
  });
}
