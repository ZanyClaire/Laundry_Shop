import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Complete Tide & Fold color token set matching `tide_fold_design_system.md`.
@immutable
class TideFoldColors extends ThemeExtension<TideFoldColors> {
  const TideFoldColors({
    required this.oceanBlue,
    required this.brightCoral,
    required this.iceBlue,
    required this.charcoal,
    required this.success,
    required this.warning,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.background,
    required this.onBackground,
    required this.surface,
    required this.surfaceDim,
    required this.surfaceBright,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.onSurface,
    required this.surfaceVariant,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.inverseSurface,
    required this.inverseOnSurface,
    required this.inversePrimary,
  });

  final Color oceanBlue;
  final Color brightCoral;
  final Color iceBlue;
  final Color charcoal;
  final Color success;
  final Color warning;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color tertiary;
  final Color onTertiary;
  final Color tertiaryContainer;
  final Color onTertiaryContainer;
  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color background;
  final Color onBackground;
  final Color surface;
  final Color surfaceDim;
  final Color surfaceBright;
  final Color surfaceContainerLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color onSurface;
  final Color surfaceVariant;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final Color inverseSurface;
  final Color inverseOnSurface;
  final Color inversePrimary;

  static const light = TideFoldColors(
    oceanBlue: Color(0xFF0077B6),
    brightCoral: Color(0xFFFF6B6B),
    iceBlue: Color(0xFFF0F8FF),
    charcoal: Color(0xFF1E293B),
    success: Color(0xFF0D9488),
    warning: Color(0xFFD97706),
    primary: Color(0xFF005D90),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF0077B6),
    onPrimaryContainer: Color(0xFFF3F7FF),
    secondary: Color(0xFFAE2F34),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFF6B6B),
    onSecondaryContainer: Color(0xFF6D0010),
    tertiary: Color(0xFF864A00),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFA95F00),
    onTertiaryContainer: Color(0xFFFFF6F1),
    error: Color(0xFFBF0715),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000B),
    background: Color(0xFFF0F8FF),
    onBackground: Color(0xFF1E293B),
    surface: Color(0xFFF0F8FF),
    surfaceDim: Color(0xFFCBDBF5),
    surfaceBright: Color(0xFFF8F9FF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFEFF4FF),
    surfaceContainer: Color(0xFFE5EEFF),
    surfaceContainerHigh: Color(0xFFDCE9FF),
    surfaceContainerHighest: Color(0xFFD3E4FE),
    onSurface: Color(0xFF1E293B),
    surfaceVariant: Color(0xFFDCE3EE),
    onSurfaceVariant: Color(0xFF404850),
    outline: Color(0xFF707881),
    outlineVariant: Color(0xFFBFC7D1),
    inverseSurface: Color(0xFF213145),
    inverseOnSurface: Color(0xFFEAF1FF),
    inversePrimary: Color(0xFF94CCFF),
  );

  static const dark = TideFoldColors(
    oceanBlue: Color(0xFF0077B6),
    brightCoral: Color(0xFFFF6B6B),
    iceBlue: Color(0xFFF0F8FF),
    charcoal: Color(0xFF1E293B),
    success: Color(0xFF14B8A6),
    warning: Color(0xFFF59E0B),
    primary: Color(0xFF94CCFF),
    onPrimary: Color(0xFF003352),
    primaryContainer: Color(0xFF0077B6),
    onPrimaryContainer: Color(0xFFF3F7FF),
    secondary: Color(0xFFFFB3B0),
    onSecondary: Color(0xFF68000F),
    secondaryContainer: Color(0xFF901822),
    onSecondaryContainer: Color(0xFFFF9E9B),
    tertiary: Color(0xFFFFB877),
    onTertiary: Color(0xFF4B2700),
    tertiaryContainer: Color(0xFFA95F00),
    onTertiaryContainer: Color(0xFFFFF6F1),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000B),
    onErrorContainer: Color(0xFFFFDAD6),
    background: Color(0xFF031427),
    onBackground: Color(0xFFD3E4FE),
    surface: Color(0xFF031427),
    surfaceDim: Color(0xFF031427),
    surfaceBright: Color(0xFF2A3A4F),
    surfaceContainerLowest: Color(0xFF000F21),
    surfaceContainerLow: Color(0xFF0B1C30),
    surfaceContainer: Color(0xFF102034),
    surfaceContainerHigh: Color(0xFF1B2B3F),
    surfaceContainerHighest: Color(0xFF26364A),
    onSurface: Color(0xFFD3E4FE),
    surfaceVariant: Color(0xFF404850),
    onSurfaceVariant: Color(0xFFBFC7D1),
    outline: Color(0xFF8A919B),
    outlineVariant: Color(0xFF404850),
    inverseSurface: Color(0xFFD3E4FE),
    inverseOnSurface: Color(0xFF213145),
    inversePrimary: Color(0xFF006399),
  );

  @override
  TideFoldColors copyWith({
    Color? oceanBlue,
    Color? brightCoral,
    Color? iceBlue,
    Color? charcoal,
    Color? success,
    Color? warning,
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondary,
    Color? onSecondary,
    Color? secondaryContainer,
    Color? onSecondaryContainer,
    Color? tertiary,
    Color? onTertiary,
    Color? tertiaryContainer,
    Color? onTertiaryContainer,
    Color? error,
    Color? onError,
    Color? errorContainer,
    Color? onErrorContainer,
    Color? background,
    Color? onBackground,
    Color? surface,
    Color? surfaceDim,
    Color? surfaceBright,
    Color? surfaceContainerLowest,
    Color? surfaceContainerLow,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? surfaceContainerHighest,
    Color? onSurface,
    Color? surfaceVariant,
    Color? onSurfaceVariant,
    Color? outline,
    Color? outlineVariant,
    Color? inverseSurface,
    Color? inverseOnSurface,
    Color? inversePrimary,
  }) {
    return TideFoldColors(
      oceanBlue: oceanBlue ?? this.oceanBlue,
      brightCoral: brightCoral ?? this.brightCoral,
      iceBlue: iceBlue ?? this.iceBlue,
      charcoal: charcoal ?? this.charcoal,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      secondaryContainer: secondaryContainer ?? this.secondaryContainer,
      onSecondaryContainer: onSecondaryContainer ?? this.onSecondaryContainer,
      tertiary: tertiary ?? this.tertiary,
      onTertiary: onTertiary ?? this.onTertiary,
      tertiaryContainer: tertiaryContainer ?? this.tertiaryContainer,
      onTertiaryContainer: onTertiaryContainer ?? this.onTertiaryContainer,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      errorContainer: errorContainer ?? this.errorContainer,
      onErrorContainer: onErrorContainer ?? this.onErrorContainer,
      background: background ?? this.background,
      onBackground: onBackground ?? this.onBackground,
      surface: surface ?? this.surface,
      surfaceDim: surfaceDim ?? this.surfaceDim,
      surfaceBright: surfaceBright ?? this.surfaceBright,
      surfaceContainerLowest:
          surfaceContainerLowest ?? this.surfaceContainerLowest,
      surfaceContainerLow: surfaceContainerLow ?? this.surfaceContainerLow,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
      surfaceContainerHighest:
          surfaceContainerHighest ?? this.surfaceContainerHighest,
      onSurface: onSurface ?? this.onSurface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      outline: outline ?? this.outline,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      inverseSurface: inverseSurface ?? this.inverseSurface,
      inverseOnSurface: inverseOnSurface ?? this.inverseOnSurface,
      inversePrimary: inversePrimary ?? this.inversePrimary,
    );
  }

  @override
  TideFoldColors lerp(TideFoldColors? other, double t) {
    if (other is! TideFoldColors) return this;
    return TideFoldColors(
      oceanBlue: Color.lerp(oceanBlue, other.oceanBlue, t)!,
      brightCoral: Color.lerp(brightCoral, other.brightCoral, t)!,
      iceBlue: Color.lerp(iceBlue, other.iceBlue, t)!,
      charcoal: Color.lerp(charcoal, other.charcoal, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer:
          Color.lerp(primaryContainer, other.primaryContainer, t)!,
      onPrimaryContainer:
          Color.lerp(onPrimaryContainer, other.onPrimaryContainer, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      secondaryContainer:
          Color.lerp(secondaryContainer, other.secondaryContainer, t)!,
      onSecondaryContainer:
          Color.lerp(onSecondaryContainer, other.onSecondaryContainer, t)!,
      tertiary: Color.lerp(tertiary, other.tertiary, t)!,
      onTertiary: Color.lerp(onTertiary, other.onTertiary, t)!,
      tertiaryContainer:
          Color.lerp(tertiaryContainer, other.tertiaryContainer, t)!,
      onTertiaryContainer:
          Color.lerp(onTertiaryContainer, other.onTertiaryContainer, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      errorContainer: Color.lerp(errorContainer, other.errorContainer, t)!,
      onErrorContainer:
          Color.lerp(onErrorContainer, other.onErrorContainer, t)!,
      background: Color.lerp(background, other.background, t)!,
      onBackground: Color.lerp(onBackground, other.onBackground, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceDim: Color.lerp(surfaceDim, other.surfaceDim, t)!,
      surfaceBright: Color.lerp(surfaceBright, other.surfaceBright, t)!,
      surfaceContainerLowest: Color.lerp(
        surfaceContainerLowest,
        other.surfaceContainerLowest,
        t,
      )!,
      surfaceContainerLow:
          Color.lerp(surfaceContainerLow, other.surfaceContainerLow, t)!,
      surfaceContainer:
          Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
      surfaceContainerHigh:
          Color.lerp(surfaceContainerHigh, other.surfaceContainerHigh, t)!,
      surfaceContainerHighest: Color.lerp(
        surfaceContainerHighest,
        other.surfaceContainerHighest,
        t,
      )!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      onSurfaceVariant:
          Color.lerp(onSurfaceVariant, other.onSurfaceVariant, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t)!,
      inverseSurface: Color.lerp(inverseSurface, other.inverseSurface, t)!,
      inverseOnSurface:
          Color.lerp(inverseOnSurface, other.inverseOnSurface, t)!,
      inversePrimary: Color.lerp(inversePrimary, other.inversePrimary, t)!,
    );
  }
}

extension TideFoldContextX on BuildContext {
  TideFoldColors get tfColors =>
      Theme.of(this).extension<TideFoldColors>() ?? TideFoldColors.light;

  TextTheme get tfText => Theme.of(this).textTheme;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

class TideFoldTypography {
  static TextStyle display(
    BuildContext context, {
    double size = 28,
    Color? color,
  }) {
    return GoogleFonts.alata(
      fontSize: size,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.35,
      color: color ?? context.tfColors.onSurface,
    );
  }

  static TextStyle mono(
    BuildContext context, {
    double size = 14,
    FontWeight weight = FontWeight.w600,
    Color? color,
  }) {
    return GoogleFonts.sourceCodePro(
      fontSize: size,
      fontWeight: weight,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: color ?? context.tfColors.onSurface,
    );
  }
}

class TideFoldTheme {
  static ThemeData light() => _build(Brightness.light, TideFoldColors.light);
  static ThemeData dark() => _build(Brightness.dark, TideFoldColors.dark);

  static ThemeData _build(Brightness brightness, TideFoldColors c) {
    final baseScheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.primaryContainer,
      onPrimaryContainer: c.onPrimaryContainer,
      secondary: c.secondary,
      onSecondary: c.onSecondary,
      secondaryContainer: c.secondaryContainer,
      onSecondaryContainer: c.onSecondaryContainer,
      tertiary: c.tertiary,
      onTertiary: c.onTertiary,
      tertiaryContainer: c.tertiaryContainer,
      onTertiaryContainer: c.onTertiaryContainer,
      error: c.error,
      onError: c.onError,
      errorContainer: c.errorContainer,
      onErrorContainer: c.onErrorContainer,
      surface: c.surface,
      onSurface: c.onSurface,
      surfaceContainerLowest: c.surfaceContainerLowest,
      surfaceContainerLow: c.surfaceContainerLow,
      surfaceContainer: c.surfaceContainer,
      surfaceContainerHigh: c.surfaceContainerHigh,
      surfaceContainerHighest: c.surfaceContainerHighest,
      onSurfaceVariant: c.onSurfaceVariant,
      outline: c.outline,
      outlineVariant: c.outlineVariant,
      inverseSurface: c.inverseSurface,
      onInverseSurface: c.inverseOnSurface,
      inversePrimary: c.inversePrimary,
    );

    final textTheme = TextTheme(
      displayLarge: GoogleFonts.alata(
        fontSize: 40,
        height: 1.15,
        letterSpacing: -0.75,
        color: c.onSurface,
      ),
      displayMedium: GoogleFonts.alata(
        fontSize: 32,
        height: 1.2,
        letterSpacing: -0.5,
        color: c.onSurface,
      ),
      displaySmall: GoogleFonts.alata(
        fontSize: 28,
        height: 1.22,
        letterSpacing: -0.35,
        color: c.onSurface,
      ),
      headlineLarge: GoogleFonts.alata(
        fontSize: 28,
        height: 1.25,
        letterSpacing: -0.3,
        color: c.onSurface,
      ),
      headlineMedium: GoogleFonts.alata(
        fontSize: 22,
        height: 1.3,
        letterSpacing: -0.2,
        color: c.onSurface,
      ),
      headlineSmall: GoogleFonts.alata(
        fontSize: 19,
        height: 1.3,
        color: c.onSurface,
      ),
      titleLarge: GoogleFonts.instrumentSans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: c.onSurface,
      ),
      titleMedium: GoogleFonts.instrumentSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: c.onSurface,
      ),
      titleSmall: GoogleFonts.instrumentSans(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: c.onSurface,
      ),
      bodyLarge: GoogleFonts.instrumentSans(
        fontSize: 15.5,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: c.onSurface,
      ),
      bodyMedium: GoogleFonts.instrumentSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: c.onSurface,
      ),
      bodySmall: GoogleFonts.instrumentSans(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: c.onSurfaceVariant,
      ),
      labelLarge: GoogleFonts.instrumentSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: c.onSurface,
      ),
      labelMedium: GoogleFonts.instrumentSans(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
        color: c.onSurfaceVariant,
      ),
      labelSmall: GoogleFonts.instrumentSans(
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        color: c.onSurfaceVariant,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: c.surface,
      textTheme: textTheme,
      extensions: [c],
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        foregroundColor: c.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.alata(
          fontSize: 20,
          color: c.onSurface,
        ),
        shape: Border(
          bottom: BorderSide(color: c.outlineVariant.withValues(alpha: 0.45)),
        ),
      ),
      cardTheme: CardThemeData(
        color: c.surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: c.outlineVariant.withValues(alpha: 0.45)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.outlineVariant.withValues(alpha: 0.7)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.outlineVariant.withValues(alpha: 0.7)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.oceanBlue, width: 1.8),
        ),
        labelStyle: TextStyle(color: c.onSurfaceVariant, fontSize: 13.5),
        hintStyle: TextStyle(color: c.outline, fontSize: 13.5),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: GoogleFonts.instrumentSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.primary,
          side: BorderSide(color: c.outlineVariant),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          textStyle: GoogleFonts.instrumentSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        backgroundColor: c.surfaceContainerLow,
        selectedColor: c.oceanBlue,
        side: BorderSide(color: c.outlineVariant.withValues(alpha: 0.6)),
        labelStyle: GoogleFonts.instrumentSans(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: c.outlineVariant.withValues(alpha: 0.45),
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.inverseSurface,
        contentTextStyle: TextStyle(color: c.inverseOnSurface, fontSize: 13.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
