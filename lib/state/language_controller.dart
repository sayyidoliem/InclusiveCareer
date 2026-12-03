import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  indonesian(Locale('id'), 'Bahasa Indonesia'),
  english(Locale('en'), 'English');

  const AppLanguage(this.locale, this.label);
  final Locale locale;
  final String label;
}

class LanguageController extends ChangeNotifier {
  LanguageController(SharedPreferences prefs)
    : _prefs = prefs,
      _language = _readLanguage(prefs);

  static const _languageKey = 'app.language';
  final SharedPreferences _prefs;
  AppLanguage _language;

  AppLanguage get language => _language;
  Locale get locale => _language.locale;

  Future<void> setLanguage(AppLanguage language) async {
    if (_language == language) return;
    _language = language;
    notifyListeners();
    await _prefs.setString(_languageKey, language.name);
  }

  static AppLanguage _readLanguage(SharedPreferences prefs) {
    final value = prefs.getString(_languageKey);
    return AppLanguage.values.firstWhere(
      (language) => language.name == value,
      orElse: () => AppLanguage.indonesian,
    );
  }
}
