import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../models/news_article.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/firestore_service.dart';
import '../../services/motorsport_news_service.dart';
import 'article_detail_screen.dart';

class PaddockNewsScreen extends StatefulWidget {
  const PaddockNewsScreen({super.key});

  @override
  State<PaddockNewsScreen> createState() => _PaddockNewsScreenState();
}

class _PaddockNewsScreenState extends State<PaddockNewsScreen> {
  String _selectedFilter = 'All';
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  late final Future<List<NewsArticle>> _rssNewsFuture;

  @override
  void initState() {
    super.initState();
    _rssNewsFuture = MotorsportNewsService.instance.getArticles();
  }

  final _filters = const [
    'All',
    'Formula 1',
    'MotoGP',
    'Tech',
    'Rumors',
  ];

  final _articles = const [
    {
      'tag': 'F1',
      'category': 'Formula 1',
      'timeAgo': '2h ago',
      'readTime': '4 min read',
      'title': 'Ferrari hints at major aero package ahead of 2027 testing',
      'summary':
          'Scuderia Ferrari engineers are preparing a revised floor and rear wing specification aimed at boosting mid-corner stability.',
      'color': AppColors.f1Red,
      'icon': Icons.directions_car_filled_rounded,
    },
    {
      'tag': 'MOTOGP',
      'category': 'MotoGP',
      'timeAgo': '3h ago',
      'readTime': '3 min read',
      'title': 'Ducati sets early benchmark with Desmosedici aero evolution',
      'summary':
          'Factory riders topped both morning and afternoon timing sheets with consistent race-pace simulations.',
      'color': AppColors.motoGpOrange,
      'icon': Icons.two_wheeler_rounded,
    },
    {
      'tag': 'F1',
      'category': 'Formula 1',
      'timeAgo': '6h ago',
      'readTime': '3 min read',
      'title': 'McLaren confirms aggressive early development roadmap',
      'summary':
          'Team leadership plans staged upgrades across the first five flyaway rounds to maintain early momentum.',
      'color': AppColors.f1Red,
      'icon': Icons.speed_rounded,
    },
    {
      'tag': 'MOTOGP',
      'category': 'MotoGP',
      'timeAgo': '8h ago',
      'readTime': '4 min read',
      'title': 'Aprilia optimistic about long-run pace after title breakthrough',
      'summary':
          'Improved rear grip under braking has given Aprilia riders more confidence over full grand prix distance.',
      'color': AppColors.motoGpOrange,
      'icon': Icons.two_wheeler_rounded,
    },
    {
      'tag': 'TECH',
      'category': 'Tech',
      'timeAgo': '1d ago',
      'readTime': '5 min read',
      'title': 'F1 & MotoGP Tech: Tire strategy and aero shifts for 2027',
      'summary':
          'Updated compound degradation profiles and aerodynamic revisions are reshaping undercut and sprint race setups across both paddocks.',
      'color': AppColors.textMuted,
      'icon': Icons.tune_rounded,
    },
    {
      'tag': 'RUMORS',
      'category': 'Rumors',
      'timeAgo': '1d ago',
      'readTime': '3 min read',
      'title': 'Paddock Rumors: Key driver & rider market moves to watch',
      'summary':
          'Several top Formula 1 and MotoGP seats could open up as contract talks accelerate ahead of the new season.',
      'color': AppColors.metallicGold,
      'icon': Icons.campaign_rounded,
    },
  ];

  static const _techKeywords = [
    'tech', 'aero', 'engine', 'power unit', 'chassis', 'tyre', 'tire',
    'upgrade', 'wing', 'floor', 'brake', 'suspension', 'telemetry',
    'regulation', 'spec', 'setup', 'data', 'wind tunnel', 'hybrid',
  ];

  static const _rumorKeywords = [
    'rumor', 'rumour', 'contract', 'transfer', 'seat', 'switch', 'sign',
    'move', 'lineup', 'future', 'talks', 'deal', 'replace', 'join', 'linked',
  ];

  bool _matchesTopicFilter(Map<String, dynamic> article, String filter) {
    if (filter == 'All') return true;
    final category = (article['category'] as String? ?? '').toLowerCase();
    final tag = (article['tag'] as String? ?? '').toLowerCase();

    if (filter == 'Formula 1') {
      return category == 'formula 1' || tag == 'f1';
    }
    if (filter == 'MotoGP') {
      return category == 'motogp' || tag == 'motogp';
    }

    final haystack =
        '${article['title'] ?? ''} ${article['summary'] ?? ''}'.toLowerCase();
    if (filter == 'Tech') {
      return category == 'tech' ||
          tag == 'tech' ||
          _techKeywords.any(haystack.contains);
    }
    if (filter == 'Rumors') {
      return category == 'rumors' ||
          tag == 'rumors' ||
          _rumorKeywords.any(haystack.contains);
    }
    return true;
  }

  /// Selang-seling artikel F1 & MotoGP agar tidak menumpuk satu seri saja di tab All / Search / Tech / Rumors.
  List<Map<String, dynamic>> _interleaveCardMaps(
    List<Map<String, dynamic>> items,
  ) {
    if (items.length <= 2) return items;

    final f1 = <Map<String, dynamic>>[];
    final moto = <Map<String, dynamic>>[];
    final other = <Map<String, dynamic>>[];

    for (final item in items) {
      final tag = (item['tag'] as String? ?? '').toUpperCase();
      final cat = (item['category'] as String? ?? '').toLowerCase();
      if (tag == 'F1' || cat == 'formula 1') {
        f1.add(item);
      } else if (tag == 'MOTOGP' || cat == 'motogp') {
        moto.add(item);
      } else {
        other.add(item);
      }
    }

    if (f1.isEmpty || moto.isEmpty) return items;

    final firstTag = (items.first['tag'] as String? ?? '').toUpperCase();
    final startWithMoto = firstTag == 'MOTOGP';
    final primary = startWithMoto ? moto : f1;
    final secondary = startWithMoto ? f1 : moto;

    final merged = <Map<String, dynamic>>[];
    final maxLen =
        primary.length > secondary.length ? primary.length : secondary.length;
    for (int i = 0; i < maxLen; i++) {
      if (i < primary.length) merged.add(primary[i]);
      if (i < secondary.length) merged.add(secondary[i]);
    }
    merged.addAll(other);
    return merged;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildArticleList(List<Map<String, dynamic>> rawList) {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = query.isEmpty
        ? rawList
        : rawList.where((a) {
            final title = (a['title'] as String? ?? '').toLowerCase();
            final summary = (a['summary'] as String? ?? '').toLowerCase();
            final tag = (a['tag'] as String? ?? '').toLowerCase();
            return title.contains(query) ||
                summary.contains(query) ||
                tag.contains(query);
          }).toList();

    if (filtered.isEmpty) {
      final palette = PitWallPalette.of(context);
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.article_outlined,
                    color: palette.textSecondary,
                    size: 32,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No articles found',
                    style: AppTextStyles.titleMd(color: palette.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Try another category filter or search keyword.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySm(color: palette.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final featured = filtered.first;
    final rest = filtered.length > 1 ? filtered.sublist(1) : const [];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.maxContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _FeaturedArticleCard(
                  article: featured,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ArticleDetailScreen(article: featured),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                ...List.generate(rest.length, (i) {
                  final article = rest[i];
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: i == rest.length - 1 ? 0 : 10,
                    ),
                    child: _CompactNewsCard(
                      article: article,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ArticleDetailScreen(article: article),
                          ),
                        );
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFirestoreNewsFallback(
    List<Map<String, dynamic>> fallbackFiltered,
  ) {
    if (!FirebaseBootstrap.isInitialized) {
      return _buildArticleList(_interleaveCardMaps(fallbackFiltered));
    }
    return StreamBuilder<List<NewsArticle>>(
      stream: FirestoreService.instance.watchArticles(
        category: (_selectedFilter == 'Formula 1' || _selectedFilter == 'MotoGP')
            ? _selectedFilter
            : 'All',
      ),
      builder: (context, snapshot) {
        if (kDebugMode && snapshot.hasError) {
          debugPrint(
            '[PaddockNewsScreen] Firestore error ($_selectedFilter): ${snapshot.error}',
          );
        }
        final remote = snapshot.data;
        final mapped = (remote != null && remote.isNotEmpty)
            ? remote
                .map((a) => a.toCardMap())
                .where((a) => _matchesTopicFilter(a, _selectedFilter))
                .toList()
            : const <Map<String, dynamic>>[];
        final resolved = mapped.isNotEmpty ? mapped : fallbackFiltered;
        return _buildArticleList(_interleaveCardMaps(resolved));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final fallbackFiltered = _articles
        .where((a) => _matchesTopicFilter(a, _selectedFilter))
        .toList();

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Sticky Header
            Container(
              decoration: BoxDecoration(
                color: palette.appBarBackground,
                border: Border(
                  bottom: BorderSide(
                    color: palette.border,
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
                      children: [
                        Material(
                          color: palette.surfaceElevated,
                          shape: CircleBorder(
                            side: BorderSide(color: palette.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => Navigator.of(context).pop(),
                            child: SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: palette.textPrimary,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'PADDOCK NEWS',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.rajdhani(
                              color: palette.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              height: 1.0,
                            ),
                          ),
                        ),
                        Material(
                          color: _showSearch
                              ? palette.surfaceElevated
                              : palette.surface,
                          shape: CircleBorder(
                            side: BorderSide(
                              color: _showSearch
                                  ? AppColors.primary
                                  : palette.border,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _showSearch = !_showSearch;
                                if (!_showSearch) {
                                  _searchController.clear();
                                  _searchQuery = '';
                                }
                              });
                            },
                            child: SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(
                                _showSearch
                                    ? Icons.close_rounded
                                    : Icons.search_rounded,
                                color: palette.textPrimary,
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

            // Optional Search Bar
            if (_showSearch)
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppTheme.maxContentWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      onChanged: (val) => setState(() => _searchQuery = val),
                      style: AppTextStyles.bodyMd(color: palette.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Search paddock stories...',
                        hintStyle: AppTextStyles.bodyMd(
                          color: palette.textMuted,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: palette.textSecondary,
                          size: 20,
                        ),
                        filled: true,
                        fillColor: palette.surface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(999),
                          borderSide: BorderSide(color: palette.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(999),
                          borderSide:
                              const BorderSide(color: AppColors.primary),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // 2. Filter Pills
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.maxContentWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 12, 0, 12),
                  child: SizedBox(
                    height: 34,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: _filters.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final filter = _filters[index];
                        final isActive = _selectedFilter == filter;
                        final dotColor = filter == 'Formula 1'
                            ? AppColors.f1Red
                            : (filter == 'MotoGP'
                                ? AppColors.motoGpOrange
                                : null);

                        return GestureDetector(
                          onTap: () => setState(() => _selectedFilter = filter),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? palette.textPrimary
                                  : palette.surface,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: isActive
                                    ? palette.textPrimary
                                    : palette.border,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (dotColor != null) ...[
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: dotColor,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  filter,
                                  style: AppTextStyles.labelMd(
                                    color: isActive
                                        ? palette.background
                                        : palette.textSecondary,
                                    fontWeight: isActive
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),

            // 3. Articles (RSS F1+MotoGP Interleaved -> Firestore -> Dummy)
            Expanded(
              child: FutureBuilder<List<NewsArticle>>(
                future: _rssNewsFuture,
                builder: (context, snapshot) {
                  final allRss = snapshot.data;
                  if (allRss != null && allRss.isNotEmpty) {
                    final filteredRss = allRss
                        .map((a) => a.toCardMap())
                        .where((a) => _matchesTopicFilter(a, _selectedFilter))
                        .toList();
                    if (filteredRss.isNotEmpty) {
                      return _buildArticleList(
                        _interleaveCardMaps(filteredRss),
                      );
                    }
                  }
                  return _buildFirestoreNewsFallback(fallbackFiltered);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedArticleCard extends StatelessWidget {
  final Map<String, dynamic> article;
  final VoidCallback onTap;

  const _FeaturedArticleCard({required this.article, required this.onTap});

  Widget _buildFallbackHero(Color accent, PitWallPalette palette) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.34),
            palette.surfaceElevated,
            palette.surface,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          (article['icon'] as IconData?) ?? Icons.directions_car_filled_rounded,
          color: accent.withValues(alpha: 0.85),
          size: 72,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final accent = (article['color'] as Color?) ?? AppColors.f1Red;
    final tag = ((article['tag'] as String?) ?? 'F1').toUpperCase();
    final imageUrl = ((article['imageUrl'] as String?) ?? '').trim();

    return Material(
      color: palette.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: palette.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 176,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (imageUrl.isNotEmpty)
                    Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          _buildFallbackHero(accent, palette),
                    )
                  else
                    _buildFallbackHero(accent, palette),
                  // Bottom fade into card surface
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.45, 1.0],
                          colors: [
                            Colors.transparent,
                            palette.surface,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$tag • BREAKING',
                        style: AppTextStyles.labelSm(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ).copyWith(fontSize: 10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (article['title'] as String?) ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.rajdhani(
                      color: palette.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${article['timeAgo']} • ${article['readTime']}',
                    style: AppTextStyles.telemetrySm(
                      color: palette.textSecondary,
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
}

class _CompactNewsCard extends StatelessWidget {
  final Map<String, dynamic> article;
  final VoidCallback onTap;

  const _CompactNewsCard({required this.article, required this.onTap});

  Widget _buildFallbackThumb(Color accent, PitWallPalette palette) {
    return Container(
      width: 74,
      height: 74,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.24),
            palette.surfaceElevated,
          ],
        ),
      ),
      child: Icon(
        (article['icon'] as IconData?) ?? Icons.directions_car_filled_rounded,
        color: accent,
        size: 28,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final accent = (article['color'] as Color?) ?? AppColors.f1Red;
    final tag = ((article['tag'] as String?) ?? 'F1').toUpperCase();
    final imageUrl = ((article['imageUrl'] as String?) ?? '').trim();

    final Color pillBg;
    final Color pillBorder;
    final Color pillText;

    if (tag == 'F1') {
      pillBg = AppColors.f1Red.withValues(alpha: 0.14);
      pillBorder = AppColors.f1Red.withValues(alpha: 0.45);
      pillText = AppColors.f1Red;
    } else if (tag == 'MOTOGP') {
      pillBg = AppColors.motoGpOrange.withValues(alpha: 0.14);
      pillBorder = AppColors.motoGpOrange.withValues(alpha: 0.45);
      pillText = AppColors.motoGpOrange;
    } else {
      pillBg = palette.surfaceElevated;
      pillBorder = palette.border;
      pillText = palette.textSecondary;
    }

    return Material(
      color: palette.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: palette.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              if (imageUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 74,
                    height: 74,
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          _buildFallbackThumb(accent, palette),
                    ),
                  ),
                )
              else
                _buildFallbackThumb(accent, palette),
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
                            border: Border.all(color: pillBorder),
                          ),
                          child: Text(
                            tag,
                            style: AppTextStyles.labelSm(
                              color: pillText,
                              fontWeight: FontWeight.w600,
                            ).copyWith(fontSize: 10),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            (article['timeAgo'] as String?) ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.telemetrySm(
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      (article['title'] as String?) ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSm(
                        color: palette.textPrimary,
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
