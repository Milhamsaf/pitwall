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
        barrierColor: AppColors.background,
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
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  Color get _primaryGlowColor {
    if (_currentPage < 2) return AppColors.f1Red;
    if (_selectedSeries == 'MotoGP') return AppColors.motoGpOrange;
    return AppColors.f1Red;
  }

  Color get _secondaryGlowColor {
    if (_currentPage < 2) return AppColors.motoGpOrange;
    if (_selectedSeries == 'Formula 1') return AppColors.f1Red;
    return AppColors.motoGpOrange;
  }

  Color get _activeDotColor {
    if (_currentPage == 2 && _selectedSeries == 'MotoGP') {
      return AppColors.motoGpOrange;
    }
    return AppColors.f1Red;
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == 2;
    final isBothSelected = isLast && _selectedSeries == 'Both';

    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final strings = AppStrings.of(prefs.language);

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              // Dynamic Matte Ambient Glow at Top (shifts smoothly with selected series)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 260,
                child: IgnorePointer(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 380),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0.0, -0.85),
                        radius: 1.15,
                        colors: [
                          _primaryGlowColor.withValues(alpha: 0.18),
                          _secondaryGlowColor.withValues(alpha: 0.08),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      children: [
                        // Top Bar with Logo + Skip
                        _StaggerReveal(
                          controller: _entranceController,
                          begin: 0.0,
                          end: 0.45,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 14, 16, 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const PitWallLogo(iconSize: 22, fontSize: 18),
                                if (!isLast)
                                  TextButton(
                                    onPressed: _finishOnboarding,
                                    child: Text(
                                      strings.onboardingSkip,
                                      style: AppTextStyles.labelMd(
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  )
                                else
                                  const SizedBox(width: 48),
                              ],
                            ),
                          ),
                        ),

                        // 3-Slide Rich PageView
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

                        // Bottom Dot Indicator + Pinned CTA Button
                        _StaggerReveal(
                          controller: _entranceController,
                          begin: 0.35,
                          end: 0.95,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              border: Border(
                                top: BorderSide(
                                  color: AppColors.border.withValues(alpha: 0.3),
                                ),
                              ),
                            ),
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: List.generate(3, (i) {
                                    final active = i == _currentPage;
                                    return AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 220),
                                      margin: const EdgeInsets.only(right: 6),
                                      width: active ? 22 : 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: active
                                            ? _activeDotColor
                                            : AppColors.border,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                    );
                                  }),
                                ),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 260),
                                  height: 46,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    gradient: isBothSelected
                                        ? const LinearGradient(
                                            colors: [
                                              AppColors.f1Red,
                                              AppColors.motoGpOrange,
                                            ],
                                          )
                                        : null,
                                    color: isBothSelected
                                        ? null
                                        : _activeDotColor,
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

  // ==================== SLIDE 1: LOGO + DRIVER COLLAGE ====================

  Widget _buildSlide1Welcome(AppStrings strings) {
    final isId = strings.isId;
    final stars = [
      (
        name: 'Max Verstappen',
        isF1: true,
        accent: const Color(0xFF3671C6),
        size: 50.0,
      ),
      (
        name: 'Lewis Hamilton',
        isF1: true,
        accent: AppColors.f1Red,
        size: 56.0,
      ),
      (
        name: 'Marc Márquez',
        isF1: false,
        accent: const Color(0xFFCC0000),
        size: 62.0,
      ),
      (
        name: 'Charles Leclerc',
        isF1: true,
        accent: AppColors.f1Red,
        size: 56.0,
      ),
      (
        name: 'Francesco Bagnaia',
        isF1: false,
        accent: AppColors.motoGpOrange,
        size: 50.0,
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      child: Column(
        children: [
          _StaggerReveal(
            controller: _entranceController,
            begin: 0.12,
            end: 0.65,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AppColors.border.withValues(alpha: 0.7),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.8),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(19),
                      child: Image.asset(
                        'assets/branding/pitwall_icon.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 70,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: stars.map((s) {
                        final profile = MotorsportProfiles.findDriver(s.name);
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: DriverPortrait(
                            name: s.name,
                            code: profile?.code,
                            number: profile?.number,
                            wikiTitle: profile?.wikiTitle,
                            isF1: s.isF1,
                            accentColor: s.accent,
                            size: s.size,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLow,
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== SLIDE 2: MINI RACE CENTER PREVIEW ====================

  Widget _buildSlide2RaceCenter(AppStrings strings) {
    final isId = strings.isId;
    final monza = CircuitCatalog.resolve('Monza');
    const previewRows = [
      ('01', 'VER', 'Oracle Red Bull', Color(0xFF3671C6), 'LEADER', true),
      ('02', 'NOR', 'McLaren F1', Color(0xFFFF8000), '+1.248s', false),
      ('03', 'LEC', 'Scuderia Ferrari', Color(0xFFE10600), '+4.812s', false),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.7),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 86,
                      child: CircuitVisual(
                        circuit: monza,
                        accentColor: AppColors.f1Red,
                        height: 58,
                        borderRadius: 12,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LIVE TIMING & GAP',
                            style: AppTextStyles.telemetrySm(
                              color: AppColors.f1Red,
                            ).copyWith(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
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
                const SizedBox(height: 12),
                ...previewRows.map(
                  (r) => Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLow,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          r.$1,
                          style: AppTextStyles.titleSm(
                            color: r.$6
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
                        Text(
                          r.$5,
                          style: AppTextStyles.telemetrySm(
                            color: r.$6
                                ? AppColors.success
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _MiniEventChip(
                      label: 'LAP 18 • SAFETY CAR',
                      color: AppColors.metallicGold,
                    ),
                    const _MiniEventChip(
                      label: 'LAP 49 • FASTEST LAP',
                      color: Color(0xFFA855F7),
                    ),
                  ],
                ),
              ],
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
        ],
      ),
    );
  }

  // ==================== SLIDE 3: SLEEK TEAM STRIP + 3 SERIES CHOICES ====================

  Widget _buildSlide3QuickSetup(AppStrings strings) {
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

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Symmetrical Centered Dark Minimalist Team Chips (#141925, white 8% border, 42px)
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
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: previewTeams.map((teamPair) {
                      final info = TeamCatalog.findTeam(
                        teamPair.$1,
                        isMotoGP: teamPair.$2,
                      );
                      return _DarkTeamChip(
                        assetPath: info?.assetPath,
                        code: info?.code ?? 'PW',
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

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
                    fontSize: 26,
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
                      .copyWith(height: 1.45),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 3 Compact Modern Series Choice Cards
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
                  isSelected: _selectedSeries == 'Both',
                  onTap: () => setState(() => _selectedSeries = 'Both'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Animasi masuk bertahap (staggered fade + subtle upward slide) ~600ms.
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

class _DarkTeamChip extends StatelessWidget {
  final String? assetPath;
  final String code;

  const _DarkTeamChip({
    required this.assetPath,
    required this.code,
  });

  @override
  Widget build(BuildContext context) {
    final hasAsset = assetPath != null && assetPath!.trim().isNotEmpty;

    return Container(
      width: 42,
      height: 42,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: const Color(0xFF141925),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 1,
        ),
      ),
      child: hasAsset
          ? Image.asset(
              assetPath!,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Center(
                child: Text(
                  code,
                  style: AppTextStyles.telemetrySm(
                    color: AppColors.textSecondary,
                  ).copyWith(fontSize: 9.5, fontWeight: FontWeight.w700),
                ),
              ),
            )
          : Center(
              child: Text(
                code,
                style: AppTextStyles.telemetrySm(
                  color: AppColors.textSecondary,
                ).copyWith(fontSize: 9.5, fontWeight: FontWeight.w700),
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
  final bool isSelected;
  final VoidCallback onTap;

  const _SeriesChoiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    this.secondaryAccent,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDual = secondaryAccent != null;
    final activeBorder = isDual ? AppColors.motoGpOrange : accent;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: isSelected
            ? (isDual ? null : accent.withValues(alpha: 0.12))
            : AppColors.surface,
        gradient: (isSelected && isDual)
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accent.withValues(alpha: 0.18),
                  secondaryAccent!.withValues(alpha: 0.16),
                ],
              )
            : null,
        border: Border.all(
          color: isSelected
              ? activeBorder.withValues(alpha: 0.85)
              : AppColors.border.withValues(alpha: 0.65),
          width: isSelected ? 1.4 : 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isDual
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              accent.withValues(alpha: isSelected ? 0.34 : 0.2),
                              secondaryAccent!.withValues(
                                alpha: isSelected ? 0.34 : 0.2,
                              ),
                            ],
                          )
                        : null,
                    color: isDual
                        ? null
                        : accent.withValues(alpha: isSelected ? 0.24 : 0.14),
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
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleMd(
                          color: AppColors.textPrimary,
                        ).copyWith(fontSize: 15.5),
                      ),
                      const SizedBox(height: 1),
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
                  scale: isSelected ? 1.08 : 1.0,
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    isSelected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: isSelected ? activeBorder : AppColors.textMuted,
                    size: 21,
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
