import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengaturan tampilan untuk kebutuhan aksesibilitas pengguna.
@immutable
class AccessibilitySettings {
  const AccessibilitySettings({
    this.textScale = defaultTextScale,
    this.highContrast = false,
    this.boldText = false,
    this.reduceMotion = false,
    this.darkMode = false,
    this.simpleLanguage = false,
  });

  static const double defaultTextScale = 1.0;
  static const double minTextScale = 0.9;
  static const double maxTextScale = 2.0;

  final double textScale;
  final bool highContrast;
  final bool boldText;
  final bool reduceMotion;
  final bool darkMode;
  final bool simpleLanguage;

  AccessibilitySettings copyWith({
    double? textScale,
    bool? highContrast,
    bool? boldText,
    bool? reduceMotion,
    bool? darkMode,
    bool? simpleLanguage,
  }) {
    return AccessibilitySettings(
      textScale: textScale ?? this.textScale,
      highContrast: highContrast ?? this.highContrast,
      boldText: boldText ?? this.boldText,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      darkMode: darkMode ?? this.darkMode,
      simpleLanguage: simpleLanguage ?? this.simpleLanguage,
    );
  }
}

/// Menyimpan pengaturan aksesibilitas di perangkat, termasuk di web.
class AccessibilityController extends ChangeNotifier {
  AccessibilityController(SharedPreferences prefs)
      : _prefs = prefs,
        _settings = _readSettings(prefs);

  static const _textScaleKey = 'accessibility.textScale';
  static const _highContrastKey = 'accessibility.highContrast';
  static const _boldTextKey = 'accessibility.boldText';
  static const _reduceMotionKey = 'accessibility.reduceMotion';
  static const _darkModeKey = 'accessibility.darkMode';
  static const _simpleLanguageKey = 'accessibility.simpleLanguage';

  final SharedPreferences _prefs;
  AccessibilitySettings _settings;

  AccessibilitySettings get settings => _settings;

  Future<void> setTextScale(double value) {
    final clamped = value
        .clamp(
          AccessibilitySettings.minTextScale,
          AccessibilitySettings.maxTextScale,
        )
        .toDouble();
    return _update(_settings.copyWith(textScale: clamped));
  }

  Future<void> setHighContrast(bool value) =>
      _update(_settings.copyWith(highContrast: value));

  Future<void> setBoldText(bool value) =>
      _update(_settings.copyWith(boldText: value));

  Future<void> setReduceMotion(bool value) =>
      _update(_settings.copyWith(reduceMotion: value));

  Future<void> setDarkMode(bool value) =>
      _update(_settings.copyWith(darkMode: value));

  Future<void> setSimpleLanguage(bool value) =>
      _update(_settings.copyWith(simpleLanguage: value));

  Future<void> resetToDefaults() => _update(const AccessibilitySettings());

  Future<void> _update(AccessibilitySettings next) async {
    _settings = next;
    notifyListeners();
    await Future.wait([
      _prefs.setDouble(_textScaleKey, next.textScale),
      _prefs.setBool(_highContrastKey, next.highContrast),
      _prefs.setBool(_boldTextKey, next.boldText),
      _prefs.setBool(_reduceMotionKey, next.reduceMotion),
      _prefs.setBool(_darkModeKey, next.darkMode),
      _prefs.setBool(_simpleLanguageKey, next.simpleLanguage),
    ]);
  }

  static AccessibilitySettings _readSettings(SharedPreferences prefs) {
    final storedScale =
        prefs.getDouble(_textScaleKey) ?? AccessibilitySettings.defaultTextScale;
    return AccessibilitySettings(
      textScale: storedScale
          .clamp(
            AccessibilitySettings.minTextScale,
            AccessibilitySettings.maxTextScale,
          )
          .toDouble(),
      highContrast: prefs.getBool(_highContrastKey) ?? false,
      boldText: prefs.getBool(_boldTextKey) ?? false,
      reduceMotion: prefs.getBool(_reduceMotionKey) ?? false,
      darkMode: prefs.getBool(_darkModeKey) ?? false,
      simpleLanguage: prefs.getBool(_simpleLanguageKey) ?? false,
    );
  }
}
