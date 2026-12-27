import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/series_toggle.dart';
import '../news/paddock_news_screen.dart';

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

    return SafeArea(
      child: Column(
        children: [
          // Sticky Header
          Container(
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.96),
              border: Border(
                bottom: BorderSide(
                  color: AppColors.border.withValues(alpha: 0.6),
                  width: 1,
                ),
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.maxContentWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SERIES HUB',
                            style: GoogleFonts.rajdhani(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Explore Races, Teams, Drivers & Legends',
                            style: AppTextStyles.bodySm(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Material(
                        color: AppColors.surfaceElevated,
                        shape: CircleBorder(
                          side: BorderSide(
                            color: activeAccent.withValues(alpha: 0.65),
                            width: 1.5,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: widget.onOpenProfile,
                          child: const SizedBox(
                            width: 36,
                            height: 36,
                            child: Icon(
                              Icons.person_rounded,
                              color: AppColors.textPrimary,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Scrollable Body
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppTheme.maxContentWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SeriesToggle(
                          isF1Selected: _isF1Selected,
                          onChanged: (v) => setState(() => _isF1Selected = v),
                        ),
                        const SizedBox(height: 18),

                        // 2x2 Primary Hub Cards
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _HubTileCard(
                                  icon: Icons.flag_outlined,
                                  title: 'Races & Results',
                                  subtitle: _isF1Selected
                                      ? '24 Grands Prix • 2026'
                                      : '22 Grands Prix • 2026',
                                  accentColor: activeAccent,
                                  onTap: widget.onOpenRace,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _HubTileCard(
                                  icon: Icons.leaderboard_outlined,
                                  title: 'Standings',
                                  subtitle: _isF1Selected
                                      ? 'Drivers & Constructors'
                                      : 'Riders & Teams',
                                  accentColor: activeAccent,
                                  onTap: widget.onOpenStandings,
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
                                  icon: Icons.sports_motorsports_outlined,
                                  title: _isF1Selected
                                      ? 'Active Drivers'
                                      : 'Active Riders',
                                  subtitle: _isF1Selected
                                      ? '2026 Full F1 Grid'
                                      : '22 Official 2026 Riders',
                                  accentColor: activeAccent,
                                  onTap: widget.onOpenStandings,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _HubTileCard(
                                  icon: Icons.emoji_events_outlined,
                                  title: 'Legends',
                                  subtitle: 'Hall of Champions',
                                  accentColor: activeAccent,
                                  onTap: widget.onOpenStandings,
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
                                  icon: Icons.map_outlined,
                                  title: 'Circuit Guide',
                                  subtitle: _isF1Selected
                                      ? '24 Official F1 Tracks'
                                      : '22 Official MotoGP Tracks',
                                  accentColor: activeAccent,
                                  onTap: widget.onOpenCalendar,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _HubTileCard(
                                  icon: Icons.newspaper_rounded,
                                  title: 'Paddock News',
                                  subtitle: 'Latest Official RSS',
                                  accentColor: activeAccent,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const PaddockNewsScreen(),
                                      ),
                                    );
                                  },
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
          ),
        ],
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
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentColor.withValues(alpha: 0.15),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.38),
                  ),
                ),
                child: Icon(icon, color: accentColor, size: 21),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleMd(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 3),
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
