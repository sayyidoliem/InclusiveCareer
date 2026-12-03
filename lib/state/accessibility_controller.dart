import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mode pengaturan umpan balik aksesibilitas (haptic & text-to-speech).
enum AccessibilityFeedbackMode {
  auto,
  manual,
}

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
    this.feedbackMode = AccessibilityFeedbackMode.auto,
    this.manualHapticEnabled = true,
    this.manualTtsEnabled = false,
    this.ttsSpeechRate = defaultTtsSpeechRate,
  });

  static const double defaultTextScale = 1.0;
  static const double minTextScale = 0.9;
  static const double maxTextScale = 2.0;
  static const double defaultTtsSpeechRate = 0.5;
  static const double minTtsSpeechRate = 0.25;
  static const double maxTtsSpeechRate = 1.0;

  final double textScale;
  final bool highContrast;
  final bool boldText;
  final bool reduceMotion;
  final bool darkMode;
  final bool simpleLanguage;
  final AccessibilityFeedbackMode feedbackMode;
  final bool manualHapticEnabled;
  final bool manualTtsEnabled;
  final double ttsSpeechRate;

  AccessibilitySettings copyWith({
    double? textScale,
    bool? highContrast,
    bool? boldText,
    bool? reduceMotion,
    bool? darkMode,
    bool? simpleLanguage,
    AccessibilityFeedbackMode? feedbackMode,
    bool? manualHapticEnabled,
    bool? manualTtsEnabled,
    double? ttsSpeechRate,
  }) {
    return AccessibilitySettings(
      textScale: textScale ?? this.textScale,
      highContrast: highContrast ?? this.highContrast,
      boldText: boldText ?? this.boldText,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      darkMode: darkMode ?? this.darkMode,
      simpleLanguage: simpleLanguage ?? this.simpleLanguage,
      feedbackMode: feedbackMode ?? this.feedbackMode,
      manualHapticEnabled: manualHapticEnabled ?? this.manualHapticEnabled,
      manualTtsEnabled: manualTtsEnabled ?? this.manualTtsEnabled,
      ttsSpeechRate: ttsSpeechRate ?? this.ttsSpeechRate,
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
  static const _feedbackModeKey = 'accessibility.feedbackMode';
  static const _manualHapticKey = 'accessibility.manualHapticEnabled';
  static const _manualTtsKey = 'accessibility.manualTtsEnabled';
  static const _ttsSpeechRateKey = 'accessibility.ttsSpeechRate';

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

  Future<void> setFeedbackMode(AccessibilityFeedbackMode mode) =>
      _update(_settings.copyWith(feedbackMode: mode));

  Future<void> setManualHapticEnabled(bool value) =>
      _update(_settings.copyWith(manualHapticEnabled: value));

  Future<void> setManualTtsEnabled(bool value) =>
      _update(_settings.copyWith(manualTtsEnabled: value));

  Future<void> setTtsSpeechRate(double value) {
    final clamped = value
        .clamp(
          AccessibilitySettings.minTtsSpeechRate,
          AccessibilitySettings.maxTtsSpeechRate,
        )
        .toDouble();
    return _update(_settings.copyWith(ttsSpeechRate: clamped));
  }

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
      _prefs.setString(_feedbackModeKey, next.feedbackMode.name),
      _prefs.setBool(_manualHapticKey, next.manualHapticEnabled),
      _prefs.setBool(_manualTtsKey, next.manualTtsEnabled),
      _prefs.setDouble(_ttsSpeechRateKey, next.ttsSpeechRate),
    ]);
  }

  static AccessibilitySettings _readSettings(SharedPreferences prefs) {
    final storedScale =
        prefs.getDouble(_textScaleKey) ?? AccessibilitySettings.defaultTextScale;
    final storedMode = prefs.getString(_feedbackModeKey);
    final feedbackMode = storedMode == AccessibilityFeedbackMode.manual.name
        ? AccessibilityFeedbackMode.manual
        : AccessibilityFeedbackMode.auto;
    final storedSpeechRate = prefs.getDouble(_ttsSpeechRateKey) ??
        AccessibilitySettings.defaultTtsSpeechRate;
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
      feedbackMode: feedbackMode,
      manualHapticEnabled: prefs.getBool(_manualHapticKey) ?? true,
      manualTtsEnabled: prefs.getBool(_manualTtsKey) ?? false,
      ttsSpeechRate: storedSpeechRate
          .clamp(
            AccessibilitySettings.minTtsSpeechRate,
            AccessibilitySettings.maxTtsSpeechRate,
          )
          .toDouble(),
    );
  }
}
