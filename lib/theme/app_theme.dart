import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../state/accessibility_controller.dart';

// ─── Brand & Semantic Colors ──────────────────────────────────────────────────

/// Palet warna resmi InclusiveCareer.
/// Gunakan [colorScheme] dari [Theme.of] untuk kontrol dan teks.
/// Gunakan nilai ini langsung hanya untuk status semantik non-Material
/// seperti label kecocokan lowongan.
abstract final class AppColors {
  static const inclusiveBlue  = Color(0xFF0E76A8);
  static const supportBlue    = Color(0xFF008DDF);
  static const careerGreen    = Color(0xFF34A853);
  static const empowerOrange  = Color(0xFFF57C00);
  static const classicDark    = Color(0xFF2C3E50);
  static const cleanWhite     = Color(0xFFFFFFFF);
  static const softSkySurface = Color(0xFFF7F9FF);
}

// ─── Test Helper ──────────────────────────────────────────────────────────────

bool _googleFontsDisabled = false;

/// Gunakan dari [setUpAll] di test suite untuk menghindari async font loading.
/// Menonaktifkan google_fonts sehingga [_buildTextTheme] memakai TextStyle
/// dengan font metrics sistem (Roboto) tanpa memicu HTTP request atau exception.
void disableGoogleFontsInTests() => _googleFontsDisabled = true;

// ─── Spacing ──────────────────────────────────────────────────────────────────

/// Skala jarak berbasis kelipatan 4px sesuai spesifikasi desain.
abstract final class AppSpacing {
  static const double xs        = 4;
  static const double sm        = 8;
  static const double md        = 12;
  static const double lg        = 16;
  static const double xl        = 24;
  static const double section   = 32;
  static const double pageMargin = 16;
}

// ─── Border Radii ─────────────────────────────────────────────────────────────

/// Radius sudut sesuai spesifikasi desain.
/// - [lg] (16) → kartu dan panel.
/// - [md] (12) → tombol dan input.
/// - [full] → chip filter dan lencana status.
abstract final class AppRadius {
  static const double sm   = 4;
  static const double base = 8;
  static const double md   = 12;
  static const double lg   = 16;
  static const double xl   = 24;
  static const double full = 9999;

  static const BorderRadius smBR   = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius baseBR = BorderRadius.all(Radius.circular(base));
  static const BorderRadius mdBR   = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgBR   = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlBR   = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius fullBR = BorderRadius.all(Radius.circular(full));
}

// ─── Motion ───────────────────────────────────────────────────────────────────

/// Durasi dan kurva animasi sesuai spesifikasi desain.
abstract final class AppMotion {
  static const Duration stateChange  = Duration(milliseconds: 100);
  static const Duration surfaceEnter = Duration(milliseconds: 220);
  static const Duration surfaceExit  = Duration(milliseconds: 150);

  static const Curve stateChangeCurve  = Curves.easeOut;
  static const Curve surfaceEnterCurve = Cubic(0.2, 0, 0, 1);
  static const Curve surfaceExitCurve  = Cubic(0.3, 0, 1, 1);
}

// ─── Color Schemes ────────────────────────────────────────────────────────────

const _lightScheme = ColorScheme(
  brightness:              Brightness.light,
  primary:                 Color(0xFF005C86),
  onPrimary:               Color(0xFFFFFFFF),
  primaryContainer:        Color(0xFF0E76A8),
  onPrimaryContainer:      Color(0xFFEBF5FF),
  secondary:               Color(0xFF006E2C),
  onSecondary:             Color(0xFFFFFFFF),
  secondaryContainer:      Color(0xFF86F898),
  onSecondaryContainer:    Color(0xFF005320),
  tertiary:                Color(0xFF8A4300),
  onTertiary:              Color(0xFFFFFFFF),
  tertiaryContainer:       Color(0xFFFFDCC6),
  onTertiaryContainer:     Color(0xFF502400),
  error:                   Color(0xFFBA1A1A),
  onError:                 Color(0xFFFFFFFF),
  errorContainer:          Color(0xFFFFDAD6),
  onErrorContainer:        Color(0xFF93000A),
  surface:                 Color(0xFFF7F9FF),
  onSurface:               Color(0xFF091D2E),
  onSurfaceVariant:        Color(0xFF40484F),
  outline:                 Color(0xFF707880),
  outlineVariant:          Color(0xFFBFC7D0),
  inverseSurface:          Color(0xFF203243),
  onInverseSurface:        Color(0xFFE8F2FF),
  inversePrimary:          Color(0xFF8ACEFF),
  surfaceDim:              Color(0xFFC9DCF3),
  surfaceBright:           Color(0xFFFFFFFF),
  surfaceContainerLowest:  Color(0xFFFFFFFF),
  surfaceContainerLow:     Color(0xFFEDF4FF),
  surfaceContainer:        Color(0xFFE3EFFF),
  surfaceContainerHigh:    Color(0xFFD9EAFF),
  surfaceContainerHighest: Color(0xFFD1E4FB),
);

const _darkScheme = ColorScheme(
  brightness:              Brightness.dark,
  primary:                 Color(0xFF8ACEFF),
  onPrimary:               Color(0xFF00344D),
  primaryContainer:        Color(0xFF0E76A8),
  onPrimaryContainer:      Color(0xFFEBF5FF),
  secondary:               Color(0xFF6DDD81),
  onSecondary:             Color(0xFF003914),
  secondaryContainer:      Color(0xFF30A550),
  onSecondaryContainer:    Color(0xFF000F03),
  tertiary:                Color(0xFFFFB786),
  onTertiary:              Color(0xFF502400),
  tertiaryContainer:       Color(0xFFAF5700),
  onTertiaryContainer:     Color(0xFFFFF1EA),
  error:                   Color(0xFFFFB4AB),
  onError:                 Color(0xFF690005),
  errorContainer:          Color(0xFF93000A),
  onErrorContainer:        Color(0xFFFFDAD6),
  surface:                 Color(0xFF021525),
  onSurface:               Color(0xFFD1E4FB),
  onSurfaceVariant:        Color(0xFFBFC7D0),
  outline:                 Color(0xFF89929A),
  outlineVariant:          Color(0xFF40484F),
  inverseSurface:          Color(0xFFD1E4FB),
  onInverseSurface:        Color(0xFF203243),
  inversePrimary:          Color(0xFF006491),
  surfaceDim:              Color(0xFF021525),
  surfaceBright:           Color(0xFF293B4D),
  surfaceContainerLowest:  Color(0xFF000F1E),
  surfaceContainerLow:     Color(0xFF091D2E),
  surfaceContainer:        Color(0xFF0E2132),
  surfaceContainerHigh:    Color(0xFF192B3D),
  surfaceContainerHighest: Color(0xFF243648),
);

// ─── Typography ───────────────────────────────────────────────────────────────

/// Membangun TextTheme dengan tiga keluarga font desain sistem:
/// - Mulish 700/800 → display, headline, title
/// - Instrument Sans 400/600 → body, label
///
/// Jika [disableGoogleFontsInTests] sudah dipanggil, mengembalikan TextTheme
/// dengan ukuran/bobot yang sama tanpa fontFamily agar tidak ada async loading.
TextTheme _buildTextTheme() {
  if (_googleFontsDisabled) {
    return const TextTheme(
      displayLarge:   TextStyle(fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: -0.5),
      displayMedium:  TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.25),
      displaySmall:   TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.2),
      headlineLarge:  TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.2),
      headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      headlineSmall:  TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      titleLarge:     TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      titleMedium:    TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      titleSmall:     TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      bodyLarge:      TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
      bodyMedium:     TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
      bodySmall:      TextStyle(fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.1),
      labelLarge:     TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.1),
      labelMedium:    TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.2),
      labelSmall:     TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.2),
    );
  }

  final mulish         = GoogleFonts.mulish;
  final instrumentSans = GoogleFonts.instrumentSans;

  return TextTheme(
    // Display → Mulish ExtraBold
    displayLarge:  mulish(fontSize: 36, fontWeight: FontWeight.w800, height: 44 / 36, letterSpacing: -0.5),
    displayMedium: mulish(fontSize: 28, fontWeight: FontWeight.w800, height: 34 / 28, letterSpacing: -0.25),
    displaySmall:  mulish(fontSize: 24, fontWeight: FontWeight.w700, height: 32 / 24, letterSpacing: -0.2),
    // Headline → Mulish Bold
    headlineLarge:  mulish(fontSize: 24, fontWeight: FontWeight.w700, height: 32 / 24, letterSpacing: -0.2),
    headlineMedium: mulish(fontSize: 20, fontWeight: FontWeight.w700, height: 28 / 20, letterSpacing: 0),
    headlineSmall:  mulish(fontSize: 18, fontWeight: FontWeight.w700, height: 24 / 18, letterSpacing: 0),
    // Title → Mulish Bold
    titleLarge:  mulish(fontSize: 18, fontWeight: FontWeight.w700, height: 24 / 18, letterSpacing: 0),
    titleMedium: mulish(fontSize: 16, fontWeight: FontWeight.w700, height: 22 / 16, letterSpacing: 0),
    titleSmall:  mulish(fontSize: 14, fontWeight: FontWeight.w700, height: 20 / 14, letterSpacing: 0),
    // Body → Instrument Sans Regular
    bodyLarge:  instrumentSans(fontSize: 16, fontWeight: FontWeight.w400, height: 24 / 16, letterSpacing: 0),
    bodyMedium: instrumentSans(fontSize: 14, fontWeight: FontWeight.w400, height: 20 / 14, letterSpacing: 0),
    bodySmall:  instrumentSans(fontSize: 12, fontWeight: FontWeight.w400, height: 18 / 12, letterSpacing: 0.1),
    // Label → Instrument Sans SemiBold
    labelLarge:  instrumentSans(fontSize: 14, fontWeight: FontWeight.w600, height: 20 / 14, letterSpacing: 0.1),
    labelMedium: instrumentSans(fontSize: 12, fontWeight: FontWeight.w600, height: 16 / 12, letterSpacing: 0.2),
    labelSmall:  instrumentSans(fontSize: 11, fontWeight: FontWeight.w600, height: 14 / 11, letterSpacing: 0.2),
  );
}

/// Gaya teks mono untuk angka tabular: gaji, skor kecocokan, jarak meter.
/// Gunakan via [Theme.of(context).textTheme.monoMd].
extension AppTextStyles on TextTheme {
  TextStyle get monoMd => GoogleFonts.sourceCodePro(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 18 / 13,
    letterSpacing: 0,
  );
}

// ─── High Contrast Overrides ──────────────────────────────────────────────────

ColorScheme _applyHighContrast(ColorScheme base) {
  if (base.brightness == Brightness.light) {
    return base.copyWith(
      primary:          const Color(0xFF002E45),
      onSurface:        const Color(0xFF000000),
      onSurfaceVariant: const Color(0xFF1A2630),
      outline:          const Color(0xFF3A4249),
    );
  }
  return base.copyWith(
    primary:          const Color(0xFFD6EDFF),
    onSurface:        const Color(0xFFFFFFFF),
    onSurfaceVariant: const Color(0xFFE8F2FF),
    outline:          const Color(0xFFB0C8E0),
  );
}

// ─── Main Theme Builder ───────────────────────────────────────────────────────

/// Membangun tema Material 3 sesuai pengaturan aksesibilitas pengguna.
ThemeData buildAppTheme(AccessibilitySettings settings) {
  final isDark    = settings.darkMode;
  final baseColor = isDark ? _darkScheme : _lightScheme;
  final cs        = settings.highContrast ? _applyHighContrast(baseColor) : baseColor;
  final tt        = settings.boldText ? _makeBoldTextTheme(_buildTextTheme()) : _buildTextTheme();

  return ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    brightness: cs.brightness,
    scaffoldBackgroundColor: cs.surface,
    textTheme: tt,

    // ── AppBar ───────────────────────────────────────────────────────────────
    appBarTheme: AppBarTheme(
      backgroundColor: cs.surfaceContainerLowest,
      foregroundColor: cs.onSurface,
      elevation: 0,
      scrolledUnderElevation: 1,
      surfaceTintColor: Colors.transparent,
      shadowColor: cs.outlineVariant,
      titleTextStyle: tt.titleLarge?.copyWith(color: cs.onSurface),
      iconTheme: IconThemeData(color: cs.onSurface),
      actionsIconTheme: IconThemeData(color: cs.onSurface),
    ),

    // ── Cards ────────────────────────────────────────────────────────────────
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgBR,
        side: BorderSide(color: cs.outlineVariant),
      ),
      color: cs.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    ),

    // ── Buttons ──────────────────────────────────────────────────────────────
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(44, 44),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdBR),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        textStyle: tt.labelLarge,
        animationDuration: AppMotion.stateChange,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 44),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdBR),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        textStyle: tt.labelLarge,
        animationDuration: AppMotion.stateChange,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdBR),
        textStyle: tt.labelLarge,
        animationDuration: AppMotion.stateChange,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(44, 44),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdBR),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        textStyle: tt.labelLarge,
        animationDuration: AppMotion.stateChange,
      ),
    ),

    // ── Chips ────────────────────────────────────────────────────────────────
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      elevation: 0,
      pressElevation: 0,
      showCheckmark: true,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      backgroundColor: cs.surfaceContainerLow,
      selectedColor: cs.secondaryContainer,
      secondarySelectedColor: cs.secondaryContainer,
      disabledColor: cs.surfaceContainerLow.withValues(alpha: 0.5),
      checkmarkColor: cs.onSecondaryContainer,
      deleteIconColor: cs.onSurfaceVariant,
      iconTheme: IconThemeData(color: cs.primary, size: 18),
      side: WidgetStateBorderSide.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return BorderSide(color: cs.secondary.withValues(alpha: 0.4));
        }
        return BorderSide(color: cs.outlineVariant);
      }),
      labelStyle: (tt.labelMedium ?? const TextStyle()).copyWith(
        color: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return cs.onSurface.withValues(alpha: 0.38);
          }
          if (states.contains(WidgetState.selected)) {
            return cs.onSecondaryContainer;
          }
          return cs.onSurface;
        }),
      ),
      secondaryLabelStyle: tt.labelMedium?.copyWith(
        color: cs.onSecondaryContainer,
      ),
    ),

    // ── Input / TextField ────────────────────────────────────────────────────
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cs.surfaceContainerLow,
      border: OutlineInputBorder(
        borderRadius: AppRadius.mdBR,
        borderSide: BorderSide(color: cs.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.mdBR,
        borderSide: BorderSide(color: cs.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.mdBR,
        borderSide: BorderSide(color: cs.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppRadius.mdBR,
        borderSide: BorderSide(color: cs.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppRadius.mdBR,
        borderSide: BorderSide(color: cs.error, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      alignLabelWithHint: true,
      hintStyle: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
    ),

    // ── NavigationBar ────────────────────────────────────────────────────────
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: cs.surfaceContainerLowest,
      elevation: 1,
      shadowColor: cs.outlineVariant,
      indicatorColor: cs.primaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return tt.labelMedium?.copyWith(color: cs.primary);
        }
        return tt.labelMedium?.copyWith(color: cs.onSurfaceVariant);
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: cs.onPrimaryContainer, size: 24);
        }
        return IconThemeData(color: cs.onSurfaceVariant, size: 24);
      }),
    ),

    // ── NavigationRail ───────────────────────────────────────────────────────
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: cs.surfaceContainerLow,
      elevation: 0,
      indicatorColor: cs.primaryContainer,
      selectedLabelTextStyle: tt.labelMedium?.copyWith(color: cs.primary),
      unselectedLabelTextStyle: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant),
      selectedIconTheme: IconThemeData(color: cs.onPrimaryContainer),
      unselectedIconTheme: IconThemeData(color: cs.onSurfaceVariant),
    ),

    // ── Divider ──────────────────────────────────────────────────────────────
    dividerTheme: DividerThemeData(
      color: cs.outlineVariant,
      thickness: 1,
      space: 1,
    ),

    // ── ListTile ─────────────────────────────────────────────────────────────
    listTileTheme: ListTileThemeData(
      minVerticalPadding: 0,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      titleTextStyle: tt.bodyLarge?.copyWith(color: cs.onSurface),
      subtitleTextStyle: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
      leadingAndTrailingTextStyle: tt.labelMedium?.copyWith(
        color: cs.onSurfaceVariant,
      ),
      iconColor: cs.onSurfaceVariant,
    ),

    // ── SnackBar ─────────────────────────────────────────────────────────────
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: cs.inverseSurface,
      contentTextStyle: tt.bodyMedium?.copyWith(color: cs.onInverseSurface),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdBR),
      elevation: 2,
    ),

    // ── Dialog ───────────────────────────────────────────────────────────────
    dialogTheme: DialogThemeData(
      backgroundColor: cs.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlBR),
      titleTextStyle: tt.headlineSmall?.copyWith(color: cs.onSurface),
      contentTextStyle: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
    ),

    // ── Bottom Sheet ─────────────────────────────────────────────────────────
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: cs.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
    ),

    // ── Badge ────────────────────────────────────────────────────────────────
    badgeTheme: BadgeThemeData(
      backgroundColor: cs.error,
      textColor: cs.onError,
      textStyle: tt.labelSmall,
    ),

    // ── FloatingActionButton ─────────────────────────────────────────────────
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: cs.primaryContainer,
      foregroundColor: cs.onPrimaryContainer,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgBR),
      elevation: 2,
    ),

    // ── Page Transitions ─────────────────────────────────────────────────────
    pageTransitionsTheme: settings.reduceMotion
        ? PageTransitionsTheme(builders: {
            for (final p in TargetPlatform.values)
              p: const _NoPageTransitionBuilder(),
          })
        : PageTransitionsTheme(builders: {
            for (final p in TargetPlatform.values)
              p: const _FadeTransitionBuilder(),
          }),
  );
}

// ─── Bold Text Override ───────────────────────────────────────────────────────

TextTheme _makeBoldTextTheme(TextTheme base) {
  TextStyle? bold(TextStyle? style) =>
      style?.copyWith(fontWeight: FontWeight.w700);
  return TextTheme(
    displayLarge:   bold(base.displayLarge),
    displayMedium:  bold(base.displayMedium),
    displaySmall:   bold(base.displaySmall),
    headlineLarge:  bold(base.headlineLarge),
    headlineMedium: bold(base.headlineMedium),
    headlineSmall:  bold(base.headlineSmall),
    titleLarge:     bold(base.titleLarge),
    titleMedium:    bold(base.titleMedium),
    titleSmall:     bold(base.titleSmall),
    bodyLarge:      bold(base.bodyLarge),
    bodyMedium:     bold(base.bodyMedium),
    bodySmall:      bold(base.bodySmall),
    labelLarge:     bold(base.labelLarge),
    labelMedium:    bold(base.labelMedium),
    labelSmall:     bold(base.labelSmall),
  );
}

// ─── Page Transition Builders ─────────────────────────────────────────────────

class _NoPageTransitionBuilder extends PageTransitionsBuilder {
  const _NoPageTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

/// Fade ringan sesuai spec motion surfaceEnter/surfaceExit.
class _FadeTransitionBuilder extends PageTransitionsBuilder {
  const _FadeTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: AppMotion.surfaceEnterCurve,
        reverseCurve: AppMotion.surfaceExitCurve,
      ),
      child: child,
    );
  }
}
