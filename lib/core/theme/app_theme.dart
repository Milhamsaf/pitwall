import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Core Deep Navy Palette (Stitch Reference)
  static const Color background = Color(0xFF050B18);
  static const Color surfaceLow = Color(0xFF0A1222);
  static const Color surface = Color(0xFF0F1A2E);
  static const Color surfaceElevated = Color(0xFF16233B);
  static const Color surfaceHighest = Color(0xFF1E2D4A);

  static const Color border = Color(0xFF1E2D4A);
  static const Color outline = Color(0xFF384765);

  // Brand & Series Accents
  static const Color primary = Color(0xFF1D63FF);
  static const Color primaryContainer = Color(0xFF00297B);
  static const Color onPrimaryContainer = Color(0xFFDCE1FF);

  static const Color f1Red = Color(0xFFE10600);
  static const Color onF1Red = Color(0xFFFFFFFF);
  static const Color f1RedContainer = Color(0xFF410100);
  static const Color onF1RedContainer = Color(0xFFFFDAD4);

  static const Color motoGpOrange = Color(0xFFFF6B00);
  static const Color onMotoGpOrange = Color(0xFF050B18);
  static const Color motoGpOrangeContainer = Color(0xFF561F00);
  static const Color onMotoGpOrangeContainer = Color(0xFFFFDBCC);

  // Semantic & Highlights
  static const Color metallicGold = Color(0xFFF59E0B);
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFFF5449);

  // Typography
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);
}

class AppTextStyles {
  static TextStyle headlineSm({Color color = AppColors.textPrimary}) =>
      GoogleFonts.rajdhani(
        color: color,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        height: 22 / 18,
      );

  static TextStyle titleMd({Color color = AppColors.textPrimary}) =>
      GoogleFonts.rajdhani(
        color: color,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        height: 22 / 16,
      );

  static TextStyle titleSm({Color color = AppColors.textPrimary}) =>
      GoogleFonts.rajdhani(
        color: color,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
        height: 20 / 14,
      );

  static TextStyle bodyMd({Color color = AppColors.textPrimary}) =>
      GoogleFonts.inter(
        color: color,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.1,
        height: 21 / 14,
      );

  static TextStyle bodySm({Color color = AppColors.textSecondary}) =>
      GoogleFonts.inter(
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
        height: 17 / 12,
      );

  static TextStyle labelMd({
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w600,
  }) =>
      GoogleFonts.inter(
        color: color,
        fontSize: 12,
        fontWeight: fontWeight,
        letterSpacing: 0.4,
        height: 16 / 12,
      );

  static TextStyle labelSm({
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w600,
  }) =>
      GoogleFonts.inter(
        color: color,
        fontSize: 11,
        fontWeight: fontWeight,
        letterSpacing: 0.5,
        height: 14 / 11,
      );

  static TextStyle telemetryMd({Color color = AppColors.textPrimary}) =>
      GoogleFonts.fragmentMono(
        color: color,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        height: 18 / 13,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle telemetrySm({Color color = AppColors.textSecondary}) =>
      GoogleFonts.fragmentMono(
        color: color,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.25,
        height: 14 / 11,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}

class AppTheme {
  static const double maxContentWidth = 560;

  static ThemeData get darkTheme {
    final baseTextTheme = ThemeData.dark().textTheme.apply(
          fontFamily: GoogleFonts.inter().fontFamily,
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        );

    final textTheme = baseTextTheme.copyWith(
      displayLarge: GoogleFonts.rajdhani(
        color: AppColors.textPrimary,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
      headlineLarge: GoogleFonts.rajdhani(
        color: AppColors.textPrimary,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
      ),
      headlineMedium: GoogleFonts.rajdhani(
        color: AppColors.textPrimary,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
      headlineSmall: AppTextStyles.headlineSm(),
      titleLarge: GoogleFonts.rajdhani(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
      titleMedium: AppTextStyles.titleMd(),
      titleSmall: AppTextStyles.titleSm(),
      bodyMedium: AppTextStyles.bodyMd(),
      bodySmall: AppTextStyles.bodySm(),
      labelMedium: AppTextStyles.labelMd(),
      labelSmall: AppTextStyles.labelSm(),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: textTheme,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.f1Red,
        onPrimary: AppColors.onF1Red,
        secondary: AppColors.motoGpOrange,
        onSecondary: AppColors.onMotoGpOrange,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        surfaceContainerLowest: AppColors.background,
        surfaceContainerLow: AppColors.surfaceLow,
        surfaceContainer: AppColors.surface,
        surfaceContainerHigh: AppColors.surfaceElevated,
        surfaceContainerHighest: AppColors.surfaceHighest,
        outline: AppColors.outline,
        outlineVariant: AppColors.border,
        error: AppColors.error,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.rajdhani(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      dividerColor: AppColors.border,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceElevated,
        contentTextStyle: AppTextStyles.bodySm(color: AppColors.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.outline),
        ),
      ),
    );
  }
}
