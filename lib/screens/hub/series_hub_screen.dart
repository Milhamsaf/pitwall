import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_strings.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/user_preferences_service.dart';
import '../../widgets/user_avatar_badge.dart';
import '../auth/login_screen.dart';
import '../circuits/circuits_hub_screen.dart';
import '../standings/driver_detail_screen.dart';
import '../standings/standings_screen.dart';
import 'head_to_head_screen.dart';

class SeriesHubScreen extends StatefulWidget {
  final VoidCallback? onOpenCalendar;
  final VoidCallback? onOpenRace;
  final VoidCallback? onOpenStandings;
  final VoidCallback? onOpenProfile;

  const SeriesHubScreen({
    super.key,
    this.onOpenCalendar,
    this.onOpenRace,
    this.onOpenStandings,
    this.onOpenProfile,
  });

  @override
  State<SeriesHubScreen> createState() => _SeriesHubScreenState();
}

class _SeriesHubScreenState extends State<SeriesHubScreen> {
  bool _isF1Selected = true;

  /// Mengubah piksel putih pada logo monokrom hitam-di-atas-putih menjadi transparan
  /// dan piksel hitam menjadi putih bersih (#FFFFFF) agar menyatu di tema gelap.
  static const ColorFilter _whiteOnTransparentFilter = ColorFilter.matrix(
    <double>[
      0, 0, 0, 0, 255,
      0, 0, 0, 0, 255,
      0, 0, 0, 0, 255,
      -0.333, -0.333, -0.333, 0, 255,
    ],
  );

  bool get _isLoggedIn =>
      FirebaseBootstrap.isInitialized &&
      AuthService.instance.currentUser != null;

  void _guardHubAction(
    AppStrings strings,
    Color activeAccent,
    VoidCallback? action,
  ) {
    if (!_isLoggedIn) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.hubLoginRequired),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: 'Login',
            textColor: activeAccent,
            onPressed: () {
              if (!mounted) return;
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const LoginScreen()))
                  .then((_) {
                if (mounted) setState(() {});
              });
            },
          ),
        ),
      );
      return;
    }
    action?.call();
  }

  @override
  Widget build(BuildContext context) {
    final activeAccent =
        _isF1Selected ? AppColors.f1Red : AppColors.motoGpOrange;
    final logoAsset = _isF1Selected
        ? 'assets/branding/f1_logo.png'
        : 'assets/branding/motogp_logo.png';
    final canPop = Navigator.of(context).canPop();

    return StreamBuilder<User?>(
      stream: FirebaseBootstrap.isInitialized
          ? AuthService.instance.authStateChanges
          : const Stream<User?>.empty(),
      initialData: FirebaseBootstrap.isInitialized
          ? AuthService.instance.currentUser
          : null,
      builder: (context, authSnap) {
        final isGuest = (authSnap.data ??
                (FirebaseBootstrap.isInitialized
                    ? AuthService.instance.currentUser
                    : null)) ==
            null;

        return ValueListenableBuilder<PitWallPreferences>(
          valueListenable: UserPreferencesService.instance.notifier,
          builder: (context, prefs, _) {
            final strings = AppStrings.of(prefs.language);

            return Scaffold(
          backgroundColor: AppColors.background,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. COMPACT EDITORIAL HERO BANNER (Clean Dark Backdrop + Official F1 / MotoGP Logo)
                ClipRect(
                  child: SizedBox(
                    width: double.infinity,
                    height: 214,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // LAYER 1: Dark Deep Midnight Navy Gradient + Subtle Series Spotlight
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0.0, 0.56, 1.0],
                              colors: [
                                activeAccent.withValues(alpha: 0.22),
                                const Color(0xFF0A142B),
                                AppColors.background,
                              ],
                            ),
                          ),
                        ),
                        IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: const Alignment(0.0, 0.05),
                                radius: 0.72,
                                colors: [
                                  activeAccent.withValues(alpha: 0.22),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),

                        // LAYER 2: Clean Official F1 / MotoGP Logo (Tanpa Kotak Putih)
                        Positioned.fill(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 260),
                            child: _isF1Selected
                                ? Center(
                                    key: const ValueKey('hero_f1_logo'),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 340,
                                        maxHeight: 92,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          28,
                                          34,
                                          28,
                                          12,
                                        ),
                                        child: ColorFiltered(
                                          colorFilter:
                                              const ColorFilter.matrix(<double>[
                                            0, 0, 0, 0, 225,
                                            0, 0, 0, 0, 6,
                                            0, 0, 0, 0, 0,
                                            0, -0.55, -0.55, 1, 0,
                                          ]),
                                          child: Image.asset(
                                            logoAsset,
                                            fit: BoxFit.contain,
                                            alignment: Alignment.center,
                                            errorBuilder: (_, _, _) => Center(
                                              child: Text(
                                                'FORMULA 1',
                                                style: GoogleFonts.rajdhani(
                                                  color: AppColors.f1Red,
                                                  fontSize: 44,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 3.0,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : Center(
                                    key: const ValueKey('hero_motogp_logo'),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 360,
                                        maxHeight: 112,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          28,
                                          32,
                                          28,
                                          10,
                                        ),
                                        child: ColorFiltered(
                                          colorFilter:
                                              _whiteOnTransparentFilter,
                                          child: Image.asset(
                                            logoAsset,
                                            fit: BoxFit.contain,
                                            alignment: Alignment.center,
                                            errorBuilder: (_, _, _) => Center(
                                              child: Text(
                                                'MOTOGP',
                                                style: GoogleFonts.rajdhani(
                                                  color: AppColors.motoGpOrange,
                                                  fontSize: 44,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 3.0,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        ),

                        // LAYER 3A: Subtle Top Gradient Behind Controls
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 0,
                          height: 74,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    AppColors.background.withValues(alpha: 0.55),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        // LAYER 3B: Smooth Bottom Gradient Fade to Deep Midnight Navy
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 68,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  stops: const [0.0, 0.58, 1.0],
                                  colors: [
                                    AppColors.background.withValues(alpha: 0.0),
                                    AppColors.background
                                        .withValues(alpha: 0.78),
                                    AppColors.background,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                    // LAYER 4: Floating Top Controls (Dark Pill Backdrop + Series Border Accent)
                    SafeArea(
                      bottom: false,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppTheme.maxContentWidth,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (canPop)
                                  Material(
                                    color: AppColors.background
                                        .withValues(alpha: 0.86),
                                    shape: CircleBorder(
                                      side: BorderSide(
                                        color:
                                            activeAccent.withValues(alpha: 0.7),
                                        width: 1.3,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: () => Navigator.of(context).pop(),
                                      child: const SizedBox(
                                        width: 38,
                                        height: 38,
                                        child: Icon(
                                          Icons.arrow_back_rounded,
                                          color: AppColors.textPrimary,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.background
                                          .withValues(alpha: 0.85),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.25),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                    child: UserAvatarBadge(
                                      size: 36,
                                      borderColor: activeAccent,
                                      onTap: widget.onOpenProfile,
                                    ),
                                  ),
                                // Right Floating Quick Series Switcher
                                Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: AppColors.background
                                        .withValues(alpha: 0.88),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color:
                                          activeAccent.withValues(alpha: 0.65),
                                      width: 1.2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.24),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _FloatingSeriesChip(
                                        label: 'F1',
                                        active: _isF1Selected,
                                        color: AppColors.f1Red,
                                        onTap: () => setState(
                                          () => _isF1Selected = true,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      _FloatingSeriesChip(
                                        label: 'MotoGP',
                                        active: !_isF1Selected,
                                        color: AppColors.motoGpOrange,
                                        onTap: () => setState(
                                          () => _isF1Selected = false,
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
                    ),
                  ],
                ),
              ),
            ),

            // 2. EDITORIAL CONTENT COLUMN (maxContentWidth: 560)
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.maxContentWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Series Pill + Season Metadata
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: activeAccent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _isF1Selected ? 'FORMULA 1' : 'MOTOGP',
                              style: AppTextStyles.labelSm(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ).copyWith(fontSize: 10),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            strings.hubSeasonMeta,
                            style: AppTextStyles.telemetrySm(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _isF1Selected
                            ? 'Formula 1 World Championship'
                            : 'MotoGP World Championship',
                        style: GoogleFonts.rajdhani(
                          color: AppColors.textPrimary,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isF1Selected
                            ? strings.hubF1Description
                            : strings.hubMotoDescription,
                        style: AppTextStyles.bodyMd(
                          color: AppColors.textSecondary,
                        ).copyWith(height: 1.45),
                      ),

                      const SizedBox(height: 18),

                      // PADDOCK TRACKSIDE BRIEFING CARD
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: activeAccent.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 3,
                                  height: 13,
                                  decoration: BoxDecoration(
                                    color: activeAccent,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'PADDOCK TRACKSIDE BRIEFING',
                                  style: AppTextStyles.labelSm(
                                    color: AppColors.metallicGold,
                                    fontWeight: FontWeight.w700,
                                  ).copyWith(letterSpacing: 0.9),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _isF1Selected
                                  ? strings.hubF1Briefing
                                  : strings.hubMotoBriefing,
                              style: AppTextStyles.bodyMd(
                                color: AppColors.textPrimary
                                    .withValues(alpha: 0.92),
                              ).copyWith(height: 1.5),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // 2x2 Quick Hub Menu Grid
                      Column(
                        children: [
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _HubTileCard(
                                    icon: Icons.flag_outlined,
                                    title: strings.hubRacesTitle,
                                    subtitle: _isF1Selected
                                        ? '24 Grands Prix • Gap'
                                        : '22 Grands Prix • Gap',
                                    accentColor: activeAccent,
                                    isLocked: isGuest,
                                    onTap: () => _guardHubAction(
                                      strings,
                                      activeAccent,
                                      widget.onOpenRace,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _HubTileCard(
                                    icon: Icons.leaderboard_outlined,
                                    title: strings.hubGridStandingsTitle,
                                    subtitle: _isF1Selected
                                        ? strings.hubF1GridSubtitle
                                        : strings.hubMotoGridSubtitle,
                                    accentColor: activeAccent,
                                    isLocked: isGuest,
                                    onTap: () => _guardHubAction(
                                      strings,
                                      activeAccent,
                                      () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => StandingsScreen(
                                              showBackButton: true,
                                              initialIsF1: _isF1Selected,
                                              onOpenProfile:
                                                  widget.onOpenProfile,
                                              onOpenDetail: (entry) {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        DriverDetailScreen(
                                                      entry: entry,
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _HubTileCard(
                                    icon: Icons.route_rounded,
                                    title: strings.hubCircuitsTitle,
                                    subtitle: _isF1Selected
                                        ? strings.hubF1CircuitsSubtitle
                                        : strings.hubMotoCircuitsSubtitle,
                                    accentColor: activeAccent,
                                    isLocked: isGuest,
                                    onTap: () => _guardHubAction(
                                      strings,
                                      activeAccent,
                                      () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                SeriesCircuitsListScreen(
                                              isMotoGP: !_isF1Selected,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _HubTileCard(
                                    icon: Icons.compare_arrows_rounded,
                                    title: strings.hubHeadToHeadTitle,
                                    subtitle: _isF1Selected
                                        ? strings.hubCompareDrivers
                                        : strings.hubCompareRiders,
                                    accentColor: activeAccent,
                                    isLocked: isGuest,
                                    onTap: () => _guardHubAction(
                                      strings,
                                      activeAccent,
                                      () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => HeadToHeadScreen(
                                              isMotoGP: !_isF1Selected,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Wide Primary CTA Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () => _guardHubAction(
                            strings,
                            activeAccent,
                            widget.onOpenRace,
                          ),
                          icon: Icon(
                            isGuest
                                ? Icons.lock_outline_rounded
                                : Icons.speed_rounded,
                            size: 19,
                          ),
                          label: Text(
                            strings.hubExploreRaceCenter,
                            style: AppTextStyles.labelMd(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ).copyWith(fontSize: 14.5),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: activeAccent,
                            foregroundColor: Colors.white,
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
              ),
            ),
          ],
        ),
      ),
            );
          },
        );
      },
    );
  }
}

class _FloatingSeriesChip extends StatelessWidget {
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _FloatingSeriesChip({
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: active ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelSm(
            color: active ? Colors.white : AppColors.textSecondary,
            fontWeight: FontWeight.w700,
          ).copyWith(fontSize: 10.5),
        ),
      ),
    );
  }
}

class _HubTileCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final bool isLocked;
  final VoidCallback? onTap;

  const _HubTileCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    this.isLocked = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accentColor.withValues(alpha: 0.15),
                      border: Border.all(
                        color: accentColor.withValues(alpha: 0.38),
                      ),
                    ),
                    child: Icon(icon, color: accentColor, size: 20),
                  ),
                  if (isLocked)
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLow,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.border.withValues(alpha: 0.7),
                        ),
                      ),
                      child: const Icon(
                        Icons.lock_outline_rounded,
                        size: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleMd(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySm(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
