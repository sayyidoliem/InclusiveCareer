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
  return TextTheme(
    displayLarge: base.displayLarge?.apply(fontWeightDelta: 2),
    displayMedium: base.displayMedium?.apply(fontWeightDelta: 2),
    displaySmall: base.displaySmall?.apply(fontWeightDelta: 2),
    headlineLarge: base.headlineLarge?.apply(fontWeightDelta: 2),
    headlineMedium: base.headlineMedium?.apply(fontWeightDelta: 2),
    headlineSmall: base.headlineSmall?.apply(fontWeightDelta: 2),
    titleLarge: base.titleLarge?.apply(fontWeightDelta: 2),
    titleMedium: base.titleMedium?.apply(fontWeightDelta: 2),
    titleSmall: base.titleSmall?.apply(fontWeightDelta: 2),
    bodyLarge: base.bodyLarge?.apply(fontWeightDelta: 2),
    bodyMedium: base.bodyMedium?.apply(fontWeightDelta: 2),
    bodySmall: base.bodySmall?.apply(fontWeightDelta: 2),
    labelLarge: base.labelLarge?.apply(fontWeightDelta: 2),
    labelMedium: base.labelMedium?.apply(fontWeightDelta: 2),
    labelSmall: base.labelSmall?.apply(fontWeightDelta: 2),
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
