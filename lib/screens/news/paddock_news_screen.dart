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
      'title': 'Ferrari hints at major aero package ahead of opening round',
      'summary':
          'Scuderia Ferrari engineers are preparing a revised floor and rear wing specification aimed at boosting mid-corner stability.',
      'color': AppColors.f1Red,
      'icon': Icons.directions_car_filled_rounded,
    },
    {
      'tag': 'MOTOGP',
      'category': 'MotoGP',
      'timeAgo': '5h ago',
      'readTime': '3 min read',
      'title': 'Ducati sets early benchmark in final preseason session',
      'summary':
          'Factory riders topped both morning and afternoon timing sheets with consistent race-pace simulations.',
      'color': AppColors.motoGpOrange,
      'icon': Icons.two_wheeler_rounded,
    },
    {
      'tag': 'TECH',
      'category': 'Tech',
      'timeAgo': '1d ago',
      'readTime': '5 min read',
      'title': 'What to watch: Tire strategy shifts for the 2026 season',
      'summary':
          'Updated compound degradation profiles are expected to bring more aggressive undercut windows into play.',
      'color': AppColors.textMuted,
      'icon': Icons.tune_rounded,
    },
    {
      'tag': 'F1',
      'category': 'Formula 1',
      'timeAgo': '1d ago',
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
      'timeAgo': '2d ago',
      'readTime': '4 min read',
      'title': 'Aprilia optimistic about long-run pace in Buriram',
      'summary':
          'Improved rear grip under braking has given Aprilia riders more confidence over full grand prix distance.',
      'color': AppColors.motoGpOrange,
      'icon': Icons.two_wheeler_rounded,
    },
  ];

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
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.article_outlined,
                    color: AppColors.textSecondary,
                    size: 32,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No articles found',
                    style: AppTextStyles.titleMd(color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Try another category filter or search keyword.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySm(color: AppColors.textSecondary),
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
      return _buildArticleList(fallbackFiltered);
    }
    return StreamBuilder<List<NewsArticle>>(
      stream: FirestoreService.instance.watchArticles(
        category: _selectedFilter,
      ),
      builder: (context, snapshot) {
        if (kDebugMode && snapshot.hasError) {
          debugPrint(
            '[PaddockNewsScreen] Firestore error ($_selectedFilter): ${snapshot.error}',
          );
        }
        final remote = snapshot.data;
        final filtered = (remote != null && remote.isNotEmpty)
            ? remote.map((a) => a.toCardMap()).toList()
            : fallbackFiltered;
        return _buildArticleList(filtered);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final fallbackFiltered = _selectedFilter == 'All'
        ? _articles
        : _articles.where((a) => a['category'] == _selectedFilter).toList();
    final supportsRssFilter = _selectedFilter == 'All' ||
        _selectedFilter == 'Formula 1' ||
        _selectedFilter == 'MotoGP';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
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
                      children: [
                        Material(
                          color: AppColors.surface,
                          shape: const CircleBorder(
                            side: BorderSide(color: AppColors.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => Navigator.of(context).pop(),
                            child: const SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: AppColors.textPrimary,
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
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              height: 1.0,
                            ),
                          ),
                        ),
                        Material(
                          color: _showSearch
                              ? AppColors.surfaceElevated
                              : AppColors.surface,
                          shape: CircleBorder(
                            side: BorderSide(
                              color: _showSearch
                                  ? AppColors.primary
                                  : AppColors.border,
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
                      style: AppTextStyles.bodyMd(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Search paddock stories...',
                        hintStyle: AppTextStyles.bodyMd(
                          color: AppColors.textMuted,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        filled: true,
                        fillColor: AppColors.surface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(999),
                          borderSide: const BorderSide(color: AppColors.border),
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
                                  ? AppColors.textPrimary
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: isActive
                                    ? AppColors.textPrimary
                                    : AppColors.border,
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
                                        ? AppColors.background
                                        : AppColors.textSecondary,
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

            // 3. Articles (RSS -> Firestore -> Dummy)
            Expanded(
              child: supportsRssFilter
                  ? FutureBuilder<List<NewsArticle>>(
                      future: _rssNewsFuture,
                      builder: (context, snapshot) {
                        final allRss = snapshot.data;
                        if (allRss != null && allRss.isNotEmpty) {
                          final filteredRss = _selectedFilter == 'All'
                              ? allRss
                              : allRss
                                  .where((a) => a.category == _selectedFilter)
                                  .toList();
                          if (filteredRss.isNotEmpty) {
                            return _buildArticleList(
                              filteredRss.map((a) => a.toCardMap()).toList(),
                            );
                          }
                        }
                        return _buildFirestoreNewsFallback(fallbackFiltered);
                      },
                    )
                  : _buildFirestoreNewsFallback(fallbackFiltered),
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

  Widget _buildFallbackHero(Color accent) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.34),
            AppColors.surfaceElevated,
            AppColors.surface,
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
    final accent = (article['color'] as Color?) ?? AppColors.f1Red;
    final tag = ((article['tag'] as String?) ?? 'F1').toUpperCase();
    final isMotoGp = tag == 'MOTOGP';
    final badgeTextColor =
        isMotoGp ? AppColors.onMotoGpOrange : AppColors.onF1Red;
    final imageUrl = ((article['imageUrl'] as String?) ?? '').trim();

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
                      errorBuilder: (_, _, _) => _buildFallbackHero(accent),
                    )
                  else
                    _buildFallbackHero(accent),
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
                            AppColors.surface,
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
                          color: badgeTextColor,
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
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${article['timeAgo']} • ${article['readTime']}',
                    style: AppTextStyles.telemetrySm(
                      color: AppColors.textSecondary,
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

  Widget _buildFallbackThumb(Color accent) {
    return Container(
      width: 74,
      height: 74,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.24),
            AppColors.surfaceElevated,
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
    final accent = (article['color'] as Color?) ?? AppColors.f1Red;
    final tag = ((article['tag'] as String?) ?? 'F1').toUpperCase();
    final imageUrl = ((article['imageUrl'] as String?) ?? '').trim();

    final Color pillBg;
    final Color pillBorder;
    final Color pillText;

    if (tag == 'F1') {
      pillBg = AppColors.f1RedContainer;
      pillBorder = AppColors.f1Red.withValues(alpha: 0.5);
      pillText = AppColors.onF1RedContainer;
    } else if (tag == 'MOTOGP') {
      pillBg = AppColors.motoGpOrangeContainer;
      pillBorder = AppColors.motoGpOrange.withValues(alpha: 0.5);
      pillText = AppColors.onMotoGpOrangeContainer;
    } else {
      pillBg = AppColors.surfaceHighest;
      pillBorder = AppColors.outline;
      pillText = AppColors.textSecondary;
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
                      errorBuilder: (_, _, _) => _buildFallbackThumb(accent),
                    ),
                  ),
                )
              else
                _buildFallbackThumb(accent),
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
                              color: AppColors.textSecondary,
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
