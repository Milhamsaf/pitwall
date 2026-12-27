import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/circuit_catalog.dart';
import '../../models/news_article.dart';
import '../../models/standing_entry.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/firestore_service.dart';
import '../../services/jolpica_f1_service.dart';
import '../../services/motorsport_news_service.dart';
import '../../widgets/circuit_image_card.dart';
import '../../widgets/country_flag.dart';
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
    {'pos': '1', 'code': 'VER', 'team': 'Red Bull', 'pts': '25 PTS'},
    {'pos': '2', 'code': 'NOR', 'team': 'McLaren', 'pts': '18 PTS'},
    {'pos': '3', 'code': 'LEC', 'team': 'Ferrari', 'pts': '15 PTS'},
  ];

  final _motoStandings = const [
    {'pos': '1', 'code': 'BAG', 'team': 'Ducati', 'pts': '25 PTS'},
    {'pos': '2', 'code': 'MAR', 'team': 'Ducati', 'pts': '20 PTS'},
    {'pos': '3', 'code': 'MOR', 'team': 'Yamaha', 'pts': '16 PTS'},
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

  Widget _buildStandingsCard(List<Map<String, String>> standings) {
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
          return InkWell(
            onTap: widget.onOpenStandings,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 11,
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
                  SizedBox(
                    width: 28,
                    child: Text(
                      item['pos']!,
                      style: AppTextStyles.titleMd(
                        color: index == 0
                            ? AppColors.metallicGold
                            : AppColors.textSecondary,
                      ).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    child: Text(
                      item['code']!.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMd(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  TeamLogoBadge(
                    teamName: item['team']!,
                    size: 20,
                    borderRadius: 6,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item['team']!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySm(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item['pts']!,
                    style: AppTextStyles.telemetryMd(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  List<Map<String, String>> _mapTop3Standings(List<StandingEntry> remote) {
    return remote.take(3).map((e) {
      final fallbackCode = e.name.length >= 3
          ? e.name.substring(0, 3).toUpperCase()
          : e.name.toUpperCase();
      return <String, String>{
        'pos': e.pos,
        'code': e.code.isNotEmpty ? e.code : fallbackCode,
        'team': e.subtitle,
        'pts': '${e.pts} PTS',
      };
    }).toList();
  }

  Widget _buildFirestoreStandingsFallback(
    String seriesKey,
    List<Map<String, String>> fallbackStandings,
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
        final standings = (remote != null && remote.isNotEmpty)
            ? _mapTop3Standings(remote)
            : fallbackStandings;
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

          // Scrollable Body (Centered for Web Desktop & Full-Width for Mobile)
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppTheme.maxContentWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 2. Section: UP NEXT
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const _SectionLabel(title: 'UP NEXT'),
                            GestureDetector(
                              onTap: widget.onOpenRace,
                              child: Text(
                                'Race Center →',
                                style: AppTextStyles.labelSm(
                                  color: AppColors.onPrimaryContainer,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: FutureBuilder<JolpicaNextRace?>(
                                  future: _f1NextRaceFuture,
                                  builder: (context, snapshot) {
                                    final next = snapshot.data;
                                    final event = next?.event;
                                    final shortCircuit = event != null
                                        ? event.circuit.split(',').first.trim()
                                        : 'Albert Park';
                                    return _UpNextCard(
                                      badge: event != null
                                          ? 'F1 • ${event.round}'
                                          : 'F1 • ROUND 01',
                                      city: (event != null &&
                                              event.city.isNotEmpty)
                                          ? event.city
                                          : 'Melbourne, AU',
                                      circuit: shortCircuit.isNotEmpty
                                          ? shortCircuit
                                          : 'Albert Park',
                                      time: event != null
                                          ? 'SUN • ${event.time}'
                                          : 'SUN • 11:00 WIB',
                                      countdown: next?.countdownLabel ??
                                          'IN 2D 14H',
                                      accentColor: AppColors.f1Red,
                                      badgeBgColor: AppColors.f1RedContainer,
                                      badgeTextColor:
                                          AppColors.onF1RedContainer,
                                      countdownTextColor: AppColors.onF1Red,
                                      circuitInfo: CircuitCatalog.resolve(
                                        event != null
                                            ? '${event.name} ${event.circuit}'
                                            : 'Albert Park',
                                      ),
                                      onTap: widget.onOpenRace,
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _UpNextCard(
                                  badge: 'MOTOGP • ROUND 01',
                                  city: 'Buriram, TH',
                                  circuit: "Chang Int'l",
                                  time: 'SUN • 15:00 WIB',
                                  countdown: 'IN 2D 18H',
                                  accentColor: AppColors.motoGpOrange,
                                  badgeBgColor: AppColors.motoGpOrangeContainer,
                                  badgeTextColor:
                                      AppColors.onMotoGpOrangeContainer,
                                  countdownTextColor: AppColors.onMotoGpOrange,
                                  circuitInfo: CircuitCatalog.resolve(
                                    "Chang Int'l Buriram",
                                  ),
                                  onTap: widget.onOpenRace,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 22),

                        // 3. Section: CHAMPIONSHIP STANDINGS
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const _SectionLabel(
                              title: 'CHAMPIONSHIP STANDINGS',
                            ),
                            GestureDetector(
                              onTap: widget.onOpenStandings,
                              child: Text(
                                'Full Table →',
                                style: AppTextStyles.labelSm(
                                  color: AppColors.onPrimaryContainer,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Reusable Pill Toggle F1 | MotoGP
                        SeriesToggle(
                          isF1Selected: _isF1Selected,
                          onChanged: (val) =>
                              setState(() => _isF1Selected = val),
                        ),

                        const SizedBox(height: 10),

                        // Top 3 Leaderboard Card (Jolpica F1 -> Firestore -> Dummy)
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

                        // 4. Section: PADDOCK NEWS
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
                                  fontWeight: FontWeight.w500,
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
            // Full-width top accent bar (4px)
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
                              countryOrQuery:
                                  circuitInfo.countryCode.isNotEmpty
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
                              fontWeight: FontWeight.w600,
                            ).copyWith(fontSize: 10),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            timeAgo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.telemetrySm(
                              color: AppColors.textSecondary,
                            ),
                          ),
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
                      ),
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
}
