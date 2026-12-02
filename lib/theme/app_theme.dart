import 'package:flutter/material.dart';

import '../state/accessibility_controller.dart';

const _brandColor = Color(0xFF0B5C8A);

/// Membangun tema Material sesuai pengaturan aksesibilitas pengguna.
ThemeData buildAppTheme(AccessibilitySettings settings) {
  final brightness = settings.darkMode ? Brightness.dark : Brightness.light;
  final colorScheme = ColorScheme.fromSeed(
    seedColor: _brandColor,
    brightness: brightness,
    contrastLevel: settings.highContrast ? 1.0 : 0.0,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    brightness: brightness,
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
