import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'screens/auth_entry_page.dart';
import 'state/accessibility_controller.dart';
import 'state/language_controller.dart';
import 'theme/app_theme.dart';

class InclusiveCareerApp extends StatelessWidget {
  const InclusiveCareerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AccessibilityController>().settings;
    final language =
        context.watch<LanguageController?>()?.language ??
        AppLanguage.indonesian;

    return MaterialApp(
      title: 'InclusiveCareer',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(settings),
      locale: language.locale,
      supportedLocales: [
        for (final supportedLanguage in AppLanguage.values)
          supportedLanguage.locale,
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => _TextScale(
        factor: settings.textScale,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const AuthEntryPage(),
    );
  }
}

/// Mengalikan ukuran teks sistem dengan pengaturan ukuran teks aplikasi.
class _TextScale extends StatelessWidget {
  const _TextScale({required this.factor, required this.child});

  final double factor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final systemScale = mediaQuery.textScaler.scale(1);
    return MediaQuery(
      data: mediaQuery.copyWith(
        textScaler: TextScaler.linear(systemScale * factor),
      ),
      child: child,
    );
  }
}
