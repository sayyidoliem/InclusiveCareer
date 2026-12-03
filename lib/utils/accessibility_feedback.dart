import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';

import '../state/accessibility_controller.dart';

enum HapticType {
  selection,
  light,
  medium,
  heavy,
}

/// Layanan terpusat untuk umpan balik getar (haptic) dan Text-to-Speech (TTS).
/// Mendukung mode otomatis (mengikuti sistem HP) dan mode manual.
class AccessibilityFeedbackService {
  AccessibilityFeedbackService._();

  static final AccessibilityFeedbackService instance =
      AccessibilityFeedbackService._();

  FlutterTts? _tts;
  bool _ttsInitialized = false;

  Future<FlutterTts> _ensureTts() async {
    final tts = _tts ??= FlutterTts();
    if (!_ttsInitialized) {
      _ttsInitialized = true;
      try {
        await tts.setLanguage('id-ID');
      } catch (_) {
        // Fallback jika bahasa id-ID tidak tersedia di perangkat/web.
      }
    }
    return tts;
  }

  /// Apakah haptic aktif berdasarkan mode otomatis atau manual.
  bool isHapticEnabled(BuildContext context) {
    final settings = context.read<AccessibilityController>().settings;
    return switch (settings.feedbackMode) {
      // Pada mode otomatis, HapticFeedback bawaan sistem akan mengikuti
      // pengaturan getar sentuhan (Touch feedback) di sistem HP.
      AccessibilityFeedbackMode.auto => true,
      AccessibilityFeedbackMode.manual => settings.manualHapticEnabled,
    };
  }

  /// Apakah TTS aktif berdasarkan mode otomatis (TalkBack/screen reader HP)
  /// atau mode manual.
  bool isTtsEnabled(BuildContext context) {
    final settings = context.read<AccessibilityController>().settings;
    return switch (settings.feedbackMode) {
      AccessibilityFeedbackMode.auto =>
        MediaQuery.maybeAccessibleNavigationOf(context) ?? false,
      AccessibilityFeedbackMode.manual => settings.manualTtsEnabled,
    };
  }

  /// Memicu umpan balik getar jika diaktifkan.
  Future<void> triggerHaptic(
    BuildContext context, {
    HapticType type = HapticType.selection,
    bool force = false,
  }) async {
    if (!force && !isHapticEnabled(context)) return;
    if (kIsWeb) return;

    switch (type) {
      case HapticType.selection:
        await HapticFeedback.selectionClick();
      case HapticType.light:
        await HapticFeedback.lightImpact();
      case HapticType.medium:
        await HapticFeedback.mediumImpact();
      case HapticType.heavy:
        await HapticFeedback.heavyImpact();
    }
  }

  /// Membacakan teks menggunakan Text-to-Speech jika diaktifkan.
  Future<void> speak(
    BuildContext context,
    String text, {
    bool force = false,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    if (!force && !isTtsEnabled(context)) return;

    final settings = context.read<AccessibilityController>().settings;
    try {
      final tts = await _ensureTts();
      await tts.setSpeechRate(settings.ttsSpeechRate);
      await tts.stop();
      await tts.speak(trimmed);
    } catch (_) {
      // Abaikan jika platform/emulator tidak mendukung TTS.
    }
  }

  /// Menghentikan pembacaan TTS yang sedang berjalan.
  Future<void> stopSpeaking() async {
    try {
      await _tts?.stop();
    } catch (_) {
      // Abaikan error saat menghentikan TTS.
    }
  }
}
