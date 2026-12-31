import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/user_preferences_service.dart';

class AppColors {
  // Core Matte Dark Motorsport Palette (static const for const-safe fallbacks)
  static const Color background = Color(0xFF070A10);
  static const Color surfaceLow = Color(0xFF0A0F1A);
  static const Color surface = Color(0xFF0D111A);
  static const Color surfaceElevated = Color(0xFF141B29);
  static const Color surfaceHighest = Color(0xFF1E273A);

  static const Color border = Color(0xFF1E273A);
  static const Color outline = Color(0xFF334155);

  // Brand & Series Accents
  static const Color primary = Color(0xFF1D63FF);
  static const Color primaryContainer = Color(0xFF00297B);
  static const Color onPrimaryContainer = Color(0xFFDCE1FF);

  static const Color f1Red = Color(0xFFE10600);
  static const Color onF1Red = Color(0xFFFFFFFF);
  static const Color f1RedContainer = Color(0xFF410100);
  static const Color onF1RedContainer = Color(0xFFFFDAD4);

  static const Color motoGpOrange = Color(0xFFFF6B00);
  static const Color onMotoGpOrange = Color(0xFFFFFFFF);
  static const Color motoGpOrangeContainer = Color(0xFF561F00);
  static const Color onMotoGpOrangeContainer = Color(0xFFFFDBCC);

  // Semantic & Highlights
  static const Color metallicGold = Color(0xFFF59E0B);
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFFF5449);

  // Typography
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);
}

/// Palet adaptif PitWall untuk Light Mode & Dark Mode (mendukung System/Light/Dark).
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

  /// Warna AppBar / Sticky Header: putih bersih (#FFFFFF) saat Light Mode, gelap saat Dark Mode.
  Color get appBarBackground =>
      isLight ? const Color(0xFFFFFFFF) : background;

  /// Warna link/aksi halus yang tetap tajam di Light Mode maupun Dark Mode.
  Color get linkAccent =>
      isLight ? AppColors.f1Red : AppColors.onPrimaryContainer;

  /// Shadow sangat tipis untuk mengangkat kartu putih di atas latar #F4F6FA saat Light Mode.
  List<BoxShadow>? get cardShadow => isLight
      ? [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.045),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ]
      : null;

  /// Dark Mode matte motorsport (#070A10 / #0D111A / #F8FAFC / #94A3B8).
  static const PitWallPalette midnightNavy = PitWallPalette(
    background: Color(0xFF070A10),
    surfaceLow: Color(0xFF0A0F1A),
    surface: Color(0xFF0D111A),
    surfaceElevated: Color(0xFF141B29),
    surfaceHighest: Color(0xFF1E273A),
    border: Color(0xFF1E273A),
    outline: Color(0xFF334155),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    textMuted: Color(0xFF64748B),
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
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF9BA3B0),
    textMuted: Color(0xFF6E7681),
    isLight: false,
  );

  /// Light Mode bersih & kontras tinggi (#F4F6FA / #FFFFFF / #EDF1F7 / #E2E8F0 / #0F172A).
  static const PitWallPalette lightPaddock = PitWallPalette(
    background: Color(0xFFF4F6FA),
    surfaceLow: Color(0xFFEDF1F7),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFEDF1F7),
    surfaceHighest: Color(0xFFE2E8F0),
    border: Color(0xFFE2E8F0),
    outline: Color(0xFFCBD5E1),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    isLight: true,
  );

  static PitWallPalette of(BuildContext context) {
    final ext = Theme.of(context).extension<PitWallPalette>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.light
        ? lightPaddock
        : midnightNavy;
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

  static ThemeData get darkTheme => darkThemeFor();

  /// Normalisasi nilai tema tersimpan ke 3 mode resmi: `'system'`, `'light'`, `'dark'`.
  static String normalizeAppearance(String raw) {
    final lower = raw.trim().toLowerCase();
    if (lower == 'light' || lower == 'light_paddock') return 'light';
    if (lower == 'dark' ||
        lower == 'midnight_navy' ||
        lower == 'amoled_black') {
      return 'dark';
    }
    return 'system';
  }

  /// Konversi key tema ke `ThemeMode` Flutter.
  static ThemeMode themeModeFor(String appearanceKey) {
    switch (normalizeAppearance(appearanceKey)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static PitWallPalette paletteFor(String appearanceKey) {
    switch (normalizeAppearance(appearanceKey)) {
      case 'light':
        return PitWallPalette.lightPaddock;
      default:
        return PitWallPalette.midnightNavy;
    }
  }

  static ThemeData lightTheme({String fontFamily = 'inter'}) =>
      themeFor('light', fontFamily: fontFamily);

  static ThemeData darkThemeFor({String fontFamily = 'inter'}) =>
      themeFor('dark', fontFamily: fontFamily);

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
          );

    return ThemeData(
      useMaterial3: true,
      brightness: isLight ? Brightness.light : Brightness.dark,
      scaffoldBackgroundColor: palette.background,
      textTheme: textTheme,
      colorScheme: colorScheme,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.appBarBackground,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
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
        elevation: isLight ? 0.5 : 0,
        shadowColor: const Color(0xFF0F172A).withValues(alpha: 0.06),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.border, width: 1),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surfaceLow,
        hintStyle: AppTextStyles.bodySm(color: palette.textMuted),
        labelStyle: AppTextStyles.bodySm(color: palette.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.f1Red, width: 1.4),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
        space: 1,
      ),
      dividerColor: palette.border,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isLight
            ? const Color(0xFF0F172A)
            : palette.surfaceElevated,
        contentTextStyle: AppTextStyles.bodySm(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isLight ? const Color(0xFF1E293B) : palette.outline,
          ),
        ),
      ),
    );
  }
}
