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
import '../auth/login_screen.dart';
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
    final palette = PitWallPalette.of(context);
    final isMoto = !_isF1Selected;
    return Material(
      color: palette.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: palette.border),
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
                horizontal: 16,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                border: isLast
                    ? null
                    : Border(
                        bottom: BorderSide(
                          color: palette.border.withValues(alpha: 0.7),
                          width: 0.8,
                        ),
                      ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 2.5,
                    height: 30,
                    decoration: BoxDecoration(
                      color: stripeColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 22,
                    child: Text(
                      pos,
                      style: GoogleFonts.rajdhani(
                        color: isLeader
                            ? AppColors.metallicGold
                            : palette.textSecondary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  TeamLogoBadge(
                    teamName: teamName,
                    isMotoGP: isMoto,
                    fallbackColor: stripeColor,
                    size: 28,
                    borderRadius: 7,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          driverName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleMd(
                            color: palette.textPrimary,
                          ).copyWith(fontSize: 14.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          teamName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySm(
                            color: palette.textSecondary,
                          ).copyWith(fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$pts PTS',
                        style: AppTextStyles.telemetryMd(
                          color: palette.textPrimary,
                        ).copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        gap,
                        style: AppTextStyles.telemetrySm(
                          color: isLeader
                              ? AppColors.success
                              : palette.textMuted,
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
    final palette = PitWallPalette.of(context);
    return StreamBuilder<Object?>(
      stream: FirebaseBootstrap.isInitialized
          ? AuthService.instance.authStateChanges
          : const Stream<Object?>.empty(),
      initialData: FirebaseBootstrap.isInitialized
          ? AuthService.instance.currentUser
          : null,
      builder: (context, authSnap) {
        final isLoggedIn = FirebaseBootstrap.isInitialized &&
            (authSnap.data ?? AuthService.instance.currentUser) != null;

        return ValueListenableBuilder<PitWallPreferences>(
          valueListenable: UserPreferencesService.instance.notifier,
          builder: (context, prefs, _) {
            final f1Profile = isLoggedIn
                ? MotorsportProfiles.findDriver(prefs.favoriteF1Driver)
                : null;
            final motoProfile = isLoggedIn
                ? MotorsportProfiles.findDriver(prefs.favoriteMotoRider)
                : null;

            return Material(
              color: palette.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: palette.border),
              ),
              child: InkWell(
                onTap: () {
                  if (!isLoggedIn) {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                    return;
                  }
                  widget.onOpenProfile?.call();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            if (isLoggedIn)
                              DriverPortrait(
                                name: prefs.favoriteF1Driver,
                                code: f1Profile?.code,
                                number: f1Profile?.number,
                                wikiTitle: f1Profile?.wikiTitle,
                                isF1: true,
                                accentColor: AppColors.f1Red,
                                size: 32,
                              )
                            else
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: palette.surfaceLow,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: palette.border),
                                ),
                                child: Icon(
                                  Icons.lock_outline_rounded,
                                  size: 15,
                                  color: palette.textMuted,
                                ),
                              ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'MY F1',
                                    style: AppTextStyles.labelSm(
                                      color: palette.textMuted,
                                      fontWeight: FontWeight.w600,
                                    ).copyWith(
                                      fontSize: 9.5,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    isLoggedIn
                                        ? prefs.favoriteF1Driver
                                        : 'Unknown',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.titleSm(
                                      color: isLoggedIn
                                          ? palette.textPrimary
                                          : palette.textSecondary,
                                    ).copyWith(fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 0.8,
                        height: 28,
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        color: palette.border,
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            if (isLoggedIn)
                              DriverPortrait(
                                name: prefs.favoriteMotoRider,
                                code: motoProfile?.code,
                                number: motoProfile?.number,
                                wikiTitle: motoProfile?.wikiTitle,
                                isF1: false,
                                accentColor: AppColors.motoGpOrange,
                                size: 32,
                              )
                            else
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: palette.surfaceLow,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: palette.border),
                                ),
                                child: Icon(
                                  Icons.lock_outline_rounded,
                                  size: 15,
                                  color: palette.textMuted,
                                ),
                              ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'MY MOTOGP',
                                    style: AppTextStyles.labelSm(
                                      color: palette.textMuted,
                                      fontWeight: FontWeight.w600,
                                    ).copyWith(
                                      fontSize: 9.5,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    isLoggedIn
                                        ? prefs.favoriteMotoRider
                                        : 'Unknown',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.titleSm(
                                      color: isLoggedIn
                                          ? palette.textPrimary
                                          : palette.textSecondary,
                                    ).copyWith(fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        isLoggedIn
                            ? Icons.chevron_right_rounded
                            : Icons.lock_outline_rounded,
                        color: palette.textMuted,
                        size: isLoggedIn ? 18 : 15,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final fallbackStandings = _isF1Selected ? _f1Standings : _motoStandings;
    final seriesKey = _isF1Selected ? 'f1' : 'motogp';

    return SafeArea(
      child: Column(
        children: [
          // 1. Clean Minimal Sticky Header
          Container(
            decoration: BoxDecoration(
              color: palette.appBarBackground,
              border: Border(
                bottom: BorderSide(
                  color: palette.border,
                  width: 0.8,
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
                    horizontal: 18,
                    vertical: 13,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const PitWallLogo(iconSize: 23, fontSize: 19),
                      UserAvatarBadge(
                        size: 36,
                        borderWidth: 1.2,
                        borderColor: palette.border,
                        onTap: widget.onOpenProfile,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Scrollable Body with Generous Breathing Room
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppTheme.maxContentWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 2. Clean Highlight Banner Carousel
                        _buildHeroSection(),

                        const SizedBox(height: 16),

                        // 3. My Garage Quick Strip
                        _buildMyGarageQuickStrip(),

                        const SizedBox(height: 30),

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
                                'See All',
                                style: AppTextStyles.labelSm(
                                  color: palette.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        SeriesToggle(
                          isF1Selected: _isF1Selected,
                          onChanged: (val) =>
                              setState(() => _isF1Selected = val),
                        ),

                        const SizedBox(height: 12),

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

                        const SizedBox(height: 28),

                        // 4b. Disarankan untuk Anda / Suggested for You
                        _FollowFavoritesCarousel(
                          onManageGarage: widget.onOpenProfile,
                        ),

                        const SizedBox(height: 30),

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
                                'See All',
                                style: AppTextStyles.labelSm(
                                  color: palette.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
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

  bool get _isLoggedIn =>
      FirebaseBootstrap.isInitialized &&
      AuthService.instance.currentUser != null;

  void _showGarageLoginPrompt(bool isId) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isId
              ? 'Login dulu untuk memilih favorit My Garage'
              : 'Sign in first to save My Garage favorites',
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Login',
          textColor: AppColors.f1Red,
          onPressed: () {
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const LoginScreen()))
                .then((_) {
              if (mounted) setState(() {});
            });
          },
        ),
      ),
    );
  }

  Future<void> _selectFavorite({
    required int slide,
    required String value,
  }) async {
    final isId = UserPreferencesService.instance.current.language == 'id';
    if (!_isLoggedIn) {
      _showGarageLoginPrompt(isId);
      return;
    }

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
    final palette = PitWallPalette.of(context);
    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final strings = AppStrings.of(prefs.language);
        final activeAccent =
            _pageIndex < 2 ? AppColors.f1Red : AppColors.motoGpOrange;

        return Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.border),
            boxShadow: palette.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Clean Header: Title + Quiet Active Slide Label + Minimal Arrows
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.recommendedForYou,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMd(
                        color: palette.textPrimary,
                      ).copyWith(fontSize: 15.5),
                    ),
                  ),
                  Text(
                    _slideTitles[_pageIndex],
                    style: AppTextStyles.labelSm(
                      color: activeAccent,
                      fontWeight: FontWeight.w600,
                    ).copyWith(fontSize: 11),
                  ),
                  const SizedBox(width: 8),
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
              const SizedBox(height: 14),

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
                        selectedValue: _isLoggedIn ? prefs.favoriteF1Team : '',
                        slideIndex: 0,
                      ),
                      _buildDriverSlide(
                        items: _topF1Drivers,
                        isF1: true,
                        selectedValue:
                            _isLoggedIn ? prefs.favoriteF1Driver : '',
                        slideIndex: 1,
                      ),
                      _buildTeamSlide(
                        items: _topMotoTeams,
                        isMotoGP: true,
                        selectedValue:
                            _isLoggedIn ? prefs.favoriteMotoTeam : '',
                        slideIndex: 2,
                      ),
                      _buildDriverSlide(
                        items: _topMotoRiders,
                        isF1: false,
                        selectedValue:
                            _isLoggedIn ? prefs.favoriteMotoRider : '',
                        slideIndex: 3,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Footer: Subtle Dot Indicator + Personalize My Garage link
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
                          width: active ? 16 : 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: active
                                ? (i < 2
                                    ? AppColors.f1Red
                                    : AppColors.motoGpOrange)
                                : palette.border,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      );
                    }),
                  ),
                  Flexible(
                    child: GestureDetector(
                      onTap: () {
                        if (!_isLoggedIn) {
                          _showGarageLoginPrompt(strings.isId);
                          return;
                        }
                        widget.onManageGarage?.call();
                      },
                      child: Text(
                        strings.manageInMyGarage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelSm(
                          color: palette.textSecondary,
                          fontWeight: FontWeight.w600,
                        ).copyWith(fontSize: 11),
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
    final palette = PitWallPalette.of(context);
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? palette.textPrimary : palette.border,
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
    final palette = PitWallPalette.of(context);
    return Material(
      color: isSelected
          ? AppColors.success.withValues(alpha: 0.12)
          : palette.surfaceLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isSelected
              ? AppColors.success.withValues(alpha: 0.45)
              : palette.border,
          width: 0.8,
        ),
      ),
      child: InkWell(
        onTap: onOpenDetail,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMd(
                    color: palette.textPrimary,
                  ).copyWith(fontWeight: FontWeight.w500, fontSize: 13),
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
                        : palette.surfaceHighest,
                  ),
                  child: Icon(
                    isSelected ? Icons.check_rounded : Icons.add_rounded,
                    size: 16,
                    color: isSelected ? Colors.white : palette.textSecondary,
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
  bool _isAutoAnimating = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: 0,
      viewportFraction: 1.0,
    );
    _progressController = AnimationController(
      vsync: this,
      duration: _autoSlideDuration,
    )..addStatusListener(_handleProgressStatus);
    _progressController.forward();
  }

  @override
  void dispose() {
    _progressController.removeStatusListener(_handleProgressStatus);
    _progressController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _handleProgressStatus(AnimationStatus status) async {
    if (status != AnimationStatus.completed) return;
    if (!mounted || _isUserInteracting || _isAutoAnimating) return;
    if (!_pageController.hasClients || _pageController.positions.length != 1) {
      _progressController.forward(from: 0.0);
      return;
    }

    final current =
        (_pageController.page?.round() ?? _currentIndex).clamp(0, _slideCount - 1);
    final next = (current + 1) % _slideCount;

    _isAutoAnimating = true;
    try {
      await _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    } catch (_) {
      // Abaikan jika PageController sedang detach saat transisi
    } finally {
      _isAutoAnimating = false;
      if (mounted && !_isUserInteracting) {
        _progressController.forward(from: 0.0);
      }
    }
  }

  void _pauseAutoSlide() {
    _isUserInteracting = true;
    _progressController.stop();
  }

  void _resumeAutoSlide() {
    if (!mounted) return;
    _isUserInteracting = false;
    _snapIfMidPage();
    if (_progressController.value >= 1.0) {
      _progressController.forward(from: 0.0);
    } else {
      _progressController.forward();
    }
  }

  /// Pastikan PageView tidak pernah berhenti menggantung di tengah antara 2 slide
  /// (mis. jika animasi atau drag terputus saat resize/rebuild).
  void _snapIfMidPage() {
    if (!_pageController.hasClients || _pageController.positions.length != 1) {
      return;
    }
    final rawPage = _pageController.page;
    if (rawPage == null) return;
    final target = rawPage.round().clamp(0, _slideCount - 1);
    if ((rawPage - target).abs() > 0.01 && !_isAutoAnimating) {
      _pageController.animateToPage(
        target,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _onPageChanged(int index) {
    final safeIndex = index.clamp(0, _slideCount - 1);
    if (_currentIndex != safeIndex) {
      setState(() => _currentIndex = safeIndex);
    }
    if (!_isUserInteracting && !_isAutoAnimating) {
      _progressController.forward(from: 0.0);
    }
  }

  Future<void> _jumpToSlide(int index) async {
    final safeIndex = index.clamp(0, _slideCount - 1);
    if (safeIndex == _currentIndex) return;
    if (!_pageController.hasClients || _pageController.positions.length != 1) {
      return;
    }
    _progressController.stop();
    _isAutoAnimating = true;
    try {
      await _pageController.animateToPage(
        safeIndex,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } catch (_) {
    } finally {
      _isAutoAnimating = false;
      if (mounted && !_isUserInteracting) {
        _progressController.forward(from: 0.0);
      }
    }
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
            width: double.infinity,
            height: 192,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.65),
                width: 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(19),
              clipBehavior: Clip.hardEdge,
              child: Stack(
                children: [
                  // 5-Slide Full-Width Snapping PageView (Touch + Mouse Drag)
                  Positioned.fill(
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification is ScrollStartNotification &&
                            notification.dragDetails != null) {
                          _pauseAutoSlide();
                        } else if (notification is ScrollEndNotification) {
                          if (!_isAutoAnimating) {
                            _isUserInteracting = false;
                            if (mounted) {
                              _progressController.forward(from: 0.0);
                            }
                          }
                        }
                        return false;
                      },
                      child: ScrollConfiguration(
                        behavior: const _CarouselDragBehavior(),
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: _slideCount,
                          padEnds: false,
                          clipBehavior: Clip.hardEdge,
                          physics: const PageScrollPhysics(),
                          onPageChanged: _onPageChanged,
                          itemBuilder: (context, index) {
                            Widget slide;
                            switch (index) {
                              case 0:
                                slide = _buildSlide1Recap(strings);
                                break;
                              case 1:
                                slide = _buildSlide2RaceCenter(strings);
                                break;
                              case 2:
                                slide = _buildSlide3SeriesHub(strings);
                                break;
                              case 3:
                                slide = _buildSlide4MyGarage(strings, prefs);
                                break;
                              default:
                                slide = _buildSlide5FastFacts(strings);
                                break;
                            }
                            return SizedBox.expand(child: slide);
                          },
                        ),
                      ),
                    ),
                  ),

                  // Subtle 2px Progress Bar at Top Edge
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: Container(
                        height: 2,
                        color: Colors.white.withValues(alpha: 0.06),
                        child: AnimatedBuilder(
                          animation: _progressController,
                          builder: (context, _) {
                            return FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor:
                                  _progressController.value.clamp(0.0, 1.0),
                              child: Container(
                                color: activeAccent.withValues(alpha: 0.85),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  // Quiet Bottom-Center Dot Indicators (Safe Clearance Below Content)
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
                              horizontal: 3.5,
                              vertical: 3,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              width: active ? 16 : 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: active
                                    ? activeAccent
                                    : Colors.white.withValues(alpha: 0.24),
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

  /// Slide 1: 2026 Season Recap (Clean Minimal Card + Crisp Champion Portraits)
  Widget _buildSlide1Recap(AppStrings strings) {
    final antonelliProfile =
        MotorsportProfiles.findDriver('Andrea Kimi Antonelli') ??
            MotorsportProfiles.findDriver('Kimi Antonelli');
    final marquezProfile = MotorsportProfiles.findDriver('Marc Márquez');

    return _BannerDecoratedSurface(
      tintColor: AppColors.f1Red,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 28),
        child: Row(
          children: [
            Expanded(
              flex: 58,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BannerPillBadge(
                    text: strings.bannerRecapBadge,
                    textColor: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    strings.seeYouIn2027,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.rajdhani(
                      color: AppColors.textPrimary,
                      fontSize: 20.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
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
            const SizedBox(width: 10),
            Expanded(
              flex: 42,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 116,
                      height: 90,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            left: 2,
                            top: 4,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.surface,
                                    border: Border.all(
                                      color: AppColors.f1Red.withValues(
                                        alpha: 0.75,
                                      ),
                                      width: 1.6,
                                    ),
                                  ),
                                  child: DriverPortrait(
                                    name: 'Andrea Kimi Antonelli',
                                    code: antonelliProfile?.code ?? 'ANT',
                                    number: antonelliProfile?.number ?? '12',
                                    wikiTitle: antonelliProfile?.wikiTitle ??
                                        'Andrea_Kimi_Antonelli',
                                    isF1: true,
                                    accentColor: AppColors.f1Red,
                                    size: 56,
                                  ),
                                ),
                                const Positioned(
                                  left: -2,
                                  bottom: -2,
                                  child: TeamLogoBadge(
                                    teamName: 'Mercedes-AMG PETRONAS',
                                    isMotoGP: false,
                                    size: 20,
                                    borderRadius: 6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            right: 2,
                            bottom: 2,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.surface,
                                    border: Border.all(
                                      color: AppColors.motoGpOrange.withValues(
                                        alpha: 0.75,
                                      ),
                                      width: 1.6,
                                    ),
                                  ),
                                  child: DriverPortrait(
                                    name: 'Marc Márquez',
                                    code: marquezProfile?.code ?? 'MM93',
                                    number: marquezProfile?.number ?? '93',
                                    wikiTitle: marquezProfile?.wikiTitle ??
                                        'Marc_Márquez',
                                    isF1: false,
                                    accentColor: AppColors.motoGpOrange,
                                    size: 58,
                                  ),
                                ),
                                const Positioned(
                                  right: -2,
                                  bottom: -2,
                                  child: TeamLogoBadge(
                                    teamName: 'Ducati Lenovo Team',
                                    isMotoGP: true,
                                    size: 20,
                                    borderRadius: 6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '2026 CHAMPIONS',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.telemetrySm(
                        color: AppColors.textSecondary,
                      ).copyWith(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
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

  /// Slide 2: Live Race Center & Track Incidents (Clean Upright CircuitVisual)
  Widget _buildSlide2RaceCenter(AppStrings strings) {
    final circuit =
        CircuitCatalog.byId['suzuka'] ?? CircuitCatalog.defaultCircuit;
    return _HighlightSlideFrame(
      tintColor: AppColors.f1Red,
      badgeText: 'RACE CENTER',
      badgeColor: AppColors.f1Red,
      title: strings.bannerRaceTitle,
      subtitle: strings.bannerRaceSubtitle,
      ctaLabel: strings.bannerRaceCta,
      ctaColor: AppColors.f1Red,
      onTap: widget.onOpenRace,
      rightVisual: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 112,
            child: CircuitVisual(
              circuit: circuit,
              accentColor: AppColors.f1Red,
              height: 82,
              borderRadius: 14,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'SAFETY CAR • GAP',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.telemetrySm(
              color: AppColors.textSecondary,
            ).copyWith(fontSize: 8.2, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  /// Slide 3: Explore Series Hub (Clean Flat 2x2 Team Logo Grid)
  Widget _buildSlide3SeriesHub(AppStrings strings) {
    return _HighlightSlideFrame(
      tintColor: AppColors.motoGpOrange,
      badgeText: 'SERIES HUB',
      badgeColor: AppColors.motoGpOrange,
      title: strings.bannerHubTitle,
      subtitle: strings.bannerHubSubtitle,
      ctaLabel: strings.bannerHubCta,
      ctaColor: AppColors.motoGpOrange,
      onTap: widget.onOpenHub,
      rightVisual: Container(
        width: 102,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surfaceLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.border.withValues(alpha: 0.55),
          ),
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
                  size: 38,
                  borderRadius: 9,
                ),
                TeamLogoBadge(
                  teamName: 'Scuderia Ferrari HP',
                  isMotoGP: false,
                  size: 38,
                  borderRadius: 9,
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TeamLogoBadge(
                  teamName: 'Ducati Lenovo Team',
                  isMotoGP: true,
                  size: 38,
                  borderRadius: 9,
                ),
                TeamLogoBadge(
                  teamName: 'Aprilia Racing',
                  isMotoGP: true,
                  size: 38,
                  borderRadius: 9,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Slide 4: Personalize My Garage (Clean Upright Minimal Card)
  Widget _buildSlide4MyGarage(AppStrings strings, PitWallPreferences prefs) {
    final f1Profile = MotorsportProfiles.findDriver(prefs.favoriteF1Driver);
    final motoProfile = MotorsportProfiles.findDriver(prefs.favoriteMotoRider);

    return _HighlightSlideFrame(
      tintColor: AppColors.metallicGold,
      badgeText: 'MY GARAGE',
      badgeColor: AppColors.metallicGold,
      title: strings.bannerGarageTitle,
      subtitle: strings.bannerGarageSubtitle,
      ctaLabel: strings.bannerGarageCta,
      ctaColor: AppColors.metallicGold,
      ctaTextColor: const Color(0xFF0A0F1C),
      onTap: widget.onOpenProfile,
      rightVisual: Container(
        width: 112,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.border.withValues(alpha: 0.55),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DriverPortrait(
                  name: prefs.favoriteF1Driver,
                  code: f1Profile?.code,
                  number: f1Profile?.number,
                  wikiTitle: f1Profile?.wikiTitle,
                  isF1: true,
                  accentColor: AppColors.f1Red,
                  size: 38,
                ),
                const SizedBox(width: 8),
                DriverPortrait(
                  name: prefs.favoriteMotoRider,
                  code: motoProfile?.code,
                  number: motoProfile?.number,
                  wikiTitle: motoProfile?.wikiTitle,
                  isF1: false,
                  accentColor: AppColors.motoGpOrange,
                  size: 38,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'PADDOCK PASS',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.telemetrySm(
                color: AppColors.textSecondary,
              ).copyWith(
                fontSize: 8.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Slide 5: PitWall Fast Facts (Clean App Icon without Heavy Neon Glow)
  Widget _buildSlide5FastFacts(AppStrings strings) {
    return _HighlightSlideFrame(
      tintColor: AppColors.f1Red,
      badgeText: strings.bannerFactsBadge,
      badgeColor: AppColors.f1Red,
      title: strings.bannerFactsTitle,
      subtitle: strings.bannerFactsSubtitle,
      ctaLabel: strings.bannerFactsCta,
      ctaColor: AppColors.f1Red,
      onTap: widget.onOpenStandings,
      rightVisual: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.border.withValues(alpha: 0.7),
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
    );
  }
}

/// Latar belakang kartu banner yang tenang, solid gelap, dengan aksen tint sangat halus.
class _BannerDecoratedSurface extends StatelessWidget {
  final Color tintColor;
  final Widget child;

  const _BannerDecoratedSurface({
    required this.tintColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tintColor.withValues(alpha: 0.09),
            AppColors.surface,
            AppColors.surface,
          ],
        ),
      ),
      child: child,
    );
  }
}

class _HighlightSlideFrame extends StatelessWidget {
  final Color tintColor;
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
    required this.tintColor,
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
          tintColor: tintColor,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 28),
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
                          fontSize: 19.5,
                          fontWeight: FontWeight.w700,
                          height: 1.08,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySm(
                          color: AppColors.textSecondary,
                        ).copyWith(fontSize: 11.5, height: 1.3),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5.5,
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
                const SizedBox(width: 10),
                Expanded(
                  flex: 42,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: rightVisual,
                    ),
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

class _BannerPillBadge extends StatelessWidget {
  final String text;
  final Color textColor;

  const _BannerPillBadge({
    required this.text,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.labelSm(
        color: textColor,
        fontWeight: FontWeight.w700,
      ).copyWith(fontSize: 9.5, letterSpacing: 0.8),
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
    final palette = PitWallPalette.of(context);
    return Text(
      title,
      style: AppTextStyles.headlineSm(color: palette.textPrimary),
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

  Widget _buildFallbackThumb(PitWallPalette palette) {
    return Container(
      width: 66,
      height: 66,
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: tagColor.withValues(alpha: 0.85), size: 24),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final upperTag = tag.toUpperCase();
    final isF1 = upperTag == 'F1';
    final isMotoGp = upperTag == 'MOTOGP';
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;

    final Color accentText;
    if (isF1) {
      accentText = AppColors.f1Red;
    } else if (isMotoGp) {
      accentText = AppColors.motoGpOrange;
    } else {
      accentText = palette.textSecondary;
    }

    return Material(
      color: palette.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: palette.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              if (hasImage)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 66,
                    height: 66,
                    child: Image.network(
                      imageUrl!.trim(),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _buildFallbackThumb(palette),
                    ),
                  ),
                )
              else
                _buildFallbackThumb(palette),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accentText.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            upperTag,
                            style: AppTextStyles.labelSm(
                              color: accentText,
                              fontWeight: FontWeight.w700,
                            ).copyWith(fontSize: 9.5),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          timeAgo,
                          style: AppTextStyles.telemetrySm(
                            color: palette.textMuted,
                          ).copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSm(
                        color: palette.textPrimary,
                      ).copyWith(height: 1.3, fontSize: 13.8),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                color: palette.textMuted,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
