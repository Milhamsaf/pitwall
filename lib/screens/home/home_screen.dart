import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/circuit_catalog.dart';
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
import '../../widgets/driver_portrait.dart';
import '../../widgets/pitwall_logo.dart';
import '../../widgets/series_toggle.dart';
import '../../widgets/team_logo_badge.dart';
import '../../widgets/user_avatar_badge.dart';
import '../hub/series_hub_screen.dart';
import '../news/article_detail_screen.dart';
import '../news/paddock_news_screen.dart';
import '../standings/driver_detail_screen.dart';
import '../standings/team_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onOpenStandings;
  final VoidCallback? onOpenRace;
  final VoidCallback? onOpenHub;
  final VoidCallback? onOpenProfile;

  const HomeScreen({
    super.key,
    this.onOpenStandings,
    this.onOpenRace,
    this.onOpenHub,
    this.onOpenProfile,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isF1Selected = true;
  late final Future<List<StandingEntry>> _f1StandingsFuture;
  late final Future<List<NewsArticle>> _newsFuture;

  @override
  void initState() {
    super.initState();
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
    return FutureBuilder<List<StandingEntry>>(
      future: _f1StandingsFuture,
      builder: (context, f1Snap) {
        final f1Leader = (f1Snap.data != null && f1Snap.data!.isNotEmpty)
            ? f1Snap.data!.first
            : null;
        final f1Summary = f1Leader != null
            ? '${f1Leader.name} (${f1Leader.pts} PTS)'
            : 'Max Verstappen (437 PTS)';

        return _HomeHighlightBannerCarousel(
          f1Summary: f1Summary,
          motoSummary: 'Marc Márquez (459 PTS)',
          onOpenRace: widget.onOpenRace,
          onOpenStandings: widget.onOpenStandings,
          onOpenHub: widget.onOpenHub ??
              () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SeriesHubScreen(
                      onOpenRace: widget.onOpenRace,
                      onOpenStandings: widget.onOpenStandings,
                      onOpenProfile: widget.onOpenProfile,
                    ),
                  ),
                );
              },
          onOpenProfile: widget.onOpenProfile,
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
                      UserAvatarBadge(
                        size: 36,
                        borderColor: _isF1Selected
                            ? AppColors.f1Red
                            : AppColors.motoGpOrange,
                        onTap: widget.onOpenProfile,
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

                        const SizedBox(height: 22),

                        // 4b. Disarankan untuk Anda / Suggested for You (Selalu tampil permanen & offline-first)
                        _FollowFavoritesCarousel(
                          onManageGarage: widget.onOpenProfile,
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

class _CarouselDragBehavior extends MaterialScrollBehavior {
  const _CarouselDragBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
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
    'F1 Teams',
    'F1 Drivers',
    'MotoGP Teams',
    'MotoGP Riders',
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

  void _goToPage(int target) {
    final clamped = target.clamp(0, 3);
    if (clamped == _pageIndex) return;
    _pageController.animateToPage(
      clamped,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _selectFavorite({
    required int slide,
    required String value,
  }) async {
    final uid = AuthService.instance.currentUser?.uid;
    try {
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
    } on ProfileSyncException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal sinkronisasi My Garage ke Firestore: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  void _openTeamDetail(String teamName, {required bool isMotoGP}) {
    final team = TeamCatalog.findTeam(teamName, isMotoGP: isMotoGP);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TeamDetailScreen(
          entry: {
            'pos': '01',
            'name': (team?.name ?? teamName).toUpperCase(),
            'subtitle': team?.riders2026.join(' · ') ?? '',
            'pts': '—',
            'gap': '2026 Grid',
            'stats': team?.worldTitles ?? '',
            'color': team != null
                ? Color(team.colorValue)
                : (isMotoGP ? AppColors.motoGpOrange : AppColors.f1Red),
          },
          isMotoGP: isMotoGP,
        ),
      ),
    );
  }

  void _openDriverDetail(String driverName, {required bool isF1}) {
    final profile = MotorsportProfiles.findDriver(driverName);
    final team = TeamCatalog.allTeams.where((t) {
      if (t.series != (isF1 ? 'f1' : 'motogp')) return false;
      return t.riders2026.any(
        (r) => r.toLowerCase() == driverName.toLowerCase(),
      );
    }).firstOrNull;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DriverDetailScreen(
          entry: {
            'pos': '—',
            'code': profile?.code ?? '',
            'name': (profile?.name ?? driverName).toUpperCase(),
            'subtitle': team?.name ?? (isF1 ? 'Formula 1' : 'MotoGP'),
            'pts': '—',
            'gap': '2026 Grid',
            'wins': 0,
            'podiums': 0,
            'color': team != null
                ? Color(team.colorValue)
                : (isF1 ? AppColors.f1Red : AppColors.motoGpOrange),
            'isMotoGP': !isF1,
            'series': isF1 ? 'f1' : 'motogp',
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final strings = AppStrings.of(prefs.language);
        final activeAccent =
            _pageIndex < 2 ? AppColors.f1Red : AppColors.motoGpOrange;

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
              // Header: Star Icon + Title + Active Slide Label + Mouse Nav Arrows
              Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.metallicGold,
                    size: 16,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      strings.recommendedForYou,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMd(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: activeAccent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: activeAccent.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      _slideTitles[_pageIndex],
                      style: AppTextStyles.telemetrySm(
                        color: AppColors.textPrimary,
                      ).copyWith(fontSize: 9.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 4),
                  _MiniArrowBtn(
                    icon: Icons.chevron_left_rounded,
                    enabled: _pageIndex > 0,
                    onTap: () => _goToPage(_pageIndex - 1),
                  ),
                  _MiniArrowBtn(
                    icon: Icons.chevron_right_rounded,
                    enabled: _pageIndex < 3,
                    onTap: () => _goToPage(_pageIndex + 1),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 4-Slide PageView (Mouse + Touch swipe supported)
              SizedBox(
                height: 238,
                child: ScrollConfiguration(
                  behavior: const _CarouselDragBehavior(),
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
              ),

              const SizedBox(height: 10),

              // Footer: Dot Indicator + Personalize My Garage link
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(4, (i) {
                      final active = i == _pageIndex;
                      return GestureDetector(
                        onTap: () => _goToPage(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(right: 5),
                          width: active ? 20 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: active
                                ? (i < 2
                                    ? AppColors.f1Red
                                    : AppColors.motoGpOrange)
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      );
                    }),
                  ),
                  Flexible(
                    child: GestureDetector(
                      onTap: widget.onManageGarage,
                      child: Text(
                        strings.manageInMyGarage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelSm(
                          color: AppColors.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ).copyWith(fontSize: 10.5),
                      ),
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
          onOpenDetail: () => _openTeamDetail(teamName, isMotoGP: isMotoGP),
          onToggleFavorite: () =>
              _selectFavorite(slide: slideIndex, value: teamName),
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
          onOpenDetail: () => _openDriverDetail(driverName, isF1: isF1),
          onToggleFavorite: () =>
              _selectFavorite(slide: slideIndex, value: driverName),
        );
      }).toList(),
    );
  }
}

class _MiniArrowBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _MiniArrowBtn({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? AppColors.textPrimary : AppColors.border,
        ),
      ),
    );
  }
}

class _FavoritePillRow extends StatelessWidget {
  final Widget leading;
  final String title;
  final bool isSelected;
  final VoidCallback onOpenDetail;
  final VoidCallback onToggleFavorite;

  const _FavoritePillRow({
    required this.leading,
    required this.title,
    required this.isSelected,
    required this.onOpenDetail,
    required this.onToggleFavorite,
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
        onTap: onOpenDetail,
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
              InkWell(
                onTap: onToggleFavorite,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  width: 28,
                  height: 28,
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeHighlightBannerCarousel extends StatefulWidget {
  final String f1Summary;
  final String motoSummary;
  final VoidCallback? onOpenRace;
  final VoidCallback? onOpenStandings;
  final VoidCallback? onOpenHub;
  final VoidCallback? onOpenProfile;

  const _HomeHighlightBannerCarousel({
    required this.f1Summary,
    required this.motoSummary,
    this.onOpenRace,
    this.onOpenStandings,
    this.onOpenHub,
    this.onOpenProfile,
  });

  @override
  State<_HomeHighlightBannerCarousel> createState() =>
      _HomeHighlightBannerCarouselState();
}

class _HomeHighlightBannerCarouselState
    extends State<_HomeHighlightBannerCarousel>
    with SingleTickerProviderStateMixin {
  static const int _slideCount = 5;
  static const Duration _autoSlideDuration = Duration(seconds: 5);

  late final PageController _pageController;
  late final AnimationController _progressController;
  int _currentIndex = 0;
  bool _isUserInteracting = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _progressController = AnimationController(
      vsync: this,
      duration: _autoSlideDuration,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed &&
            mounted &&
            !_isUserInteracting) {
          final next = (_currentIndex + 1) % _slideCount;
          _pageController.animateToPage(
            next,
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
          );
        }
      });
    _progressController.forward();
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _pauseAutoSlide() {
    _isUserInteracting = true;
    _progressController.stop();
  }

  void _resumeAutoSlide() {
    if (!mounted) return;
    _isUserInteracting = false;
    if (_progressController.value >= 1.0) {
      _progressController.forward(from: 0.0);
    } else {
      _progressController.forward();
    }
  }

  void _onPageChanged(int index) {
    setState(() => _currentIndex = index);
    _progressController.value = 0.0;
    if (!_isUserInteracting) {
      _progressController.forward(from: 0.0);
    }
  }

  void _jumpToSlide(int index) {
    if (index == _currentIndex) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  Color _accentForSlide(int index) {
    switch (index) {
      case 0:
        return AppColors.f1Red;
      case 1:
        return AppColors.f1Red;
      case 2:
        return AppColors.motoGpOrange;
      case 3:
        return AppColors.metallicGold;
      default:
        return AppColors.f1Red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final strings = AppStrings.of(prefs.language);
        final activeAccent = _accentForSlide(_currentIndex);

        return Listener(
          onPointerDown: (_) => _pauseAutoSlide(),
          onPointerUp: (_) => _resumeAutoSlide(),
          onPointerCancel: (_) => _resumeAutoSlide(),
          child: Container(
            height: 186,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.34),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: activeAccent.withValues(alpha: 0.10),
                  blurRadius: 20,
                  spreadRadius: -4,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: Stack(
                children: [
                  // 5-Slide Swipeable PageView (Touch + Mouse Drag)
                  Positioned.fill(
                    child: ScrollConfiguration(
                      behavior: const _CarouselDragBehavior(),
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: _slideCount,
                        onPageChanged: _onPageChanged,
                        itemBuilder: (context, index) {
                          switch (index) {
                            case 0:
                              return _buildSlide1Recap(strings);
                            case 1:
                              return _buildSlide2RaceCenter(strings);
                            case 2:
                              return _buildSlide3SeriesHub(strings);
                            case 3:
                              return _buildSlide4MyGarage(strings, prefs);
                            default:
                              return _buildSlide5FastFacts(strings);
                          }
                        },
                      ),
                    ),
                  ),

                  // Soft Top Edge Highlight Rim
                  Positioned(
                    top: 3,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: Container(
                        height: 1,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.04),
                              Colors.white.withValues(alpha: 0.22),
                              Colors.white.withValues(alpha: 0.04),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Thin Animated Progress Bar at Top Edge
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 3,
                      color: Colors.white.withValues(alpha: 0.10),
                      child: AnimatedBuilder(
                        animation: _progressController,
                        builder: (context, _) {
                          return FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor:
                                _progressController.value.clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    activeAccent,
                                    AppColors.motoGpOrange,
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Bottom-Center Dot Indicators
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 8,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_slideCount, (i) {
                        final active = i == _currentIndex;
                        return GestureDetector(
                          onTap: () => _jumpToSlide(i),
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 3,
                              vertical: 2,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              width: active ? 18 : 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: active
                                    ? activeAccent
                                    : Colors.white.withValues(alpha: 0.34),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Slide 1: 2026 Season Recap (Champion Duo Portraits + Team Badges on right)
  Widget _buildSlide1Recap(AppStrings strings) {
    final antonelliProfile =
        MotorsportProfiles.findDriver('Andrea Kimi Antonelli') ??
            MotorsportProfiles.findDriver('Kimi Antonelli');
    final marquezProfile = MotorsportProfiles.findDriver('Marc Márquez');

    return _BannerDecoratedSurface(
      gradientColors: [
        AppColors.f1Red.withValues(alpha: 0.24),
        AppColors.surface,
        AppColors.motoGpOrange.withValues(alpha: 0.22),
      ],
      spotlightColor: AppColors.metallicGold,
      stripeColor: AppColors.f1Red,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 13, 12, 24),
        child: Row(
          children: [
            // Left ~58%: Recap text + 2 compact CTA buttons
            Expanded(
              flex: 58,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BannerPillBadge(
                    text: strings.bannerRecapBadge,
                    textColor: AppColors.metallicGold,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    strings.seeYouIn2027,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.rajdhani(
                      color: AppColors.textPrimary,
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 7),
                  _CompactRecapRow(
                    badge: 'F1',
                    badgeColor: AppColors.f1Red,
                    summary: widget.f1Summary,
                  ),
                  const SizedBox(height: 4),
                  _CompactRecapRow(
                    badge: 'MGP',
                    badgeColor: AppColors.motoGpOrange,
                    summary: widget.motoSummary,
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Flexible(
                        child: _CompactBannerButton(
                          label: strings.bannerFinalStandingsBtn,
                          icon: Icons.emoji_events_rounded,
                          filled: true,
                          accentColor: AppColors.f1Red,
                          onTap: widget.onOpenStandings,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: _CompactBannerButton(
                          label: strings.bannerArchiveBtn,
                          icon: Icons.history_rounded,
                          filled: false,
                          accentColor: AppColors.textPrimary,
                          onTap: widget.onOpenRace,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Right ~42%: Sharp Overlapping Champion Portraits + Local Team Badges
            Expanded(
              flex: 42,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 126,
                    height: 98,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        // Golden aura halo behind champion portraits
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppColors.metallicGold.withValues(alpha: 0.34),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        // Left Champion: Andrea Kimi Antonelli (F1 + Mercedes)
                        Positioned(
                          left: 2,
                          top: 4,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(2.5),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.surface,
                                  border: Border.all(
                                    color: AppColors.f1Red,
                                    width: 2.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.f1Red
                                          .withValues(alpha: 0.35),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: DriverPortrait(
                                  name: 'Andrea Kimi Antonelli',
                                  code: antonelliProfile?.code ?? 'ANT',
                                  number: antonelliProfile?.number ?? '12',
                                  wikiTitle: antonelliProfile?.wikiTitle ??
                                      'Andrea_Kimi_Antonelli',
                                  isF1: true,
                                  accentColor: AppColors.f1Red,
                                  size: 62,
                                ),
                              ),
                              const Positioned(
                                left: -3,
                                bottom: -3,
                                child: TeamLogoBadge(
                                  teamName: 'Mercedes-AMG PETRONAS',
                                  isMotoGP: false,
                                  size: 22,
                                  borderRadius: 7,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Right Champion: Marc Márquez (MotoGP + Ducati)
                        Positioned(
                          right: 2,
                          bottom: 2,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(2.5),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.surface,
                                  border: Border.all(
                                    color: AppColors.motoGpOrange,
                                    width: 2.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.motoGpOrange
                                          .withValues(alpha: 0.35),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: DriverPortrait(
                                  name: 'Marc Márquez',
                                  code: marquezProfile?.code ?? 'MM93',
                                  number: marquezProfile?.number ?? '93',
                                  wikiTitle: marquezProfile?.wikiTitle ??
                                      'Marc_Márquez',
                                  isF1: false,
                                  accentColor: AppColors.motoGpOrange,
                                  size: 64,
                                ),
                              ),
                              const Positioned(
                                right: -3,
                                bottom: -3,
                                child: TeamLogoBadge(
                                  teamName: 'Ducati Lenovo Team',
                                  isMotoGP: true,
                                  size: 22,
                                  borderRadius: 7,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.metallicGold.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.metallicGold.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      '2026 CHAMPIONS',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.telemetrySm(
                        color: AppColors.metallicGold,
                      ).copyWith(
                        fontSize: 8.2,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Slide 2: Live Race Center & Track Incidents (Tilted CircuitVisual + 2 Chips)
  Widget _buildSlide2RaceCenter(AppStrings strings) {
    final circuit =
        CircuitCatalog.byId['suzuka'] ?? CircuitCatalog.defaultCircuit;
    return _HighlightSlideFrame(
      gradientColors: [
        AppColors.f1Red.withValues(alpha: 0.24),
        AppColors.surface,
        const Color(0xFF132445),
      ],
      spotlightColor: AppColors.f1Red,
      stripeColor: AppColors.f1Red,
      badgeText: 'RACE CENTER • TELEMETRY',
      badgeColor: AppColors.f1Red,
      title: strings.bannerRaceTitle,
      subtitle: strings.bannerRaceSubtitle,
      ctaLabel: strings.bannerRaceCta,
      ctaColor: AppColors.f1Red,
      onTap: widget.onOpenRace,
      rightVisual: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Transform.rotate(
            angle: -0.07, // ~ -4 degrees
            child: Container(
              width: 118,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.22),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.38),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: CircuitVisual(
                circuit: circuit,
                accentColor: AppColors.f1Red,
                height: 76,
                borderRadius: 11,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            alignment: WrapAlignment.center,
            children: [
              _MiniTelemetryChip(
                label: 'SAFETY CAR',
                color: AppColors.metallicGold,
              ),
              const _MiniTelemetryChip(
                label: 'FASTEST LAP',
                color: Color(0xFFA855F7),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Slide 3: Explore Series Hub (Tilted Dark Glass Capsule with 6 Local Team Logos)
  Widget _buildSlide3SeriesHub(AppStrings strings) {
    return _HighlightSlideFrame(
      gradientColors: [
        AppColors.motoGpOrange.withValues(alpha: 0.22),
        AppColors.surface,
        const Color(0xFF102242),
      ],
      spotlightColor: AppColors.motoGpOrange,
      stripeColor: AppColors.motoGpOrange,
      badgeText: 'SERIES HUB • 2026',
      badgeColor: AppColors.motoGpOrange,
      title: strings.bannerHubTitle,
      subtitle: strings.bannerHubSubtitle,
      ctaLabel: strings.bannerHubCta,
      ctaColor: AppColors.motoGpOrange,
      onTap: widget.onOpenHub,
      rightVisual: Transform.rotate(
        angle: 0.055,
        child: Container(
          width: 122,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.surfaceLow.withValues(alpha: 0.90),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.36),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TeamLogoBadge(
                    teamName: 'McLaren Formula 1 Team',
                    isMotoGP: false,
                    size: 32,
                    borderRadius: 8,
                  ),
                  TeamLogoBadge(
                    teamName: 'Scuderia Ferrari HP',
                    isMotoGP: false,
                    size: 32,
                    borderRadius: 8,
                  ),
                  TeamLogoBadge(
                    teamName: 'Oracle Red Bull Racing',
                    isMotoGP: false,
                    size: 32,
                    borderRadius: 8,
                  ),
                ],
              ),
              SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TeamLogoBadge(
                    teamName: 'Ducati Lenovo Team',
                    isMotoGP: true,
                    size: 32,
                    borderRadius: 8,
                  ),
                  TeamLogoBadge(
                    teamName: 'Aprilia Racing',
                    isMotoGP: true,
                    size: 32,
                    borderRadius: 8,
                  ),
                  TeamLogoBadge(
                    teamName: 'Red Bull KTM Factory Racing',
                    isMotoGP: true,
                    size: 32,
                    borderRadius: 8,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Slide 4: Personalize My Garage (Glassmorphism Paddock Pass Preview Card)
  Widget _buildSlide4MyGarage(AppStrings strings, PitWallPreferences prefs) {
    final f1Profile = MotorsportProfiles.findDriver(prefs.favoriteF1Driver);
    final motoProfile = MotorsportProfiles.findDriver(prefs.favoriteMotoRider);

    return _HighlightSlideFrame(
      gradientColors: [
        AppColors.metallicGold.withValues(alpha: 0.18),
        AppColors.surface,
        AppColors.f1Red.withValues(alpha: 0.16),
      ],
      spotlightColor: AppColors.metallicGold,
      stripeColor: AppColors.metallicGold,
      badgeText: 'MY GARAGE • PROFILE',
      badgeColor: AppColors.metallicGold,
      title: strings.bannerGarageTitle,
      subtitle: strings.bannerGarageSubtitle,
      ctaLabel: strings.bannerGarageCta,
      ctaColor: AppColors.metallicGold,
      ctaTextColor: const Color(0xFF0A0F1C),
      onTap: widget.onOpenProfile,
      rightVisual: Transform.rotate(
        angle: -0.035,
        child: Container(
          width: 124,
          decoration: BoxDecoration(
            color: AppColors.surfaceLow.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.38),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Paddock Pass Strip
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(14),
                  ),
                  gradient: LinearGradient(
                    colors: [
                      AppColors.f1Red.withValues(alpha: 0.85),
                      AppColors.motoGpOrange.withValues(alpha: 0.85),
                    ],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'PADDOCK PASS',
                      style: AppTextStyles.telemetrySm(
                        color: Colors.white,
                      ).copyWith(
                        fontSize: 7.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const Icon(
                      Icons.verified_rounded,
                      size: 10,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 7, 8, 8),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(1.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.f1Red,
                              width: 1.5,
                            ),
                          ),
                          child: DriverPortrait(
                            name: prefs.favoriteF1Driver,
                            code: f1Profile?.code,
                            number: f1Profile?.number,
                            wikiTitle: f1Profile?.wikiTitle,
                            isF1: true,
                            accentColor: AppColors.f1Red,
                            size: 36,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.all(1.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.motoGpOrange,
                              width: 1.5,
                            ),
                          ),
                          child: DriverPortrait(
                            name: prefs.favoriteMotoRider,
                            code: motoProfile?.code,
                            number: motoProfile?.number,
                            wikiTitle: motoProfile?.wikiTitle,
                            isF1: false,
                            accentColor: AppColors.motoGpOrange,
                            size: 36,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      prefs.favoriteF1Driver.split(' ').last,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSm(
                        color: AppColors.textPrimary,
                      ).copyWith(fontSize: 10.5, height: 1.1),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _MiniTelemetryChip(
                          label: 'F1',
                          color: AppColors.f1Red,
                        ),
                        const SizedBox(width: 4),
                        _MiniTelemetryChip(
                          label: 'MOTOGP',
                          color: AppColors.motoGpOrange,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Slide 5: PitWall Fast Facts (Large pitwall_icon.png with Neon Red-Orange Glow)
  Widget _buildSlide5FastFacts(AppStrings strings) {
    return _HighlightSlideFrame(
      gradientColors: [
        const Color(0xFF0A1429),
        AppColors.f1Red.withValues(alpha: 0.20),
        AppColors.motoGpOrange.withValues(alpha: 0.20),
      ],
      spotlightColor: AppColors.f1Red,
      stripeColor: AppColors.motoGpOrange,
      badgeText: strings.bannerFactsBadge,
      badgeColor: AppColors.f1Red,
      title: strings.bannerFactsTitle,
      subtitle: strings.bannerFactsSubtitle,
      ctaLabel: strings.bannerFactsCta,
      ctaColor: AppColors.f1Red,
      onTap: widget.onOpenStandings,
      rightVisual: Container(
        width: 108,
        height: 108,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.f1Red, AppColors.motoGpOrange],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.f1Red.withValues(alpha: 0.45),
              blurRadius: 22,
              spreadRadius: 1,
              offset: const Offset(-4, 0),
            ),
            BoxShadow(
              color: AppColors.motoGpOrange.withValues(alpha: 0.40),
              blurRadius: 22,
              spreadRadius: 1,
              offset: const Offset(4, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.asset(
            'assets/branding/pitwall_icon.png',
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

/// Lapisan latar belakang anti-polos untuk setiap slide banner:
/// gradien dasar + radial spotlight di sisi kanan + pola racing stripes & checkered flag tipis.
class _BannerDecoratedSurface extends StatelessWidget {
  final List<Color> gradientColors;
  final Color spotlightColor;
  final Color stripeColor;
  final Widget child;

  const _BannerDecoratedSurface({
    required this.gradientColors,
    required this.spotlightColor,
    required this.stripeColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
      ),
      child: Stack(
        children: [
          // Radial spotlight glow behind right-side visual
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.76, 0.02),
                    radius: 0.72,
                    colors: [
                      spotlightColor.withValues(alpha: 0.24),
                      spotlightColor.withValues(alpha: 0.05),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          // CustomPainter: diagonal racing stripes + tilted checkered flag texture
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _BannerBackdropPainter(accentColor: stripeColor),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _BannerBackdropPainter extends CustomPainter {
  final Color accentColor;

  const _BannerBackdropPainter({required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Diagonal racing stripes / speed lines
    final stripeBandPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..style = PaintingStyle.fill;

    final bandPath = Path()
      ..moveTo(size.width * 0.42, 0)
      ..lineTo(size.width * 0.56, 0)
      ..lineTo(size.width * 0.40, size.height)
      ..lineTo(size.width * 0.26, size.height)
      ..close();
    canvas.drawPath(bandPath, stripeBandPaint);

    final speedLinePaint = Paint()
      ..color = accentColor.withValues(alpha: 0.14)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 3; i++) {
      final dx = size.width * (0.48 + i * 0.035);
      canvas.drawLine(
        Offset(dx, 0),
        Offset(dx - size.height * 0.45, size.height),
        speedLinePaint,
      );
    }

    // 2. Subtle tilted checkered flag pattern at top-right corner
    canvas.save();
    canvas.translate(size.width - 78, -6);
    canvas.rotate(0.18);
    const cell = 11.0;
    const cols = 7;
    const rows = 5;
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if ((r + c).isEven) {
          final fade = (1.0 - (r / rows)) * 0.085;
          final checkPaint = Paint()
            ..color = Colors.white.withValues(alpha: fade.clamp(0.02, 0.09));
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell, cell),
            checkPaint,
          );
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BannerBackdropPainter oldDelegate) {
    return oldDelegate.accentColor != accentColor;
  }
}

class _MiniTelemetryChip extends StatelessWidget {
  final String label;
  final Color color;

  const _MiniTelemetryChip({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.telemetrySm(
          color: color,
        ).copyWith(fontSize: 7.4, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _HighlightSlideFrame extends StatelessWidget {
  final List<Color> gradientColors;
  final Color spotlightColor;
  final Color stripeColor;
  final String badgeText;
  final Color badgeColor;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final Color ctaColor;
  final Color ctaTextColor;
  final Widget rightVisual;
  final VoidCallback? onTap;

  const _HighlightSlideFrame({
    required this.gradientColors,
    required this.spotlightColor,
    required this.stripeColor,
    required this.badgeText,
    required this.badgeColor,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.ctaColor,
    this.ctaTextColor = Colors.white,
    required this.rightVisual,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: _BannerDecoratedSurface(
          gradientColors: gradientColors,
          spotlightColor: spotlightColor,
          stripeColor: stripeColor,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 12, 24),
            child: Row(
              children: [
                Expanded(
                  flex: 58,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _BannerPillBadge(
                        text: badgeText,
                        textColor: badgeColor,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.rajdhani(
                          color: AppColors.textPrimary,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          height: 1.05,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySm(
                          color: AppColors.textSecondary,
                        ).copyWith(fontSize: 11.2, height: 1.25),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: ctaColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                ctaLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.labelSm(
                                  color: ctaTextColor,
                                  fontWeight: FontWeight.w700,
                                ).copyWith(fontSize: 10.5),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 13,
                              color: ctaTextColor,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 42,
                  child: Center(child: rightVisual),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BannerPillBadge extends StatelessWidget {
  final String text;
  final Color textColor;

  const _BannerPillBadge({
    required this.text,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: textColor.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.labelSm(
          color: textColor,
          fontWeight: FontWeight.w700,
        ).copyWith(fontSize: 8.8, letterSpacing: 0.6),
      ),
    );
  }
}

class _CompactRecapRow extends StatelessWidget {
  final String badge;
  final Color badgeColor;
  final String summary;

  const _CompactRecapRow({
    required this.badge,
    required this.badgeColor,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          padding: const EdgeInsets.symmetric(vertical: 1.5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: badgeColor.withValues(alpha: 0.55)),
          ),
          child: Text(
            badge,
            style: AppTextStyles.labelSm(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ).copyWith(fontSize: 8.5),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            summary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySm(
              color: AppColors.textPrimary,
            ).copyWith(fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _CompactBannerButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool filled;
  final Color accentColor;
  final VoidCallback? onTap;

  const _CompactBannerButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? accentColor : AppColors.surfaceLow.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5.5),
          decoration: filled
              ? null
              : BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.border),
                ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 12,
                color: filled ? Colors.white : accentColor,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSm(
                    color: filled ? Colors.white : accentColor,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: 10),
                ),
              ),
            ],
          ),
        ),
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
