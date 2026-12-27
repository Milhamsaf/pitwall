import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../data/circuit_catalog.dart';
import '../../data/motorsport_profiles.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/user_preferences_service.dart';
import '../../widgets/circuit_image_card.dart';
import '../../widgets/driver_portrait.dart';
import '../../widgets/pitwall_logo.dart';
import '../../widgets/team_logo_badge.dart';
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

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  String _selectedSeries = UserPreferencesService.instance.current.defaultSeries;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('has_seen_onboarding', true);
    } catch (_) {}

    final uid = AuthService.instance.currentUser?.uid;
    await UserPreferencesService.instance.update(
      uid: uid,
      defaultSeries: _selectedSeries,
    );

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

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == 2;
    final isId = UserPreferencesService.instance.current.language == 'id';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.maxContentWidth,
            ),
            child: Column(
              children: [
                // Top Bar with Logo + Skip
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 16, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const PitWallLogo(iconSize: 22, fontSize: 18),
                      if (!isLast)
                        TextButton(
                          onPressed: _finishOnboarding,
                          child: Text(
                            isId ? 'Lewati' : 'Skip',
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

                // 3-Slide Rich PageView
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    children: [
                      _buildSlide1Welcome(isId),
                      _buildSlide2RaceCenter(isId),
                      _buildSlide3QuickSetup(isId),
                    ],
                  ),
                ),

                // Bottom Dot Indicator + CTA Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(3, (i) {
                          final active = i == _currentPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 6),
                            width: active ? 22 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color:
                                  active ? AppColors.f1Red : AppColors.border,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        }),
                      ),
                      SizedBox(
                        height: 46,
                        child: ElevatedButton.icon(
                          onPressed: _nextPage,
                          icon: Icon(
                            isLast
                                ? Icons.flag_rounded
                                : Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                          label: Text(
                            isLast
                                ? (isId ? 'Mulai' : 'Get Started')
                                : (isId ? 'Lanjut' : 'Next'),
                            style: AppTextStyles.labelMd(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ).copyWith(fontSize: 14),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.f1Red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== SLIDE 1: LOGO + DRIVER COLLAGE ====================

  Widget _buildSlide1Welcome(bool isId) {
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
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      child: Column(
        children: [
          // Visual Hero Collage Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.15,
                colors: [
                  AppColors.f1Red.withValues(alpha: 0.22),
                  AppColors.motoGpOrange.withValues(alpha: 0.09),
                  AppColors.surface,
                ],
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.f1Red.withValues(alpha: 0.55),
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.f1Red.withValues(alpha: 0.24),
                        blurRadius: 18,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18.5),
                    child: Image.asset(
                      'assets/branding/pitwall_icon.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                // Layered Driver Portraits Collage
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
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.metallicGold.withValues(alpha: 0.5),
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

          const SizedBox(height: 24),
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
    );
  }

  // ==================== SLIDE 2: MINI RACE CENTER PREVIEW ====================

  Widget _buildSlide2RaceCenter(bool isId) {
    final monza = CircuitCatalog.resolve('Monza');
    const previewRows = [
      ('01', 'VER', 'Oracle Red Bull', Color(0xFF3671C6), 'LEADER', true),
      ('02', 'NOR', 'McLaren F1', Color(0xFFFF8000), '+1.248s', false),
      ('03', 'LEC', 'Scuderia Ferrari', Color(0xFFE10600), '+4.812s', false),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      child: Column(
        children: [
          // Mini Race Center Mockup Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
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
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.f1Red.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.f1Red.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(
                              'LIVE TIMING & GAP',
                              style: AppTextStyles.telemetrySm(
                                color: AppColors.onF1RedContainer,
                              ).copyWith(fontSize: 9.5),
                            ),
                          ),
                          const SizedBox(height: 5),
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
                      border: Border.all(color: AppColors.border),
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
                            color:
                                r.$6 ? AppColors.success : AppColors.textPrimary,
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

  // ==================== SLIDE 3: TEAM LOGO GRID + QUICK SETUP ====================

  Widget _buildSlide3QuickSetup(bool isId) {
    final isF1 = _selectedSeries == 'Formula 1';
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
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Local Team Logos Showcase Strip
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Text(
                  'OFFICIAL 2026 CONSTRUCTORS & TEAMS',
                  style: AppTextStyles.telemetrySm(
                    color: AppColors.textSecondary,
                  ).copyWith(fontSize: 9.5, letterSpacing: 1.0),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: previewTeams
                      .map(
                        (t) => TeamLogoBadge(
                          teamName: t.$1,
                          isMotoGP: t.$2,
                          size: 46,
                          borderRadius: 12,
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            isId ? 'PERSONALISASI PADDOCK-MU' : 'PERSONALIZE YOUR PADDOCK',
            textAlign: TextAlign.center,
            style: GoogleFonts.rajdhani(
              color: AppColors.textPrimary,
              fontSize: 27,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              height: 1.08,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isId
                ? 'Pilih seri utama favorit Anda. Anda tetap dapat mengikuti keduanya dan mengubah pilihan kapan saja di My Garage.'
                : 'Choose your primary series. You can still follow both and update your picks anytime in My Garage.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySm(color: AppColors.textSecondary)
                .copyWith(height: 1.45),
          ),
          const SizedBox(height: 16),
          _SeriesChoiceCard(
            title: 'Formula 1',
            subtitle: '24 Grands Prix • OpenF1 Telemetry & Jolpica',
            icon: Icons.directions_car_filled_rounded,
            accent: AppColors.f1Red,
            isSelected: isF1,
            onTap: () => setState(() => _selectedSeries = 'Formula 1'),
          ),
          const SizedBox(height: 10),
          _SeriesChoiceCard(
            title: 'MotoGP',
            subtitle: '22 Grands Prix • Official 2026 Grid & Sprint',
            icon: Icons.two_wheeler_rounded,
            accent: AppColors.motoGpOrange,
            isSelected: !isF1,
            onTap: () => setState(() => _selectedSeries = 'MotoGP'),
          ),
        ],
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
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.5)),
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
  final bool isSelected;
  final VoidCallback onTap;

  const _SeriesChoiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? accent.withValues(alpha: 0.16) : AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? accent : AppColors.border,
          width: isSelected ? 1.6 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: 0.2),
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.titleMd(
                        color: AppColors.textPrimary,
                      ).copyWith(fontSize: 17),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.bodySm(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: isSelected ? accent : AppColors.textMuted,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
