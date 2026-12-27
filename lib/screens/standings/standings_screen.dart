import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/motorsport_profiles.dart';
import '../../models/standing_entry.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/firestore_service.dart';
import '../../services/jolpica_f1_service.dart';
import '../../widgets/driver_portrait.dart';
import '../../widgets/series_toggle.dart';
import '../../widgets/team_logo_badge.dart';
import 'legend_detail_screen.dart';

class StandingsScreen extends StatefulWidget {
  final VoidCallback? onOpenProfile;
  final void Function(Map<String, dynamic> entry)? onOpenDetail;

  const StandingsScreen({
    super.key,
    this.onOpenProfile,
    this.onOpenDetail,
  });

  @override
  State<StandingsScreen> createState() => _StandingsScreenState();
}

enum _StandingsTab { drivers, teams, legends }

class _StandingsScreenState extends State<StandingsScreen> {
  bool _isF1Selected = true;
  _StandingsTab _activeTab = _StandingsTab.drivers;
  late final Future<List<StandingEntry>> _f1DriversFuture;
  late final Future<List<StandingEntry>> _f1ConstructorsFuture;

  @override
  void initState() {
    super.initState();
    _f1DriversFuture = JolpicaF1Service.instance.getDriverStandings();
    _f1ConstructorsFuture = JolpicaF1Service.instance.getConstructorStandings();
  }

  final _f1Drivers = const [
    {
      'pos': '01',
      'name': 'CHARLES LECLERC',
      'subtitle': 'Scuderia Ferrari HP',
      'pts': '151',
      'gap': 'LEADER',
      'stats': '3 Wins · 6 Podiums',
      'color': Color(0xFFE10600),
    },
    {
      'pos': '02',
      'name': 'LANDO NORRIS',
      'subtitle': 'McLaren Formula 1 Team',
      'pts': '138',
      'gap': '-13 PTS',
      'stats': '2 Wins · 5 Podiums',
      'color': Color(0xFFFF8000),
    },
    {
      'pos': '03',
      'name': 'MAX VERSTAPPEN',
      'subtitle': 'Oracle Red Bull Racing',
      'pts': '124',
      'gap': '-27 PTS',
      'stats': '2 Wins · 4 Podiums',
      'color': Color(0xFF3671C6),
    },
    {
      'pos': '04',
      'name': 'OSCAR PIASTRI',
      'subtitle': 'McLaren Formula 1 Team',
      'pts': '109',
      'gap': '-42 PTS',
      'stats': '1 Win · 4 Podiums',
      'color': Color(0xFFFF8000),
    },
  ];

  final _f1Teams = const [
    {
      'pos': '01',
      'name': 'SCUDERIA FERRARI HP',
      'subtitle': 'Leclerc · Hamilton',
      'pts': '258',
      'gap': 'LEADER',
      'stats': '4 Wins · 9 Podiums',
      'color': Color(0xFFE10600),
    },
    {
      'pos': '02',
      'name': 'MCLAREN F1 TEAM',
      'subtitle': 'Norris · Piastri',
      'pts': '247',
      'gap': '-11 PTS',
      'stats': '3 Wins · 9 Podiums',
      'color': Color(0xFFFF8000),
    },
    {
      'pos': '03',
      'name': 'RED BULL RACING',
      'subtitle': 'Verstappen · Tsunoda',
      'pts': '186',
      'gap': '-72 PTS',
      'stats': '2 Wins · 5 Podiums',
      'color': Color(0xFF3671C6),
    },
  ];

  final _motoRiders = const [
    {
      'pos': '01',
      'name': 'FRANCESCO BAGNAIA',
      'subtitle': 'Ducati Lenovo Team',
      'pts': '162',
      'gap': 'LEADER',
      'stats': '4 Wins · 6 Podiums',
      'color': Color(0xFFFF6B00),
    },
    {
      'pos': '02',
      'name': 'MARC MÁRQUEZ',
      'subtitle': 'Ducati Lenovo Team',
      'pts': '149',
      'gap': '-13 PTS',
      'stats': '3 Wins · 5 Podiums',
      'color': Color(0xFFFF6B00),
    },
    {
      'pos': '03',
      'name': 'JORGE MARTÍN',
      'subtitle': 'Aprilia Racing',
      'pts': '121',
      'gap': '-41 PTS',
      'stats': '1 Win · 4 Podiums',
      'color': Color(0xFF9CA3AF),
    },
  ];

  final _motoTeams = const [
    {
      'pos': '01',
      'name': 'DUCATI LENOVO TEAM',
      'subtitle': 'Bagnaia · Márquez',
      'pts': '311',
      'gap': 'LEADER',
      'stats': '7 Wins · 11 Podiums',
      'color': Color(0xFFFF6B00),
    },
    {
      'pos': '02',
      'name': 'APRILIA RACING',
      'subtitle': 'Martín · Bezzecchi',
      'pts': '194',
      'gap': '-117 PTS',
      'stats': '1 Win · 5 Podiums',
      'color': Color(0xFF9CA3AF),
    },
    {
      'pos': '03',
      'name': 'RED BULL KTM FACTORY',
      'subtitle': 'Binder · Acosta',
      'pts': '168',
      'gap': '-143 PTS',
      'stats': '0 Wins · 3 Podiums',
      'color': Color(0xFFFF8C42),
    },
  ];

  Widget _buildStandingsList(List<Map<String, dynamic>> items) {
    final isTeamTab = _activeTab == _StandingsTab.teams;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = items[index];
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.maxContentWidth,
            ),
            child: _StandingCard(
              pos: item['pos'] as String,
              name: item['name'] as String,
              subtitle: item['subtitle'] as String,
              pts: item['pts'] as String,
              gap: item['gap'] as String,
              stats: item['stats'] as String,
              stripeColor: item['color'] as Color,
              isLeader: index == 0,
              isTeamCard: isTeamTab,
              onDetailTap: () => widget.onOpenDetail?.call(item),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFirestoreStandingsFallback(
    String seriesKey,
    String categoryKey,
    List<Map<String, dynamic>> fallbackItems,
  ) {
    if (!FirebaseBootstrap.isInitialized) {
      return _buildStandingsList(fallbackItems);
    }
    return StreamBuilder<List<StandingEntry>>(
      stream: FirestoreService.instance.watchStandings(
        series: seriesKey,
        category: categoryKey,
      ),
      builder: (context, snapshot) {
        if (kDebugMode && snapshot.hasError) {
          debugPrint(
            '[StandingsScreen] Firestore error ($seriesKey/$categoryKey): ${snapshot.error}',
          );
        }
        final remote = snapshot.data;
        final items = (remote != null && remote.isNotEmpty)
            ? remote.map((e) => e.toCardMap()).toList()
            : fallbackItems;
        return _buildStandingsList(items);
      },
    );
  }

  Widget _buildLegendsList(String seriesKey) {
    final legends = MotorsportProfiles.legendsForSeries(seriesKey);
    final titleSuffix = seriesKey == 'f1' ? 'WDC' : 'WC';

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: legends.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final legend = legends[index];
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.maxContentWidth,
            ),
            child: _LegendCard(
              legend: legend,
              titleSuffix: titleSuffix,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => LegendDetailScreen(legend: legend),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeAccent =
        _isF1Selected ? AppColors.f1Red : AppColors.motoGpOrange;
    final isDriversTab = _activeTab == _StandingsTab.drivers;
    final fallbackItems = _isF1Selected
        ? (isDriversTab ? _f1Drivers : _f1Teams)
        : (isDriversTab ? _motoRiders : _motoTeams);
    final seriesKey = _isF1Selected ? 'f1' : 'motogp';
    final categoryKey = isDriversTab ? 'drivers' : 'teams';

    return SafeArea(
      child: Column(
        children: [
          // 1. Sticky Header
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
                            'STANDINGS',
                            style: GoogleFonts.rajdhani(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                '2026 Season',
                                style: AppTextStyles.bodySm(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withValues(
                                    alpha: 0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppColors.success.withValues(
                                      alpha: 0.4,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.success,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      'LIVE',
                                      style: AppTextStyles.labelSm(
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w600,
                                      ).copyWith(fontSize: 10),
                                    ),
                                  ],
                                ),
                              ),
                            ],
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

          // 2 & 3. Controls (Series Toggle + Drivers/Teams Pill Tabs)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  children: [
                    SeriesToggle(
                      isF1Selected: _isF1Selected,
                      onChanged: (val) => setState(() => _isF1Selected = val),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _SubTabButton(
                              label: _isF1Selected ? 'Drivers' : 'Riders',
                              isActive: _activeTab == _StandingsTab.drivers,
                              onTap: () => setState(
                                () => _activeTab = _StandingsTab.drivers,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: _SubTabButton(
                              label: 'Teams',
                              isActive: _activeTab == _StandingsTab.teams,
                              onTap: () => setState(
                                () => _activeTab = _StandingsTab.teams,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: _SubTabButton(
                              label: 'Legends',
                              isActive: _activeTab == _StandingsTab.legends,
                              onTap: () => setState(
                                () => _activeTab = _StandingsTab.legends,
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

          // 4. Standings Cards List (Legends OR Jolpica F1 -> Firestore -> Dummy)
          Expanded(
            child: _activeTab == _StandingsTab.legends
                ? _buildLegendsList(seriesKey)
                : (_isF1Selected
                    ? FutureBuilder<List<StandingEntry>>(
                        future: isDriversTab
                            ? _f1DriversFuture
                            : _f1ConstructorsFuture,
                        builder: (context, snapshot) {
                          final jolpica = snapshot.data;
                          if (jolpica != null && jolpica.isNotEmpty) {
                            return _buildStandingsList(
                              jolpica.map((e) => e.toCardMap()).toList(),
                            );
                          }
                          return _buildFirestoreStandingsFallback(
                            seriesKey,
                            categoryKey,
                            fallbackItems,
                          );
                        },
                      )
                    : _buildFirestoreStandingsFallback(
                        seriesKey,
                        categoryKey,
                        fallbackItems,
                      )),
          ),
        ],
      ),
    );
  }
}

class _SubTabButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _SubTabButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: isActive ? AppColors.textPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.labelMd(
            color: isActive ? AppColors.background : AppColors.textSecondary,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _StandingCard extends StatelessWidget {
  final String pos;
  final String name;
  final String subtitle;
  final String pts;
  final String gap;
  final String stats;
  final Color stripeColor;
  final bool isLeader;
  final bool isTeamCard;
  final VoidCallback? onDetailTap;

  const _StandingCard({
    required this.pos,
    required this.name,
    required this.subtitle,
    required this.pts,
    required this.gap,
    required this.stats,
    required this.stripeColor,
    required this.isLeader,
    this.isTeamCard = false,
    this.onDetailTap,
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
      child: Stack(
        children: [
          // Slanted team-color stripe on the right (Stitch -skew-x-12 style)
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            width: 82,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SlantedStripePainter(color: stripeColor),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 26, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 38,
                      child: Text(
                        pos,
                        style: GoogleFonts.rajdhani(
                          color: isLeader
                              ? AppColors.metallicGold
                              : AppColors.textSecondary,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          height: 1.0,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (isTeamCard) ...[
                      TeamLogoBadge(
                        teamName: name,
                        fallbackColor: stripeColor,
                        size: 40,
                        borderRadius: 10,
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.rajdhani(
                              color: AppColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 3),
                          if (isTeamCard)
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySm(
                                color: AppColors.textSecondary,
                              ),
                            )
                          else
                            Row(
                              children: [
                                TeamLogoBadge(
                                  teamName: subtitle,
                                  fallbackColor: stripeColor,
                                  size: 18,
                                  borderRadius: 5,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodySm(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          pts,
                          style: GoogleFonts.rajdhani(
                            color: AppColors.textPrimary,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'PTS',
                          style: AppTextStyles.labelSm(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ).copyWith(fontSize: 10),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          gap,
                          style: AppTextStyles.telemetrySm(
                            color: isLeader
                                ? AppColors.success
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isLeader
                              ? AppColors.metallicGold.withValues(alpha: 0.15)
                              : AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: isLeader
                                ? AppColors.metallicGold.withValues(alpha: 0.4)
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          stats,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSm(
                            color: isLeader
                                ? AppColors.metallicGold
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: AppColors.surfaceElevated,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: InkWell(
                        onTap: onDetailTap,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Text(
                            'View Detail >>>',
                            style: AppTextStyles.labelSm(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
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
}

class _SlantedStripePainter extends CustomPainter {
  final Color color;
  _SlantedStripePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final mainPaint = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;

    final accentPaint = Paint()
      ..color = color.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;

    final bgPath = Path()
      ..moveTo(w * 0.28, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final linePath = Path()
      ..moveTo(w * 0.78, 0)
      ..lineTo(w * 0.92, 0)
      ..lineTo(w * 0.64, h)
      ..lineTo(w * 0.50, h)
      ..close();

    canvas.drawPath(bgPath, mainPaint);
    canvas.drawPath(linePath, accentPaint);
  }

  @override
  bool shouldRepaint(covariant _SlantedStripePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _LegendCard extends StatelessWidget {
  final MotorsportLegend legend;
  final String titleSuffix;
  final VoidCallback onTap;

  const _LegendCard({
    required this.legend,
    required this.titleSuffix,
    required this.onTap,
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
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              DriverPortrait(
                name: legend.name,
                wikiTitle: legend.wikiTitle,
                accentColor: AppColors.metallicGold,
                size: 58,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.metallicGold.withValues(
                                alpha: 0.16,
                              ),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.metallicGold.withValues(
                                  alpha: 0.45,
                                ),
                              ),
                            ),
                            child: Text(
                              '${legend.titles}x WORLD CHAMPION',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelSm(
                                color: AppColors.metallicGold,
                                fontWeight: FontWeight.w700,
                              ).copyWith(fontSize: 9.5),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          legend.era,
                          style: AppTextStyles.telemetrySm(
                            color: AppColors.textSecondary,
                          ).copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      legend.name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.rajdhani(
                        color: AppColors.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '"${legend.nickname}" • ${legend.iconicTeam}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySm(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
