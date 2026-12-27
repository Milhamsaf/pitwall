import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/circuit_catalog.dart';
import '../../data/motogp_schedule.dart';
import '../../data/motorsport_profiles.dart';
import '../../data/team_catalog.dart';
import '../../l10n/app_strings.dart';
import '../../models/news_article.dart';
import '../../models/standing_entry.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/firestore_service.dart';
import '../../services/jolpica_f1_service.dart';
import '../../services/motorsport_news_service.dart';
import '../../services/user_preferences_service.dart';
import '../../widgets/circuit_image_card.dart';
import '../../widgets/country_flag.dart';
import '../../widgets/driver_portrait.dart';
import '../../widgets/pitwall_logo.dart';
import '../../widgets/series_toggle.dart';
import '../../widgets/team_logo_badge.dart';
import '../news/article_detail_screen.dart';
import '../news/paddock_news_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onOpenStandings;
  final VoidCallback? onOpenRace;
  final VoidCallback? onOpenProfile;

  const HomeScreen({
    super.key,
    this.onOpenStandings,
    this.onOpenRace,
    this.onOpenProfile,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isF1Selected = true;
  late final Future<JolpicaNextRace?> _f1NextRaceFuture;
  late final Future<List<StandingEntry>> _f1StandingsFuture;
  late final Future<List<NewsArticle>> _newsFuture;

  @override
  void initState() {
    super.initState();
    _f1NextRaceFuture = JolpicaF1Service.instance.getNextRace();
    _f1StandingsFuture = JolpicaF1Service.instance.getDriverStandings();
    _newsFuture = MotorsportNewsService.instance.getArticles(limit: 3);
  }

  final _f1Standings = const [
    {
      'pos': '01',
      'name': 'Max Verstappen',
      'team': 'Oracle Red Bull Racing',
      'pts': '437',
      'gap': 'LEADER',
      'color': Color(0xFF3671C6),
    },
    {
      'pos': '02',
      'name': 'Lando Norris',
      'team': 'McLaren Formula 1 Team',
      'pts': '374',
      'gap': '-63 PTS',
      'color': Color(0xFFFF8000),
    },
    {
      'pos': '03',
      'name': 'Charles Leclerc',
      'team': 'Scuderia Ferrari HP',
      'pts': '356',
      'gap': '-81 PTS',
      'color': Color(0xFFE10600),
    },
  ];

  final _motoStandings = const [
    {
      'pos': '01',
      'name': 'Marc Márquez',
      'team': 'Ducati Lenovo Team',
      'pts': '459',
      'gap': 'LEADER',
      'color': Color(0xFFCC0000),
    },
    {
      'pos': '02',
      'name': 'Marco Bezzecchi',
      'team': 'Aprilia Racing',
      'pts': '419',
      'gap': '-40 PTS',
      'color': Color(0xFF9CA3AF),
    },
    {
      'pos': '03',
      'name': 'Jorge Martín',
      'team': 'Aprilia Racing',
      'pts': '416',
      'gap': '-43 PTS',
      'color': Color(0xFF9CA3AF),
    },
  ];

  final _newsArticles = const [
    {
      'tag': 'F1',
      'category': 'Formula 1',
      'color': AppColors.f1Red,
      'timeAgo': '2h ago',
      'readTime': '4 min read',
      'title': 'Ferrari hints at late aero upgrade ahead of opening round',
      'summary':
          'Scuderia Ferrari engineers are preparing a revised floor and rear wing specification aimed at boosting mid-corner stability.',
      'icon': Icons.directions_car_filled_rounded,
    },
    {
      'tag': 'MOTOGP',
      'category': 'MotoGP',
      'color': AppColors.motoGpOrange,
      'timeAgo': '5h ago',
      'readTime': '3 min read',
      'title': 'Ducati sets early benchmark in final preseason session',
      'summary':
          'Factory riders topped both morning and afternoon timing sheets with consistent race-pace simulations.',
      'icon': Icons.two_wheeler_rounded,
    },
    {
      'tag': 'TECH',
      'category': 'Tech',
      'color': AppColors.textMuted,
      'timeAgo': '1d ago',
      'readTime': '5 min read',
      'title': 'What to watch: Tire strategy shifts for the new season',
      'summary':
          'Updated compound degradation profiles are expected to bring more aggressive undercut windows into play.',
      'icon': Icons.tune_rounded,
    },
  ];

  List<Map<String, dynamic>> _mapTop3Standings(List<StandingEntry> remote) {
    return remote.take(3).map((e) {
      return <String, dynamic>{
        'pos': e.pos.padLeft(2, '0'),
        'name': e.name,
        'team': e.subtitle,
        'pts': e.pts,
        'gap': e.gap.isNotEmpty ? e.gap : (e.order == 1 ? 'LEADER' : '—'),
        'color': e.color,
      };
    }).toList();
  }

  Widget _buildStandingsCard(List<Map<String, dynamic>> standings) {
    final isMoto = !_isF1Selected;
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Column(
        children: List.generate(standings.length, (index) {
          final item = standings[index];
          final isLast = index == standings.length - 1;
          final isLeader = index == 0;
          final teamName = (item['team'] as String?) ?? '';
          final teamInfo = TeamCatalog.findTeam(teamName, isMotoGP: isMoto);
          final stripeColor = teamInfo != null
              ? Color(teamInfo.colorValue)
              : ((item['color'] as Color?) ??
                  (isMoto ? AppColors.motoGpOrange : AppColors.f1Red));
          final pos = (item['pos'] as String?) ?? '0${index + 1}';
          final driverName = (item['name'] as String?) ?? '';
          final pts = (item['pts'] as String?) ?? '0';
          final gap = (item['gap'] as String?) ?? (isLeader ? 'LEADER' : '—');

          return InkWell(
            onTap: widget.onOpenStandings,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                border: isLast
                    ? null
                    : Border(
                        bottom: BorderSide(
                          color: AppColors.border.withValues(alpha: 0.65),
                          width: 1,
                        ),
                      ),
              ),
              child: Row(
                children: [
                  // Garis aksen warna tim di kiri
                  Container(
                    width: 3.5,
                    height: 34,
                    decoration: BoxDecoration(
                      color: stripeColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 24,
                    child: Text(
                      pos,
                      style: GoogleFonts.rajdhani(
                        color: isLeader
                            ? AppColors.metallicGold
                            : AppColors.textSecondary,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TeamLogoBadge(
                    teamName: teamName,
                    isMotoGP: isMoto,
                    fallbackColor: stripeColor,
                    size: 28,
                    borderRadius: 7,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          driverName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleMd(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          teamName,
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$pts PTS',
                        style: AppTextStyles.telemetryMd(
                          color: AppColors.textPrimary,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        gap,
                        style: AppTextStyles.telemetrySm(
                          color: isLeader
                              ? AppColors.success
                              : AppColors.textSecondary,
                        ).copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildFirestoreStandingsFallback(
    String seriesKey,
    List<Map<String, dynamic>> fallbackStandings,
  ) {
    if (!FirebaseBootstrap.isInitialized) {
      return _buildStandingsCard(fallbackStandings);
    }
    return StreamBuilder<List<StandingEntry>>(
      stream: FirestoreService.instance.watchStandings(
        series: seriesKey,
        category: 'drivers',
      ),
      builder: (context, snapshot) {
        if (kDebugMode && snapshot.hasError) {
          debugPrint(
            '[HomeScreen.standings] Firestore error ($seriesKey/drivers): ${snapshot.error}',
          );
        }
        final remote = snapshot.data;
        // Cegah seed Firestore lama (2025) menimpa klasemen akhir MotoGP 2026
        final useRemote = remote != null &&
            remote.isNotEmpty &&
            (seriesKey != 'motogp' || remote.length >= 15);
        final standings =
            useRemote ? _mapTop3Standings(remote) : fallbackStandings;
        return _buildStandingsCard(standings);
      },
    );
  }

  Widget _buildNewsList(List<Map<String, dynamic>> articles) {
    return Column(
      children: List.generate(articles.length, (index) {
        final article = articles[index];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index == articles.length - 1 ? 12 : 10,
          ),
          child: _NewsCard(
            tag: article['tag'] as String,
            tagColor: article['color'] as Color,
            timeAgo: article['timeAgo'] as String,
            title: article['title'] as String,
            icon: article['icon'] as IconData,
            imageUrl: article['imageUrl'] as String?,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ArticleDetailScreen(article: article),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildFirestoreNewsFallback() {
    if (!FirebaseBootstrap.isInitialized) {
      return _buildNewsList(_newsArticles);
    }
    return StreamBuilder<List<NewsArticle>>(
      stream: FirestoreService.instance.watchArticles(limit: 3),
      builder: (context, snapshot) {
        if (kDebugMode && snapshot.hasError) {
          debugPrint(
            '[HomeScreen.articles] Firestore error: ${snapshot.error}',
          );
        }
        final remote = snapshot.data;
        final articles = (remote != null && remote.isNotEmpty)
            ? remote.map((a) => a.toCardMap()).toList()
            : _newsArticles;
        return _buildNewsList(articles);
      },
    );
  }

  Widget _buildHeroSection() {
    final now = DateTime.now();
    final isMotoOffSeason = MotoGpSchedule.isSeasonCompleted(now);

    return FutureBuilder<JolpicaNextRace?>(
      future: _f1NextRaceFuture,
      builder: (context, nextSnap) {
        final next = nextSnap.data;
        final event = next?.event;
        final isF1OffSeason = (next?.raceDateTimeUtc == null &&
                now.isAfter(DateTime.utc(2026, 12, 8))) ||
            (event != null && event.status == 'COMPLETED');

        // Saat kedua seri sedang off-season (musim 2026 selesai), tampilkan
        // 1 Hero Card utama yang lebar & elegan — tidak lagi kartu kembar repetitif.
        if (isF1OffSeason && isMotoOffSeason) {
          return FutureBuilder<List<StandingEntry>>(
            future: _f1StandingsFuture,
            builder: (context, f1Snap) {
              final f1Leader = (f1Snap.data != null && f1Snap.data!.isNotEmpty)
                  ? f1Snap.data!.first
                  : null;
              final f1Summary = f1Leader != null
                  ? '${f1Leader.name} • ${f1Leader.subtitle} (${f1Leader.pts} PTS)'
                  : 'Max Verstappen • Oracle Red Bull Racing';

              return _OffSeasonRecapHeroCard(
                f1Summary: f1Summary,
                motoSummary: 'Marc Márquez • Ducati Lenovo (459 PTS)',
                onOpenArchive: widget.onOpenRace,
                onOpenStandings: widget.onOpenStandings,
              );
            },
          );
        }

        // Saat musim aktif, tampilkan kartu kembar UP NEXT dengan countdown
        final shortCircuit = event != null
            ? event.circuit.split(',').first.trim()
            : 'Albert Park';
        final motoRound = MotoGpSchedule.nextOrLatestRound(now);

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _UpNextCard(
                  badge: event != null ? 'F1 • ${event.round}' : 'F1 • ROUND 01',
                  city: (event != null && event.city.isNotEmpty)
                      ? event.city
                      : 'Melbourne, AU',
                  circuit: shortCircuit.isNotEmpty ? shortCircuit : 'Albert Park',
                  time: event != null ? 'SUN • ${event.time}' : 'SUN • 11:00 WIB',
                  countdown: next?.countdownLabel ?? 'RACE WEEK',
                  accentColor: AppColors.f1Red,
                  badgeBgColor: AppColors.f1RedContainer,
                  badgeTextColor: AppColors.onF1RedContainer,
                  countdownTextColor: AppColors.onF1Red,
                  circuitInfo: CircuitCatalog.resolve(
                    event != null
                        ? '${event.name} ${event.circuit}'
                        : 'Albert Park',
                  ),
                  onTap: widget.onOpenRace,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _UpNextCard(
                  badge: 'MOTOGP • ${motoRound.roundLabel}',
                  city: motoRound.city,
                  circuit: motoRound.circuitName,
                  time: 'SUN • ${motoRound.raceTimeWib}',
                  countdown: MotoGpSchedule.countdownLabel(motoRound, now),
                  accentColor: AppColors.motoGpOrange,
                  badgeBgColor: AppColors.motoGpOrangeContainer,
                  badgeTextColor: AppColors.onMotoGpOrangeContainer,
                  countdownTextColor: AppColors.onMotoGpOrange,
                  circuitInfo: CircuitCatalog.resolve(
                    motoRound.circuitName,
                    circuitId: motoRound.circuitId,
                  ),
                  onTap: widget.onOpenRace,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMyGarageQuickStrip() {
    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final f1Profile =
            MotorsportProfiles.findDriver(prefs.favoriteF1Driver);
        final motoProfile =
            MotorsportProfiles.findDriver(prefs.favoriteMotoRider);

        return Material(
          color: AppColors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.border),
          ),
          child: InkWell(
            onTap: widget.onOpenProfile,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        DriverPortrait(
                          name: prefs.favoriteF1Driver,
                          code: f1Profile?.code,
                          number: f1Profile?.number,
                          wikiTitle: f1Profile?.wikiTitle,
                          isF1: true,
                          accentColor: AppColors.f1Red,
                          size: 30,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'MY F1',
                                style: AppTextStyles.labelSm(
                                  color: AppColors.onF1RedContainer,
                                  fontWeight: FontWeight.w700,
                                ).copyWith(fontSize: 8.5),
                              ),
                              Text(
                                prefs.favoriteF1Driver,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleSm(
                                  color: AppColors.textPrimary,
                                ).copyWith(fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 26,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    color: AppColors.border,
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        DriverPortrait(
                          name: prefs.favoriteMotoRider,
                          code: motoProfile?.code,
                          number: motoProfile?.number,
                          wikiTitle: motoProfile?.wikiTitle,
                          isF1: false,
                          accentColor: AppColors.motoGpOrange,
                          size: 30,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'MY MOTOGP',
                                style: AppTextStyles.labelSm(
                                  color: AppColors.onMotoGpOrangeContainer,
                                  fontWeight: FontWeight.w700,
                                ).copyWith(fontSize: 8.5),
                              ),
                              Text(
                                prefs.favoriteMotoRider,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleSm(
                                  color: AppColors.textPrimary,
                                ).copyWith(fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final fallbackStandings = _isF1Selected ? _f1Standings : _motoStandings;
    final seriesKey = _isF1Selected ? 'f1' : 'motogp';

    return SafeArea(
      child: Column(
        children: [
          // 1. Compact Sticky Header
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
                      const PitWallLogo(iconSize: 24, fontSize: 19),
                      Material(
                        color: AppColors.surfaceElevated,
                        shape: CircleBorder(
                          side: BorderSide(
                            color: AppColors.primary.withValues(alpha: 0.65),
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
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 2. Hero Card (Off-Season Recap tunggal ATAU Up Next aktif)
                        _buildHeroSection(),

                        const SizedBox(height: 12),

                        // 3. My Garage Quick Strip
                        _buildMyGarageQuickStrip(),

                        const SizedBox(height: 16),

                        // 3b. Follow Favorites Carousel (4-Slide PageView + Dot Indicator)
                        _FollowFavoritesCarousel(
                          onManageGarage: widget.onOpenProfile,
                        ),

                        const SizedBox(height: 24),

                        // 4. Section: CHAMPIONSHIP STANDINGS
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const _SectionLabel(
                              title: 'CHAMPIONSHIP STANDINGS',
                            ),
                            GestureDetector(
                              onTap: widget.onOpenStandings,
                              child: Text(
                                'See All →',
                                style: AppTextStyles.labelSm(
                                  color: AppColors.onPrimaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        SeriesToggle(
                          isF1Selected: _isF1Selected,
                          onChanged: (val) =>
                              setState(() => _isF1Selected = val),
                        ),

                        const SizedBox(height: 10),

                        if (_isF1Selected)
                          FutureBuilder<List<StandingEntry>>(
                            future: _f1StandingsFuture,
                            builder: (context, snapshot) {
                              final jolpica = snapshot.data;
                              if (jolpica != null && jolpica.isNotEmpty) {
                                return _buildStandingsCard(
                                  _mapTop3Standings(jolpica),
                                );
                              }
                              return _buildFirestoreStandingsFallback(
                                seriesKey,
                                fallbackStandings,
                              );
                            },
                          )
                        else
                          _buildFirestoreStandingsFallback(
                            seriesKey,
                            fallbackStandings,
                          ),

                        const SizedBox(height: 24),

                        // 5. Section: PADDOCK NEWS
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const _SectionLabel(title: 'PADDOCK NEWS'),
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const PaddockNewsScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                'See All →',
                                style: AppTextStyles.labelSm(
                                  color: AppColors.onPrimaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        FutureBuilder<List<NewsArticle>>(
                          future: _newsFuture,
                          builder: (context, snapshot) {
                            final rss = snapshot.data;
                            if (rss != null && rss.isNotEmpty) {
                              return _buildNewsList(
                                rss.map((a) => a.toCardMap()).toList(),
                              );
                            }
                            return _buildFirestoreNewsFallback();
                          },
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

class _FollowFavoritesCarousel extends StatefulWidget {
  final VoidCallback? onManageGarage;

  const _FollowFavoritesCarousel({this.onManageGarage});

  @override
  State<_FollowFavoritesCarousel> createState() =>
      _FollowFavoritesCarouselState();
}

class _FollowFavoritesCarouselState extends State<_FollowFavoritesCarousel> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const _slideTitles = [
    'Top F1 Teams',
    'Top F1 Drivers',
    'Top MotoGP Teams',
    'Top MotoGP Riders',
  ];

  static const _topF1Teams = [
    'McLaren Formula 1 Team',
    'Scuderia Ferrari HP',
    'Oracle Red Bull Racing',
    'Mercedes-AMG PETRONAS',
  ];

  static const _topF1Drivers = [
    'Max Verstappen',
    'Lando Norris',
    'Charles Leclerc',
    'Lewis Hamilton',
  ];

  static const _topMotoTeams = [
    'Aprilia Racing',
    'Ducati Lenovo Team',
    'Trackhouse MotoGP Team',
    'Red Bull KTM Factory Racing',
  ];

  static const _topMotoRiders = [
    'Marc Márquez',
    'Marco Bezzecchi',
    'Jorge Martín',
    'Pedro Acosta',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _selectFavorite({
    required int slide,
    required String value,
  }) async {
    final uid = AuthService.instance.currentUser?.uid;
    await UserPreferencesService.instance.update(
      uid: uid,
      favoriteF1Team: slide == 0 ? value : null,
      favoriteF1Driver: slide == 1 ? value : null,
      favoriteMotoTeam: slide == 2 ? value : null,
      favoriteMotoRider: slide == 3 ? value : null,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$value disimpan ke My Garage'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final strings = AppStrings.of(prefs.language);

        return Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    strings.recommendedForYou,
                    style: AppTextStyles.labelSm(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ).copyWith(letterSpacing: 0.7),
                  ),
                  Text(
                    _slideTitles[_pageIndex],
                    style: AppTextStyles.telemetrySm(
                      color: _pageIndex < 2
                          ? AppColors.f1Red
                          : AppColors.motoGpOrange,
                    ).copyWith(fontSize: 10.5, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 220,
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _pageIndex = i),
                  children: [
                    _buildTeamSlide(
                      items: _topF1Teams,
                      isMotoGP: false,
                      selectedValue: prefs.favoriteF1Team,
                      slideIndex: 0,
                    ),
                    _buildDriverSlide(
                      items: _topF1Drivers,
                      isF1: true,
                      selectedValue: prefs.favoriteF1Driver,
                      slideIndex: 1,
                    ),
                    _buildTeamSlide(
                      items: _topMotoTeams,
                      isMotoGP: true,
                      selectedValue: prefs.favoriteMotoTeam,
                      slideIndex: 2,
                    ),
                    _buildDriverSlide(
                      items: _topMotoRiders,
                      isF1: false,
                      selectedValue: prefs.favoriteMotoRider,
                      slideIndex: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(4, (i) {
                      final active = i == _pageIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.only(right: 5),
                        width: active ? 18 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? (i < 2
                                  ? AppColors.f1Red
                                  : AppColors.motoGpOrange)
                              : AppColors.border,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                  GestureDetector(
                    onTap: widget.onManageGarage,
                    child: Text(
                      strings.manageInMyGarage,
                      style: AppTextStyles.labelSm(
                        color: AppColors.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ).copyWith(fontSize: 10.5),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTeamSlide({
    required List<String> items,
    required bool isMotoGP,
    required String selectedValue,
    required int slideIndex,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: items.map((teamName) {
        final isSelected =
            teamName.toLowerCase() == selectedValue.toLowerCase();
        return _FavoritePillRow(
          leading: TeamLogoBadge(
            teamName: teamName,
            isMotoGP: isMotoGP,
            size: 32,
            borderRadius: 8,
          ),
          title: teamName,
          isSelected: isSelected,
          onTap: () => _selectFavorite(slide: slideIndex, value: teamName),
        );
      }).toList(),
    );
  }

  Widget _buildDriverSlide({
    required List<String> items,
    required bool isF1,
    required String selectedValue,
    required int slideIndex,
  }) {
    final accent = isF1 ? AppColors.f1Red : AppColors.motoGpOrange;
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: items.map((driverName) {
        final profile = MotorsportProfiles.findDriver(driverName);
        final isSelected =
            driverName.toLowerCase() == selectedValue.toLowerCase();
        return _FavoritePillRow(
          leading: DriverPortrait(
            name: driverName,
            code: profile?.code,
            number: profile?.number,
            wikiTitle: profile?.wikiTitle,
            isF1: isF1,
            accentColor: accent,
            size: 32,
          ),
          title: profile != null
              ? '$driverName • #${profile.number}'
              : driverName,
          isSelected: isSelected,
          onTap: () => _selectFavorite(slide: slideIndex, value: driverName),
        );
      }).toList(),
    );
  }
}

class _FavoritePillRow extends StatelessWidget {
  final Widget leading;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _FavoritePillRow({
    required this.leading,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? AppColors.success.withValues(alpha: 0.12)
          : AppColors.surfaceLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(
          color: isSelected
              ? AppColors.success.withValues(alpha: 0.55)
              : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 7, 10, 7),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMd(
                    color: AppColors.textPrimary,
                  ).copyWith(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? AppColors.success
                      : AppColors.surfaceElevated,
                  border: Border.all(
                    color: isSelected ? AppColors.success : AppColors.border,
                  ),
                ),
                child: Icon(
                  isSelected ? Icons.check_rounded : Icons.add_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OffSeasonRecapHeroCard extends StatelessWidget {
  final String f1Summary;
  final String motoSummary;
  final VoidCallback? onOpenArchive;
  final VoidCallback? onOpenStandings;

  const _OffSeasonRecapHeroCard({
    required this.f1Summary,
    required this.motoSummary,
    this.onOpenArchive,
    this.onOpenStandings,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.f1Red.withValues(alpha: 0.16),
            AppColors.surface,
            AppColors.motoGpOrange.withValues(alpha: 0.14),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Dual-Series Accent Strip
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
            child: Container(
              height: 4,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.f1Red, AppColors.motoGpOrange],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    '2026 SEASON RECAP • OFF-SEASON',
                    style: AppTextStyles.labelSm(
                      color: AppColors.metallicGold,
                      fontWeight: FontWeight.w700,
                    ).copyWith(fontSize: 9.5, letterSpacing: 0.7),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'SEE YOU IN 2027',
                  style: GoogleFonts.rajdhani(
                    color: AppColors.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 12),
                // 2 Mini Leader Rows (F1 & MotoGP)
                _RecapLeaderRow(
                  seriesBadge: 'F1',
                  badgeColor: AppColors.f1Red,
                  summary: f1Summary,
                ),
                const SizedBox(height: 6),
                _RecapLeaderRow(
                  seriesBadge: 'MGP',
                  badgeColor: AppColors.motoGpOrange,
                  summary: motoSummary,
                ),
                const SizedBox(height: 14),
                // 2 Clear Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: OutlinedButton.icon(
                          onPressed: onOpenArchive,
                          icon: const Icon(Icons.history_rounded, size: 16),
                          label: Text(
                            '2026 Archive',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelMd(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppColors.surfaceLow,
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: ElevatedButton.icon(
                          onPressed: onOpenStandings,
                          icon: const Icon(Icons.emoji_events_rounded, size: 16),
                          label: Text(
                            'Final Standings',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelMd(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.f1Red,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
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

class _RecapLeaderRow extends StatelessWidget {
  final String seriesBadge;
  final Color badgeColor;
  final String summary;

  const _RecapLeaderRow({
    required this.seriesBadge,
    required this.badgeColor,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            padding: const EdgeInsets.symmetric(vertical: 2),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: badgeColor.withValues(alpha: 0.55)),
            ),
            child: Text(
              seriesBadge,
              style: AppTextStyles.labelSm(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ).copyWith(fontSize: 9.5),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              summary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySm(
                color: AppColors.textPrimary,
              ).copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;
  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTextStyles.headlineSm(color: AppColors.textPrimary),
    );
  }
}

class _UpNextCard extends StatelessWidget {
  final String badge;
  final String city;
  final String circuit;
  final String time;
  final String countdown;
  final Color accentColor;
  final Color badgeBgColor;
  final Color badgeTextColor;
  final Color countdownTextColor;
  final CircuitInfo circuitInfo;
  final VoidCallback? onTap;

  const _UpNextCard({
    required this.badge,
    required this.city,
    required this.circuit,
    required this.time,
    required this.countdown,
    required this.accentColor,
    required this.badgeBgColor,
    required this.badgeTextColor,
    required this.countdownTextColor,
    required this.circuitInfo,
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 4, color: accentColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBgColor,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            badge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelSm(
                              color: badgeTextColor,
                              fontWeight: FontWeight.w600,
                            ).copyWith(fontSize: 10),
                          ),
                        ),
                        const SizedBox(height: 10),
                        CircuitVisual(
                          circuit: circuitInfo,
                          accentColor: accentColor,
                          height: 68,
                          borderRadius: 12,
                          showBottomGradient: true,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            CountryFlag(
                              countryOrQuery: circuitInfo.countryCode.isNotEmpty
                                  ? circuitInfo.countryCode
                                  : city,
                              width: 18,
                              height: 12,
                              borderRadius: 3,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                city,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleMd(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          circuit,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySm(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          time,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.telemetrySm(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        countdown,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.telemetrySm(
                          color: countdownTextColor,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewsCard extends StatelessWidget {
  final String tag;
  final Color tagColor;
  final String timeAgo;
  final String title;
  final IconData icon;
  final String? imageUrl;
  final VoidCallback? onTap;

  const _NewsCard({
    required this.tag,
    required this.tagColor,
    required this.timeAgo,
    required this.title,
    required this.icon,
    this.imageUrl,
    this.onTap,
  });

  Widget _buildFallbackThumb() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tagColor.withValues(alpha: 0.24),
            AppColors.surfaceElevated,
          ],
        ),
      ),
      child: Icon(icon, color: tagColor, size: 26),
    );
  }

  @override
  Widget build(BuildContext context) {
    final upperTag = tag.toUpperCase();
    final isF1 = upperTag == 'F1';
    final isMotoGp = upperTag == 'MOTOGP';
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;

    final Color pillBg;
    final Color pillText;
    final Color? pillBorder;

    if (isF1) {
      pillBg = AppColors.f1Red;
      pillText = AppColors.onF1Red;
      pillBorder = null;
    } else if (isMotoGp) {
      pillBg = AppColors.motoGpOrange;
      pillText = AppColors.onMotoGpOrange;
      pillBorder = null;
    } else {
      pillBg = AppColors.surfaceHighest;
      pillText = AppColors.textSecondary;
      pillBorder = AppColors.outline;
    }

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
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              if (hasImage)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: Image.network(
                      imageUrl!.trim(),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _buildFallbackThumb(),
                    ),
                  ),
                )
              else
                _buildFallbackThumb(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: pillBg,
                            borderRadius: BorderRadius.circular(999),
                            border: pillBorder != null
                                ? Border.all(color: pillBorder)
                                : null,
                          ),
                          child: Text(
                            upperTag,
                            style: AppTextStyles.labelSm(
                              color: pillText,
                              fontWeight: FontWeight.w700,
                            ).copyWith(fontSize: 9.5),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          timeAgo,
                          style: AppTextStyles.telemetrySm(
                            color: AppColors.textSecondary,
                          ).copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSm(
                        color: AppColors.textPrimary,
                      ).copyWith(height: 1.25),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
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
