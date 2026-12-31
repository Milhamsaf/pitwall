import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/user_preferences_service.dart';

class AppColors {
  // Core Deep Navy Palette (Default Midnight Navy)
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

/// Palet dinamis untuk 3 mode tema PitWall:
/// 1. Midnight Navy (default)
/// 2. AMOLED Black (#000000)
/// 3. Light Paddock (terang dengan kontras gelap)
class PitWallPalette extends ThemeExtension<PitWallPalette> {
  final Color background;
  final Color surfaceLow;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceHighest;
  final Color border;
  final Color outline;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final bool isLight;

  const PitWallPalette({
    required this.background,
    required this.surfaceLow,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceHighest,
    required this.border,
    required this.outline,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.isLight,
  });

  static const PitWallPalette midnightNavy = PitWallPalette(
    background: AppColors.background,
    surfaceLow: AppColors.surfaceLow,
    surface: AppColors.surface,
    surfaceElevated: AppColors.surfaceElevated,
    surfaceHighest: AppColors.surfaceHighest,
    border: AppColors.border,
    outline: AppColors.outline,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textMuted: AppColors.textMuted,
    isLight: false,
  );

  static const PitWallPalette amoledBlack = PitWallPalette(
    background: Color(0xFF000000),
    surfaceLow: Color(0xFF080A0F),
    surface: Color(0xFF0E1117),
    surfaceElevated: Color(0xFF161B22),
    surfaceHighest: Color(0xFF21262D),
    border: Color(0xFF22272E),
    outline: Color(0xFF373E47),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF9BA3B0),
    textMuted: Color(0xFF6E7681),
    isLight: false,
  );

  static const PitWallPalette lightPaddock = PitWallPalette(
    background: Color(0xFFF3F6FB),
    surfaceLow: Color(0xFFE8EEF7),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFE3EAF4),
    surfaceHighest: Color(0xFFD5DFEE),
    border: Color(0xFFCBD5E1),
    outline: Color(0xFF94A3B8),
    textPrimary: Color(0xFF0B1324),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    isLight: true,
  );

  static PitWallPalette of(BuildContext context) {
    return Theme.of(context).extension<PitWallPalette>() ?? midnightNavy;
  }

  @override
  PitWallPalette copyWith({
    Color? background,
    Color? surfaceLow,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceHighest,
    Color? border,
    Color? outline,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    bool? isLight,
  }) {
    return PitWallPalette(
      background: background ?? this.background,
      surfaceLow: surfaceLow ?? this.surfaceLow,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceHighest: surfaceHighest ?? this.surfaceHighest,
      border: border ?? this.border,
      outline: outline ?? this.outline,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      isLight: isLight ?? this.isLight,
    );
  }

  @override
  PitWallPalette lerp(ThemeExtension<PitWallPalette>? other, double t) {
    if (other is! PitWallPalette) return this;
    return PitWallPalette(
      background: Color.lerp(background, other.background, t)!,
      surfaceLow: Color.lerp(surfaceLow, other.surfaceLow, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceHighest: Color.lerp(surfaceHighest, other.surfaceHighest, t)!,
      border: Color.lerp(border, other.border, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      isLight: t < 0.5 ? isLight : other.isLight,
    );
  }
}

class AppTextStyles {
  static String get _activeFont =>
      UserPreferencesService.instance.current.fontFamily;

  static TextStyle headlineSm({Color color = AppColors.textPrimary}) =>
      UserPreferencesService.textStyleFor(
        _activeFont,
        color: color,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        height: 22 / 18,
      );

  static TextStyle titleMd({Color color = AppColors.textPrimary}) =>
      UserPreferencesService.textStyleFor(
        _activeFont,
        color: color,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        height: 22 / 16,
      );

  static TextStyle titleSm({Color color = AppColors.textPrimary}) =>
      UserPreferencesService.textStyleFor(
        _activeFont,
        color: color,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
        height: 20 / 14,
      );

  static TextStyle bodyMd({Color color = AppColors.textPrimary}) =>
      UserPreferencesService.textStyleFor(
        _activeFont,
        color: color,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.1,
        height: 21 / 14,
      );

  static TextStyle bodySm({Color color = AppColors.textSecondary}) =>
      UserPreferencesService.textStyleFor(
        _activeFont,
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
      UserPreferencesService.textStyleFor(
        _activeFont,
        color: color,
        fontSize: 12,
        fontWeight: fontWeight,
        letterSpacing: 0.35,
        height: 16 / 12,
      );

  static TextStyle labelSm({
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w600,
  }) =>
      UserPreferencesService.textStyleFor(
        _activeFont,
        color: color,
        fontSize: 11,
        fontWeight: fontWeight,
        letterSpacing: 0.4,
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

  static ThemeData get darkTheme => themeFor('midnight_navy');

  static PitWallPalette paletteFor(String appearanceKey) {
    switch (appearanceKey) {
      case 'amoled_black':
        return PitWallPalette.amoledBlack;
      case 'light_paddock':
        return PitWallPalette.lightPaddock;
      default:
        return PitWallPalette.midnightNavy;
    }
  }

  static ThemeData themeFor(
    String appearanceKey, {
    String fontFamily = 'inter',
  }) {
    final palette = paletteFor(appearanceKey);
    final isLight = palette.isLight;
    final baseTheme = isLight ? ThemeData.light() : ThemeData.dark();

    final baseTextTheme = UserPreferencesService.textThemeFor(
      fontFamily,
      baseTheme.textTheme,
    ).apply(
      bodyColor: palette.textPrimary,
      displayColor: palette.textPrimary,
    );

    final textTheme = baseTextTheme.copyWith(
      displayLarge: UserPreferencesService.textStyleFor(
        fontFamily,
        color: palette.textPrimary,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
      headlineLarge: UserPreferencesService.textStyleFor(
        fontFamily,
        color: palette.textPrimary,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      ),
      headlineMedium: UserPreferencesService.textStyleFor(
        fontFamily,
        color: palette.textPrimary,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
      headlineSmall: AppTextStyles.headlineSm(color: palette.textPrimary),
      titleLarge: UserPreferencesService.textStyleFor(
        fontFamily,
        color: palette.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.25,
      ),
      titleMedium: AppTextStyles.titleMd(color: palette.textPrimary),
      titleSmall: AppTextStyles.titleSm(color: palette.textPrimary),
      bodyMedium: AppTextStyles.bodyMd(color: palette.textPrimary),
      bodySmall: AppTextStyles.bodySm(color: palette.textSecondary),
      labelMedium: AppTextStyles.labelMd(color: palette.textPrimary),
      labelSmall: AppTextStyles.labelSm(color: palette.textPrimary),
    );

    final colorScheme = isLight
        ? ColorScheme.light(
            primary: AppColors.f1Red,
            onPrimary: AppColors.onF1Red,
            secondary: AppColors.motoGpOrange,
            onSecondary: Colors.white,
            surface: palette.surface,
            onSurface: palette.textPrimary,
            surfaceContainerLowest: palette.background,
            surfaceContainerLow: palette.surfaceLow,
            surfaceContainer: palette.surface,
            surfaceContainerHigh: palette.surfaceElevated,
            surfaceContainerHighest: palette.surfaceHighest,
            outline: palette.outline,
            outlineVariant: palette.border,
            error: AppColors.error,
          )
        : ColorScheme.dark(
            primary: AppColors.f1Red,
            onPrimary: AppColors.onF1Red,
            secondary: AppColors.motoGpOrange,
            onSecondary: AppColors.onMotoGpOrange,
            surface: palette.surface,
            onSurface: palette.textPrimary,
            surfaceContainerLowest: palette.background,
            surfaceContainerLow: palette.surfaceLow,
            surfaceContainer: palette.surface,
            surfaceContainerHigh: palette.surfaceElevated,
            surfaceContainerHighest: palette.surfaceHighest,
            outline: palette.outline,
            outlineVariant: palette.border,
            error: AppColors.error,
          );

    return ThemeData(
      useMaterial3: true,
      brightness: isLight ? Brightness.light : Brightness.dark,
      scaffoldBackgroundColor: palette.background,
      textTheme: textTheme,
      colorScheme: colorScheme,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: UserPreferencesService.textStyleFor(
          fontFamily,
          color: palette.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.border, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
        space: 1,
      ),
      dividerColor: palette.border,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.surfaceElevated,
        contentTextStyle: AppTextStyles.bodySm(color: palette.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: palette.outline),
        ),
      ),
    );
  }
}
