import 'package:flutter/material.dart';

import '../state/accessibility_controller.dart';

/// Palet warna resmi InclusiveCareer.
abstract final class AppColors {
  static const inclusiveBlue = Color(0xFF0E76A8);
  static const supportBlue = Color(0xFF008DDF);
  static const careerGreen = Color(0xFF34A853);
  static const empowerOrange = Color(0xFFF57C00);
  static const classicDark = Color(0xFF2C3E50);
  static const cleanWhite = Color(0xFFFFFFFF);
}

/// Membangun tema Material sesuai pengaturan aksesibilitas pengguna.
ThemeData buildAppTheme(AccessibilitySettings settings) {
  final brightness = settings.darkMode ? Brightness.dark : Brightness.light;
  final baseScheme = ColorScheme.fromSeed(
    seedColor: AppColors.inclusiveBlue,
    brightness: brightness,
    contrastLevel: settings.highContrast ? 1.0 : 0.0,
  );
  final colorScheme = settings.darkMode
      ? baseScheme.copyWith(
          primary: AppColors.supportBlue,
          secondary: AppColors.careerGreen,
          tertiary: AppColors.empowerOrange,
        )
      : baseScheme.copyWith(
          primary: AppColors.inclusiveBlue,
          secondary: AppColors.supportBlue,
          tertiary: AppColors.empowerOrange,
          surface: AppColors.cleanWhite,
          onSurface: AppColors.classicDark,
        );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    brightness: brightness,
    scaffoldBackgroundColor: settings.darkMode ? null : AppColors.cleanWhite,
  );

  return base.copyWith(
    textTheme: settings.boldText
        ? _makeBoldTextTheme(base.textTheme)
        : base.textTheme,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      alignLabelWithHint: true,
    ),
    pageTransitionsTheme: settings.reduceMotion
        ? PageTransitionsTheme(
            builders: {
              for (final platform in TargetPlatform.values)
                platform: const _NoPageTransitionBuilder(),
            },
          )
        : base.pageTransitionsTheme,
  );
}

/// Membuat versi tebal dari semua gaya teks di TextTheme.
TextTheme _makeBoldTextTheme(TextTheme base) {
  TextStyle? bold(TextStyle? style) =>
      style?.copyWith(fontWeight: FontWeight.w700);

  return TextTheme(
    displayLarge: bold(base.displayLarge),
    displayMedium: bold(base.displayMedium),
    displaySmall: bold(base.displaySmall),
    headlineLarge: bold(base.headlineLarge),
    headlineMedium: bold(base.headlineMedium),
    headlineSmall: bold(base.headlineSmall),
    titleLarge: bold(base.titleLarge),
    titleMedium: bold(base.titleMedium),
    titleSmall: bold(base.titleSmall),
    bodyLarge: bold(base.bodyLarge),
    bodyMedium: bold(base.bodyMedium),
    bodySmall: bold(base.bodySmall),
    labelLarge: bold(base.labelLarge),
    labelMedium: bold(base.labelMedium),
    labelSmall: bold(base.labelSmall),
  );
}

class _NoPageTransitionBuilder extends PageTransitionsBuilder {
  const _NoPageTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}
