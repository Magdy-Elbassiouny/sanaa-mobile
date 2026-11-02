import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  static const String prefKey = 'sanaa_locale_code';
  final SharedPreferences? _prefs;
  Locale _locale;

  LocaleProvider({
    SharedPreferences? prefs,
    Locale initialLocale = const Locale('ar'),
  })  : _prefs = prefs,
        _locale = _parseLocale(prefs?.getString(prefKey)) ?? initialLocale;

  static Locale? _parseLocale(String? code) {
    if (code == 'en') return const Locale('en');
    if (code == 'ar') return const Locale('ar');
    return null;
  }

  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == 'ar';

  void setLocale(Locale newLocale) {
    if (_locale != newLocale) {
      _locale = newLocale;
      _saveLocale(newLocale);
      notifyListeners();
    }
  }

  void toggleLocale() {
    final next = _locale.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    setLocale(next);
  }

  Future<void> _saveLocale(Locale loc) async {
    await _prefs?.setString(prefKey, loc.languageCode);
  }
}
