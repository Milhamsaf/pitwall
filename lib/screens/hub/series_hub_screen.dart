import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/circuit_catalog.dart';
import '../../l10n/app_strings.dart';
import '../../services/user_preferences_service.dart';
import '../../widgets/circuit_image_card.dart';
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

  @override
  Widget build(BuildContext context) {
    final activeAccent =
        _isF1Selected ? AppColors.f1Red : AppColors.motoGpOrange;
    final heroCircuit = CircuitCatalog.resolve(
      _isF1Selected ? 'Monza' : 'Mugello',
    );
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. FULL-BLEED EDITORIAL HERO BANNER
            SizedBox(
              height: 248,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Background Circuit / Racing Atmosphere
                  CircuitVisual(
                    circuit: heroCircuit,
                    accentColor: activeAccent,
                    height: 248,
                    borderRadius: 0,
                  ),
                  // Dark Gradient Fade seamlessly into Deep Midnight Navy
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.45, 0.82, 1.0],
                        colors: [
                          AppColors.background.withValues(alpha: 0.65),
                          AppColors.background.withValues(alpha: 0.45),
                          AppColors.background.withValues(alpha: 0.92),
                          AppColors.background,
                        ],
                      ),
                    ),
                  ),
                  // Floating Top Bar Buttons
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
                              // Left Floating Circle Button (Back or Profile)
                              Material(
                                color:
                                    AppColors.background.withValues(alpha: 0.72),
                                shape: CircleBorder(
                                  side: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.16),
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: canPop
                                      ? () => Navigator.of(context).pop()
                                      : widget.onOpenProfile,
                                  child: SizedBox(
                                    width: 38,
                                    height: 38,
                                    child: Icon(
                                      canPop
                                          ? Icons.arrow_back_rounded
                                          : Icons.person_rounded,
                                      color: AppColors.textPrimary,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                              // Right Floating Quick Series Switcher
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: AppColors.background
                                      .withValues(alpha: 0.78),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.16),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _FloatingSeriesChip(
                                      label: 'F1',
                                      active: _isF1Selected,
                                      color: AppColors.f1Red,
                                      onTap: () =>
                                          setState(() => _isF1Selected = true),
                                    ),
                                    const SizedBox(width: 4),
                                    _FloatingSeriesChip(
                                      label: 'MotoGP',
                                      active: !_isF1Selected,
                                      color: AppColors.motoGpOrange,
                                      onTap: () =>
                                          setState(() => _isF1Selected = false),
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
                            '2026 Season • Active Hub',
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
                            ? 'Jelajahi arsip 24 Grand Prix, telemetri OpenF1, klasemen konstruktor, hingga profil lengkap 2026.'
                            : 'Pusat lengkap 22 seri MotoGP 2026: klasemen resmi akhir musim, 11 tim, 22 rider, dan panduan sirkuit.',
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
                                  ? 'Era regulasi baru 2026 menghadirkan 11 konstruktor di grid termasuk Audi dan Cadillac, dengan data klasemen & hasil tiap seri terhubung langsung ke Jolpica F1 dan OpenF1.'
                                  : 'Musim 2026 menutup era 1000cc secara dramatis: Marc Márquez meraih gelar juara dunia ke-8 bersama Ducati Lenovo, sementara Aprilia Racing mencetak sejarah sebagai Juara Tim & Konstruktor.',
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
                      ValueListenableBuilder<PitWallPreferences>(
                        valueListenable: UserPreferencesService.instance.notifier,
                        builder: (context, prefs, _) {
                          final strings = AppStrings.of(prefs.language);
                          return Column(
                            children: [
                              IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: _HubTileCard(
                                        icon: Icons.flag_outlined,
                                        title: strings.hubRacesTitle,
                                        subtitle: _isF1Selected
                                            ? '24 Grands Prix • Gap'
                                            : '22 Grands Prix • Gap',
                                        accentColor: activeAccent,
                                        onTap: widget.onOpenRace,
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
                                        onTap: () {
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
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: _HubTileCard(
                                        icon: Icons.route_rounded,
                                        title: strings.hubCircuitsTitle,
                                        subtitle: _isF1Selected
                                            ? strings.hubF1CircuitsSubtitle
                                            : strings.hubMotoCircuitsSubtitle,
                                        accentColor: activeAccent,
                                        onTap: () {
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
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _HubTileCard(
                                        icon: Icons.compare_arrows_rounded,
                                        title: strings.hubHeadToHeadTitle,
                                        subtitle: _isF1Selected
                                            ? strings.hubCompareDrivers
                                            : strings.hubCompareRiders,
                                        accentColor: activeAccent,
                                        onTap: () {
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
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // Wide Primary CTA Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: widget.onOpenRace,
                          icon: const Icon(Icons.speed_rounded, size: 19),
                          label: Text(
                            'Explore 2026 Race Center',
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
  final VoidCallback? onTap;

  const _HubTileCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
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
