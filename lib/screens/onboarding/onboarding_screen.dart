import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../data/circuit_catalog.dart';
import '../../data/motorsport_profiles.dart';
import '../../data/team_catalog.dart';
import '../../l10n/app_strings.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/user_preferences_service.dart';
import '../../widgets/circuit_image_card.dart';
import '../../widgets/driver_portrait.dart';
import '../../widgets/pitwall_logo.dart';
import '../auth/login_screen.dart';
import '../main_shell.dart';

class OnboardingScreen extends StatefulWidget {
  final bool isReplay;

  const OnboardingScreen({
    super.key,
    this.isReplay = false,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  static const _bgMatte = Color(0xFF060910);

  final PageController _pageController = PageController();
  late final AnimationController _entranceController;
  int _currentPage = 0;
  late String _selectedSeries;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedSeries = _normalizeSeries(
      UserPreferencesService.instance.current.defaultSeries,
    );
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..forward();
  }

  String _normalizeSeries(String raw) {
    final lower = raw.trim().toLowerCase();
    if (lower == 'motogp') return 'MotoGP';
    if (lower == 'both' || lower == 'all' || lower.contains('both')) {
      return 'Both';
    }
    return 'Formula 1';
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('has_seen_onboarding', true);
    } catch (_) {}

    final uid = FirebaseBootstrap.isInitialized
        ? AuthService.instance.currentUser?.uid
        : null;
    try {
      await UserPreferencesService.instance.update(
        uid: uid,
        defaultSeries: _selectedSeries,
      );
    } catch (_) {
      // Tetap lanjut meski sinkronisasi cloud sedang offline (sudah tersimpan lokal)
    }

    if (!mounted) return;
    if (widget.isReplay) {
      Navigator.of(context).pop();
      return;
    }

    final isLoggedIn = FirebaseBootstrap.isInitialized &&
        AuthService.instance.currentUser != null;
    final target = isLoggedIn ? const MainShell() : const LoginScreen();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        opaque: true,
        barrierColor: _bgMatte,
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, _, _) => target,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  Color get _primaryGlowColor {
    if (_currentPage == 0) return AppColors.f1Red;
    if (_currentPage == 1) return AppColors.f1Red;
    if (_selectedSeries == 'MotoGP') return AppColors.motoGpOrange;
    return AppColors.f1Red;
  }

  Color get _secondaryGlowColor {
    if (_currentPage == 0) return AppColors.motoGpOrange;
    if (_currentPage == 1) return const Color(0xFFA855F7); // Telemetry purple
    if (_selectedSeries == 'Formula 1') return const Color(0xFFFF3B1F);
    return AppColors.motoGpOrange;
  }

  Color get _activeAccent {
    if (_currentPage == 2 && _selectedSeries == 'MotoGP') {
      return AppColors.motoGpOrange;
    }
    return AppColors.f1Red;
  }

  List<Color> get _ctaGradientColors {
    if (_currentPage == 2 && _selectedSeries == 'MotoGP') {
      return const [Color(0xFFFF5500), Color(0xFFFF8800)];
    }
    if (_currentPage == 2 && _selectedSeries == 'Both') {
      return const [AppColors.f1Red, AppColors.motoGpOrange];
    }
    return const [Color(0xFFE10600), Color(0xFFFF3B1F)];
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == 2;

    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final strings = AppStrings.of(prefs.language);

        return Scaffold(
          backgroundColor: _bgMatte,
          body: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Subtle Telemetry Grid Background
              const IgnorePointer(
                child: CustomPaint(
                  painter: _OnboardingTelemetryGridPainter(),
                ),
              ),

              // 2. Dynamic Radial Ambient Glow (shifts smoothly per slide & series)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0.0, -0.45),
                        radius: 0.95,
                        colors: [
                          _primaryGlowColor.withValues(alpha: 0.16),
                          _secondaryGlowColor.withValues(alpha: 0.08),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.42, 1.0],
                      ),
                    ),
                  ),
                ),
              ),

              // 3. Main Responsive Column
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      children: [
                        // Clean Top Bar: PitWall Logo + Skip Pill
                        _StaggerReveal(
                          controller: _entranceController,
                          begin: 0.0,
                          end: 0.45,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 14, 16, 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const PitWallLogo(
                                  iconSize: 22,
                                  fontSize: 18,
                                  textColor: Colors.white,
                                ),
                                if (!isLast)
                                  TextButton(
                                    onPressed:
                                        _isSubmitting ? null : _finishOnboarding,
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 6,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        side: BorderSide(
                                          color: Colors.white
                                              .withValues(alpha: 0.08),
                                        ),
                                      ),
                                      backgroundColor:
                                          Colors.white.withValues(alpha: 0.03),
                                    ),
                                    child: Text(
                                      strings.onboardingSkip,
                                      style: AppTextStyles.labelSm(
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  )
                                else
                                  const SizedBox(height: 30, width: 48),
                              ],
                            ),
                          ),
                        ),

                        // 3-Slide Balanced PageView
                        Expanded(
                          child: PageView(
                            controller: _pageController,
                            onPageChanged: (i) =>
                                setState(() => _currentPage = i),
                            children: [
                              _buildSlide1Welcome(strings),
                              _buildSlide2RaceCenter(strings),
                              _buildSlide3QuickSetup(strings),
                            ],
                          ),
                        ),

                        // Soft Gradient Pinned Bottom Bar: Racing Pill Dots + Gradient CTA
                        _StaggerReveal(
                          controller: _entranceController,
                          begin: 0.35,
                          end: 0.95,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  _bgMatte.withValues(alpha: 0.0),
                                  _bgMatte.withValues(alpha: 0.92),
                                  _bgMatte,
                                ],
                                stops: const [0.0, 0.32, 1.0],
                              ),
                            ),
                            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Racing Pill Page Indicator
                                Row(
                                  children: List.generate(3, (i) {
                                    final active = i == _currentPage;
                                    return AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 260),
                                      curve: Curves.easeOutCubic,
                                      margin: const EdgeInsets.only(right: 6),
                                      width: active ? 26 : 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: active
                                            ? _activeAccent
                                            : Colors.white
                                                .withValues(alpha: 0.16),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        boxShadow: active
                                            ? [
                                                BoxShadow(
                                                  color: _activeAccent
                                                      .withValues(alpha: 0.5),
                                                  blurRadius: 8,
                                                ),
                                              ]
                                            : null,
                                      ),
                                    );
                                  }),
                                ),

                                // Motorsport Gradient CTA Button with Soft Glow Shadow
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 280),
                                  height: 46,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    gradient: LinearGradient(
                                      colors: _ctaGradientColors,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _ctaGradientColors.first
                                            .withValues(alpha: 0.38),
                                        blurRadius: 18,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    borderRadius: BorderRadius.circular(999),
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: _isSubmitting ? null : _nextPage,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 24,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (_isSubmitting)
                                              const SizedBox(
                                                width: 16,
                                                height: 16,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: Colors.white,
                                                ),
                                              )
                                            else
                                              Icon(
                                                isLast
                                                    ? Icons.flag_rounded
                                                    : Icons
                                                        .arrow_forward_rounded,
                                                size: 18,
                                                color: Colors.white,
                                              ),
                                            const SizedBox(width: 8),
                                            Text(
                                              isLast
                                                  ? strings.onboardingGetStarted
                                                  : strings.onboardingNext,
                                              style: AppTextStyles.labelMd(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w700,
                                              ).copyWith(fontSize: 14),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Helper pembungkus vertikal yang menyeimbangkan konten di tengah layar
  /// sekaligus aman di-scroll pada layar kecil tanpa overflow.
  Widget _buildCenteredSlide({
    required EdgeInsets padding,
    required Widget child,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final minH = (constraints.maxHeight - padding.vertical).clamp(
          0.0,
          double.infinity,
        );
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minH),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [child],
            ),
          ),
        );
      },
    );
  }

  // ==================== SLIDE 1: WELCOME TO PITWALL ====================

  Widget _buildSlide1Welcome(AppStrings strings) {
    final isId = strings.isId;
    final stars = [
      (
        name: 'Max Verstappen',
        isF1: true,
        accent: const Color(0xFF3671C6),
        size: 46.0,
      ),
      (
        name: 'Lewis Hamilton',
        isF1: true,
        accent: AppColors.f1Red,
        size: 54.0,
      ),
      (
        name: 'Marc Márquez',
        isF1: false,
        accent: const Color(0xFFFF6B00),
        size: 64.0,
      ),
      (
        name: 'Charles Leclerc',
        isF1: true,
        accent: AppColors.f1Red,
        size: 54.0,
      ),
      (
        name: 'Francesco Bagnaia',
        isF1: false,
        accent: const Color(0xFFCC0000),
        size: 46.0,
      ),
    ];

    return _buildCenteredSlide(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Column(
        children: [
          // Dark Glass Hero Card + Soft Spotlight Behind Logo
          _StaggerReveal(
            controller: _entranceController,
            begin: 0.12,
            end: 0.65,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(1.2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.f1Red.withValues(alpha: 0.42),
                    Colors.white.withValues(alpha: 0.08),
                    AppColors.motoGpOrange.withValues(alpha: 0.30),
                  ],
                ),
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 20),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D1321),
                  borderRadius: BorderRadius.circular(23),
                ),
                child: Column(
                  children: [
                    // Spotlight Glow + PitWall Icon
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppColors.f1Red.withValues(alpha: 0.28),
                                AppColors.motoGpOrange.withValues(alpha: 0.10),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.14),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.f1Red.withValues(alpha: 0.24),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(21),
                            child: Image.asset(
                              'assets/branding/pitwall_icon.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // 5 Slightly Overlapped Driver Avatars (Center Hero Largest)
                    SizedBox(
                      height: 72,
                      width: 246,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          _buildOverlapAvatar(stars[0], left: 0),
                          _buildOverlapAvatar(stars[4], left: 200),
                          _buildOverlapAvatar(stars[1], left: 40),
                          _buildOverlapAvatar(stars[3], left: 152),
                          _buildOverlapAvatar(stars[2], left: 91),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141B2D),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.metallicGold.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        '2026 SEASON READY • F1 & MOTOGP',
                        style: AppTextStyles.telemetrySm(
                          color: AppColors.metallicGold,
                        ).copyWith(fontSize: 10, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          _StaggerReveal(
            controller: _entranceController,
            begin: 0.30,
            end: 0.85,
            child: Column(
              children: [
                Text(
                  'WELCOME TO PITWALL',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.rajdhani(
                    color: AppColors.textPrimary,
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  isId
                      ? 'Pendamping lengkap Formula 1 dan MotoGP dalam satu aplikasi: klasemen, profil pembalap & tim, jadwal sirkuit, hingga berita paddock terbaru.'
                      : 'Your all-in-one Formula 1 and MotoGP companion: standings, driver & team profiles, circuit guides, and breaking paddock news.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMd(color: AppColors.textSecondary)
                      .copyWith(height: 1.55),
                ),
                const SizedBox(height: 18),
                // 3 Compact Feature Highlight Pills
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: const [
                    _FeatureHighlightPill(
                      icon: Icons.flag_rounded,
                      label: '46 Races • F1 & MotoGP',
                      accent: AppColors.f1Red,
                    ),
                    _FeatureHighlightPill(
                      icon: Icons.play_circle_outline_rounded,
                      label: 'Circuit Videos & Lore',
                      accent: AppColors.motoGpOrange,
                    ),
                    _FeatureHighlightPill(
                      icon: Icons.how_to_vote_rounded,
                      label: 'Live Fan Polls & Feed',
                      accent: AppColors.metallicGold,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverlapAvatar(
    ({String name, bool isF1, Color accent, double size}) s, {
    required double left,
  }) {
    final profile = MotorsportProfiles.findDriver(s.name);
    return Positioned(
      left: left,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF0D1321),
          border: Border.all(
            color: s.accent.withValues(alpha: 0.85),
            width: 1.4,
          ),
        ),
        child: DriverPortrait(
          name: s.name,
          code: profile?.code,
          number: profile?.number,
          wikiTitle: profile?.wikiTitle,
          isF1: s.isF1,
          accentColor: s.accent,
          size: s.size,
        ),
      ),
    );
  }

  // ==================== SLIDE 2: LIVE RACE CENTER & INCIDENTS ====================

  Widget _buildSlide2RaceCenter(AppStrings strings) {
    final isId = strings.isId;
    final monza = CircuitCatalog.resolve('Monza');
    const previewRows = [
      (
        '01',
        'VER',
        'Oracle Red Bull',
        Color(0xFF3671C6),
        'LEADER',
        'M',
        Color(0xFFFACC15),
        true,
        false,
      ),
      (
        '02',
        'NOR',
        'McLaren F1',
        Color(0xFFFF8000),
        '+1.248s',
        'S',
        Color(0xFFE10600),
        false,
        true,
      ),
      (
        '03',
        'LEC',
        'Scuderia Ferrari',
        Color(0xFFE10600),
        '+4.812s',
        'H',
        Color(0xFFE2E8F0),
        false,
        false,
      ),
    ];

    return _buildCenteredSlide(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Column(
        children: [
          // Broadcast Dark Glass Timing Preview Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(1.2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.f1Red.withValues(alpha: 0.40),
                  Colors.white.withValues(alpha: 0.08),
                  const Color(0xFFA855F7).withValues(alpha: 0.36),
                ],
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFF0D1321),
                borderRadius: BorderRadius.circular(23),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Sleek Dark Rounded Container for Monza Circuit Visual
                      Container(
                        width: 82,
                        height: 60,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF131B2E),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.10),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: CircuitVisual(
                            circuit: monza,
                            accentColor: AppColors.f1Red,
                            height: 50,
                            borderRadius: 10,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Glowing Live Red Dot + Label
                            Row(
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.f1Red,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.f1Red
                                            .withValues(alpha: 0.85),
                                        blurRadius: 8,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'LIVE TIMING & GAP',
                                  style: AppTextStyles.telemetrySm(
                                    color: AppColors.f1Red,
                                  ).copyWith(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'ITALIAN GRAND PRIX',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleMd(
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              'Autodromo Nazionale Monza',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySm(
                                color: AppColors.textSecondary,
                              ).copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  ...previewRows.map(
                    (r) => Container(
                      margin: const EdgeInsets.only(bottom: 7),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF131A2B),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: r.$9
                              ? const Color(0xFFA855F7).withValues(alpha: 0.45)
                              : Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            r.$1,
                            style: AppTextStyles.titleSm(
                              color: r.$8
                                  ? AppColors.metallicGold
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 3,
                            height: 16,
                            decoration: BoxDecoration(
                              color: r.$4,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            r.$2,
                            style: AppTextStyles.titleSm(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              r.$3,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySm(
                                color: AppColors.textSecondary,
                              ).copyWith(fontSize: 11),
                            ),
                          ),
                          // Purple Fastest Lap Sector Indicator
                          if (r.$9) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFA855F7)
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: const Color(0xFFA855F7)
                                      .withValues(alpha: 0.65),
                                ),
                              ),
                              child: Text(
                                'FL',
                                style: AppTextStyles.telemetrySm(
                                  color: const Color(0xFFD8B4FE),
                                ).copyWith(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                          // Tire Compound Ring Badge (M / S / H)
                          Container(
                            width: 19,
                            height: 19,
                            margin: const EdgeInsets.only(right: 8),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: r.$7.withValues(alpha: 0.14),
                              border: Border.all(color: r.$7, width: 1.2),
                            ),
                            child: Text(
                              r.$6,
                              style: AppTextStyles.telemetrySm(
                                color: r.$7,
                              ).copyWith(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                height: 1.0,
                              ),
                            ),
                          ),
                          Text(
                            r.$5,
                            style: AppTextStyles.telemetrySm(
                              color: r.$8
                                  ? AppColors.success
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: const [
                      _MiniEventChip(
                        label: 'LAP 18 • SAFETY CAR',
                        color: AppColors.metallicGold,
                      ),
                      _MiniEventChip(
                        label: 'LAP 49 • FASTEST LAP',
                        color: Color(0xFFA855F7),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'LIVE RACE CENTER & INCIDENTS',
            textAlign: TextAlign.center,
            style: GoogleFonts.rajdhani(
              color: AppColors.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              height: 1.08,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isId
                ? 'Pantau hasil balapan resmi, selisih gap yang akurat per sirkuit, kejadian penting di lintasan (Safety Car, DNF, Fastest Lap), serta video highlights resmi.'
                : 'Follow official race classifications, accurate circuit gaps, key track incidents (Safety Car, DNF, Fastest Lap), and official highlights.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd(color: AppColors.textSecondary)
                .copyWith(height: 1.55),
          ),
          const SizedBox(height: 18),

          // 3 Compact Mini Feature Badges
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: const [
              _FeatureHighlightPill(
                icon: Icons.timer_outlined,
                label: 'Telemetry Gaps',
                accent: AppColors.f1Red,
              ),
              _FeatureHighlightPill(
                icon: Icons.warning_amber_rounded,
                label: 'Safety Car & Flags',
                accent: AppColors.metallicGold,
              ),
              _FeatureHighlightPill(
                icon: Icons.ondemand_video_rounded,
                label: 'Official Replays',
                accent: Color(0xFFA855F7),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== SLIDE 3: PERSONALIZE YOUR PADDOCK ====================

  Widget _buildSlide3QuickSetup(AppStrings strings) {
    final isId = strings.isId;
    const previewTeams = [
      ('Scuderia Ferrari HP', false),
      ('McLaren Formula 1 Team', false),
      ('Oracle Red Bull Racing', false),
      ('Mercedes-AMG PETRONAS', false),
      ('Ducati Lenovo Team', true),
      ('Aprilia Racing', true),
      ('Red Bull KTM Factory Racing', true),
      ('Monster Energy Yamaha MotoGP', true),
    ];

    final String activeInfoText;
    final Color activeInfoAccent;
    final IconData activeInfoIcon;
    if (_selectedSeries == 'MotoGP') {
      activeInfoAccent = AppColors.motoGpOrange;
      activeInfoIcon = Icons.two_wheeler_rounded;
      activeInfoText = isId
          ? 'Fokus MotoGP aktif: 22 seri resmi, Sprint Race, klasemen 11 tim, & 22 rider 2026.'
          : 'MotoGP focus active: 22 official rounds, Sprint Races, 11 teams & 22 riders.';
    } else if (_selectedSeries == 'Both') {
      activeInfoAccent = AppColors.metallicGold;
      activeInfoIcon = Icons.auto_awesome_rounded;
      activeInfoText = isId
          ? 'Akses Paddock penuh terbuka: 46 balapan, 22 tim, telemetri F1, & berita gabungan.'
          : 'Full Paddock access unlocked: 46 races, 22 teams, F1 telemetry & combined news.';
    } else {
      activeInfoAccent = AppColors.f1Red;
      activeInfoIcon = Icons.directions_car_filled_rounded;
      activeInfoText = isId
          ? 'Fokus Formula 1 aktif: 24 Grand Prix, telemetri OpenF1, & klasemen Jolpica 2026.'
          : 'Formula 1 focus active: 24 Grands Prix, OpenF1 telemetry & Jolpica standings.';
    }

    return _buildCenteredSlide(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Symmetrical Centered Uniform Squircle Team Logos (Clean Dark Fit)
          _StaggerReveal(
            controller: _entranceController,
            begin: 0.08,
            end: 0.55,
            child: Column(
              children: [
                Text(
                  strings.onboardingTeamsCaption,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.telemetrySm(
                    color: AppColors.textMuted,
                  ).copyWith(
                    fontSize: 9.5,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 9,
                    runSpacing: 9,
                    children: previewTeams.map((teamPair) {
                      final info = TeamCatalog.findTeam(
                        teamPair.$1,
                        isMotoGP: teamPair.$2,
                      );
                      return _DarkTeamChip(
                        assetPath: info?.assetPath,
                        code: info?.code ?? 'PW',
                        accentColor: info != null
                            ? Color(info.colorValue)
                            : AppColors.f1Red,
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          _StaggerReveal(
            controller: _entranceController,
            begin: 0.22,
            end: 0.72,
            child: Column(
              children: [
                Text(
                  strings.onboardingPersonalizeTitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.rajdhani(
                    color: AppColors.textPrimary,
                    fontSize: 27,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    height: 1.06,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  strings.onboardingPersonalizeSubtitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySm(color: AppColors.textSecondary)
                      .copyWith(height: 1.48),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 3 Modern Glowing Series Choice Cards + RECOMMENDED Badge on Both
          _StaggerReveal(
            controller: _entranceController,
            begin: 0.34,
            end: 0.85,
            child: Column(
              children: [
                _SeriesChoiceCard(
                  title: 'Formula 1',
                  subtitle: strings.f1SeriesSubtitle,
                  icon: Icons.directions_car_filled_rounded,
                  accent: AppColors.f1Red,
                  isSelected: _selectedSeries == 'Formula 1',
                  onTap: () => setState(() => _selectedSeries = 'Formula 1'),
                ),
                const SizedBox(height: 10),
                _SeriesChoiceCard(
                  title: 'MotoGP',
                  subtitle: strings.motoSeriesSubtitle,
                  icon: Icons.two_wheeler_rounded,
                  accent: AppColors.motoGpOrange,
                  isSelected: _selectedSeries == 'MotoGP',
                  onTap: () => setState(() => _selectedSeries = 'MotoGP'),
                ),
                const SizedBox(height: 10),
                _SeriesChoiceCard(
                  title: strings.bothSeriesCardTitle,
                  subtitle: strings.bothSeriesSubtitle,
                  icon: Icons.sports_score_rounded,
                  accent: AppColors.f1Red,
                  secondaryAccent: AppColors.motoGpOrange,
                  badgeLabel: 'RECOMMENDED',
                  isSelected: _selectedSeries == 'Both',
                  onTap: () => setState(() => _selectedSeries = 'Both'),
                ),
                const SizedBox(height: 14),

                // Dynamic Active Selection Summary Info Bar
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: activeInfoAccent.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: activeInfoAccent.withValues(alpha: 0.32),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        activeInfoIcon,
                        size: 16,
                        color: activeInfoAccent,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          activeInfoText,
                          style: AppTextStyles.bodySm(
                            color: AppColors.textPrimary.withValues(alpha: 0.9),
                          ).copyWith(fontSize: 11.5, height: 1.38),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Garis grid telemetri sangat samar di latar Onboarding (#060910).
class _OnboardingTelemetryGridPainter extends CustomPainter {
  const _OnboardingTelemetryGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.024)
      ..strokeWidth = 0.8;

    const step = 44.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OnboardingTelemetryGridPainter oldDelegate) =>
      false;
}

/// Animasi masuk bertahap (staggered fade + subtle upward slide) ~620ms.
class _StaggerReveal extends StatelessWidget {
  final AnimationController controller;
  final double begin;
  final double end;
  final Widget child;

  const _StaggerReveal({
    required this.controller,
    required this.begin,
    required this.end,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(
      parent: controller,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: curve,
      builder: (context, child) {
        final v = curve.value;
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, (1.0 - v) * 14.0),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _FeatureHighlightPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;

  const _FeatureHighlightPill({
    required this.icon,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF101625),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: accent.withValues(alpha: 0.30),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.labelSm(
              color: AppColors.textPrimary.withValues(alpha: 0.92),
              fontWeight: FontWeight.w600,
            ).copyWith(fontSize: 10.8),
          ),
        ],
      ),
    );
  }
}

class _DarkTeamChip extends StatelessWidget {
  final String? assetPath;
  final String code;
  final Color accentColor;

  const _DarkTeamChip({
    required this.assetPath,
    required this.code,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final hasAsset = assetPath != null && assetPath!.trim().isNotEmpty;

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFF151D30),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.10),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: hasAsset
              ? Image.asset(
                  assetPath!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Center(
                    child: Text(
                      code,
                      style: AppTextStyles.telemetrySm(
                        color: accentColor,
                      ).copyWith(fontSize: 9.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                )
              : Center(
                  child: Text(
                    code,
                    style: AppTextStyles.telemetrySm(
                      color: accentColor,
                    ).copyWith(fontSize: 9.5, fontWeight: FontWeight.w800),
                  ),
                ),
        ),
      ),
    );
  }
}

class _MiniEventChip extends StatelessWidget {
  final String label;
  final Color color;

  const _MiniEventChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: AppTextStyles.telemetrySm(color: color)
            .copyWith(fontSize: 9.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _SeriesChoiceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color? secondaryAccent;
  final String? badgeLabel;
  final bool isSelected;
  final VoidCallback onTap;

  const _SeriesChoiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    this.secondaryAccent,
    this.badgeLabel,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDual = secondaryAccent != null;
    final activeBorder = isDual ? AppColors.motoGpOrange : accent;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: isSelected
            ? (isDual ? null : accent.withValues(alpha: 0.13))
            : const Color(0xFF0E1423),
        gradient: (isSelected && isDual)
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accent.withValues(alpha: 0.20),
                  secondaryAccent!.withValues(alpha: 0.18),
                ],
              )
            : null,
        border: Border.all(
          color: isSelected
              ? activeBorder.withValues(alpha: 0.90)
              : Colors.white.withValues(alpha: 0.08),
          width: isSelected ? 1.4 : 1.0,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: activeBorder.withValues(alpha: 0.20),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isDual
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              accent.withValues(alpha: isSelected ? 0.36 : 0.22),
                              secondaryAccent!.withValues(
                                alpha: isSelected ? 0.36 : 0.22,
                              ),
                            ],
                          )
                        : null,
                    color: isDual
                        ? null
                        : accent.withValues(alpha: isSelected ? 0.26 : 0.14),
                  ),
                  child: Icon(
                    icon,
                    color: isDual ? Colors.white : accent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleMd(
                                color: AppColors.textPrimary,
                              ).copyWith(fontSize: 15.5),
                            ),
                          ),
                          if (badgeLabel != null && badgeLabel!.isNotEmpty) ...[
                            const SizedBox(width: 7),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.metallicGold
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.metallicGold
                                      .withValues(alpha: 0.55),
                                ),
                              ),
                              child: Text(
                                badgeLabel!,
                                style: AppTextStyles.telemetrySm(
                                  color: AppColors.metallicGold,
                                ).copyWith(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySm(
                          color: AppColors.textSecondary,
                        ).copyWith(fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedScale(
                  scale: isSelected ? 1.10 : 1.0,
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    isSelected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: isSelected ? activeBorder : AppColors.textMuted,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
