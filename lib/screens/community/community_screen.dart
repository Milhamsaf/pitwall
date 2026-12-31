import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_strings.dart';
import '../../models/news_article.dart';
import '../../services/auth_service.dart';
import '../../services/community_service.dart';
import '../../services/motorsport_news_service.dart';
import '../../services/user_preferences_service.dart';
import '../../widgets/user_avatar_badge.dart';
import '../auth/login_screen.dart';
import '../news/article_detail_screen.dart';
import 'rider_voting_view.dart';

/// Halaman feed sosial Paddock Community terhubung penuh ke Cloud Firestore
/// (`community_posts` & subkoleksi `community_posts/{postId}/comments`).
class CommunityScreen extends StatefulWidget {
  final VoidCallback? onOpenProfile;

  const CommunityScreen({
    super.key,
    this.onOpenProfile,
  });

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  int _activeSection = 0; // 0 = Feed, 1 = Voting Rider
  String _selectedFilter = 'All'; // 'All' | 'F1' | 'MotoGP'
  late Stream<List<CommunityPost>> _postsStream;
  late Future<List<NewsArticle>> _newsFuture;

  static const List<NewsArticle> _fallbackCommunityNews = [
    NewsArticle(
      id: 'comm_f1_1',
      tag: 'F1',
      category: 'Formula 1',
      timeAgo: '2h ago',
      readTime: '3 min read',
      title: '2026 F1 Regulation Era: How 11 Constructors Shaped the Grid',
      summary:
          'Active aerodynamics and new power unit entries from Audi and Cadillac reshaped championship battles across all 24 rounds.',
      body:
          'The 2026 Formula 1 season delivered unprecedented tactical battles as 11 constructors adapted to active aerodynamics and next-generation hybrid power units.',
      author: 'PitWall F1 Desk',
      colorValue: 0xFFE10600,
      iconName: 'car',
    ),
    NewsArticle(
      id: 'comm_moto_1',
      tag: 'MOTOGP',
      category: 'MotoGP',
      timeAgo: '3h ago',
      readTime: '3 min read',
      title: 'MotoGP 2026 Paddock Debrief: Ducati vs Aprilia Title Showdown',
      summary:
          'Marc Márquez and Aprilia Racing produced a thrilling 22-round season packed with Sprint overtakes and late-braking duels.',
      body:
          'Throughout 22 rounds from Buriram to Valencia, Ducati Lenovo Team and Aprilia Racing pushed the 1000cc MotoGP era to its thrilling climax.',
      author: 'PitWall MotoGP Desk',
      colorValue: 0xFFFF6B00,
      iconName: 'bike',
    ),
    NewsArticle(
      id: 'comm_f1_2',
      tag: 'F1',
      category: 'Formula 1',
      timeAgo: '5h ago',
      readTime: '4 min read',
      title: 'Franco Colapinto & Alpine: Inside the Midfield Surge',
      summary:
          'A closer look at how BWT Alpine Formula One Team maximized qualifying pace and race-day strategy with Gasly and Colapinto.',
      body:
          'BWT Alpine Formula One Team found strong momentum in street and high-speed circuits with Pierre Gasly and Franco Colapinto pushing hard for points.',
      author: 'PitWall F1 Desk',
      colorValue: 0xFFE10600,
      iconName: 'car',
    ),
    NewsArticle(
      id: 'comm_moto_2',
      tag: 'MOTOGP',
      category: 'MotoGP',
      timeAgo: '6h ago',
      readTime: '3 min read',
      title: 'Rookie Impact: Toprak Razgatlıoğlu & Diogo Moreira in 2026',
      summary:
          'How the newest MotoGP arrivals adapted their braking and corner-exit styles against established factory champions.',
      body:
          'From late-braking stoppies to smooth tyre management, the 2026 MotoGP rookie class brought fresh energy to every Sprint and Sunday Grand Prix.',
      author: 'PitWall MotoGP Desk',
      colorValue: 0xFFFF6B00,
      iconName: 'bike',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _postsStream = CommunityService.instance.streamPosts();
    _newsFuture = MotorsportNewsService.instance.getArticles(limit: 16);
  }

  List<NewsArticle> _filterCommunityNews(List<NewsArticle> raw) {
    final source = raw.isNotEmpty ? raw : _fallbackCommunityNews;
    if (_selectedFilter == 'All') {
      return source.toList();
    }
    final targetIsMoto = _selectedFilter == 'MotoGP';
    final filtered = source.where((a) {
      final tag = a.tag.toLowerCase();
      final cat = a.category.toLowerCase();
      final isMoto = tag == 'motogp' || cat.contains('motogp');
      return targetIsMoto ? isMoto : !isMoto;
    }).toList();
    if (filtered.isNotEmpty) return filtered;
    return _fallbackCommunityNews
        .where((a) => targetIsMoto ? a.tag == 'MOTOGP' : a.tag == 'F1')
        .toList();
  }

  void _openAllCommunityNewsSheet({
    required String title,
    required Color accentColor,
    required List<NewsArticle> articles,
    required AppStrings strings,
    required PitWallPreferences prefs,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.maxContentWidth,
            ),
            child: DraggableScrollableSheet(
              initialChildSize: 0.78,
              minChildSize: 0.45,
              maxChildSize: 0.92,
              expand: false,
              builder: (sheetCtx, scrollController) {
                final palette = PitWallPalette.of(ctx);
                return Container(
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    border: Border(
                      top: BorderSide(color: palette.border),
                      left: BorderSide(color: palette.border),
                      right: BorderSide(color: palette.border),
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: palette.border,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 8, 10),
                        child: Row(
                          children: [
                            Container(
                              width: 3,
                              height: 16,
                              decoration: BoxDecoration(
                                color: accentColor,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.rajdhani(
                                      color: palette.textPrimary,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  Text(
                                    strings.isId
                                        ? '${articles.length} berita terbaru'
                                        : '${articles.length} latest articles',
                                    style: AppTextStyles.bodySm(
                                      color: palette.textMuted,
                                    ).copyWith(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              icon: Icon(
                                Icons.close_rounded,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(height: 1, color: palette.border),
                      Expanded(
                        child: ListView.separated(
                          controller: scrollController,
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          itemCount: articles.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, index) {
                            final article = articles[index];
                            return _CommunityNewsCard(
                              article: article,
                              discussLabel: strings.communityDiscussNews,
                              showSummary: true,
                              onRead: () {
                                Navigator.of(ctx).pop();
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ArticleDetailScreen(
                                      article: article.toCardMap(),
                                    ),
                                  ),
                                );
                              },
                              onDiscuss: () {
                                Navigator.of(ctx).pop();
                                final isMoto =
                                    article.tag.toUpperCase() == 'MOTOGP' ||
                                        article.category
                                            .toLowerCase()
                                            .contains('motogp');
                                _openCreatePostSheet(
                                  strings,
                                  prefs,
                                  initialCategoryOverride:
                                      isMoto ? 'MotoGP' : 'F1',
                                  initialText: '${article.title}\n\n',
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _retryFeed() {
    setState(() {
      _postsStream = CommunityService.instance.streamPosts();
    });
  }

  String _currentAuthorAvatar(PitWallPreferences prefs) {
    if (prefs.avatarBase64.isNotEmpty) return prefs.avatarBase64;
    if (prefs.avatarPreset.isNotEmpty) return 'preset:${prefs.avatarPreset}';
    return '';
  }

  String _currentAuthorName(PitWallPreferences prefs, User? user) {
    if (prefs.displayName.trim().isNotEmpty) {
      return prefs.displayName.trim();
    }
    final display = (user?.displayName ?? '').trim();
    if (display.isNotEmpty) return display;
    final email = (user?.email ?? '').trim();
    if (email.contains('@')) return email.split('@').first;
    return 'Paddock Member';
  }

  String _currentAuthorUsername(PitWallPreferences prefs, User? user) {
    if (prefs.username.trim().isNotEmpty) {
      return prefs.username
          .trim()
          .replaceFirst(RegExp(r'^@+'), '')
          .toLowerCase();
    }
    final email = (user?.email ?? '').trim();
    if (email.contains('@')) {
      return email
          .split('@')
          .first
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9_]'), '');
    }
    return 'paddock_fan';
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  bool _requireSignedIn(AppStrings strings) {
    if (AuthService.instance.currentUser != null) return true;
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final palette = PitWallPalette.of(ctx);
        return AlertDialog(
          backgroundColor: palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: palette.border),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.forum_rounded,
                color: AppColors.f1Red,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  strings.signInJoin,
                  style: AppTextStyles.titleMd(color: palette.textPrimary),
                ),
              ),
            ],
          ),
          content: Text(
            strings.communitySignInPrompt,
            style: AppTextStyles.bodySm(color: palette.textSecondary)
                .copyWith(height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                strings.cancel,
                style: AppTextStyles.labelMd(color: palette.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.f1Red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: Text(strings.signIn),
            ),
          ],
        );
      },
    );
    return false;
  }

  void _openCreatePostSheet(
    AppStrings strings,
    PitWallPreferences prefs, {
    String? initialCategoryOverride,
    String? initialText,
  }) {
    if (!_requireSignedIn(strings)) return;
    final user = AuthService.instance.currentUser;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _CreatePostSheet(
        strings: strings,
        authorName: _currentAuthorName(prefs, user),
        authorUsername: _currentAuthorUsername(prefs, user),
        authorAvatar: _currentAuthorAvatar(prefs),
        initialCategory: initialCategoryOverride ??
            (_selectedFilter == 'All' ? 'F1' : _selectedFilter),
        initialText: initialText,
      ),
    );
  }

  void _openEditPostSheet(CommunityPost post, AppStrings strings) {
    if (!_requireSignedIn(strings)) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _EditPostSheet(
        post: post,
        strings: strings,
      ),
    );
  }

  void _openCommentsSheet(
    CommunityPost post,
    AppStrings strings,
    PitWallPreferences prefs,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _CommentsBottomSheet(
        post: post,
        strings: strings,
        prefs: prefs,
        onRequireSignIn: () {
          Navigator.of(ctx).pop();
          _requireSignedIn(strings);
        },
      ),
    );
  }

  Future<void> _handleToggleLike(CommunityPost post, AppStrings strings) async {
    if (!_requireSignedIn(strings)) return;
    try {
      await CommunityService.instance.toggleLike(post: post);
    } catch (e) {
      _showErrorSnackBar(
        'Gagal memperbarui like: ${CommunityService.formatError(e)}',
      );
    }
  }

  Future<void> _handleDeletePost(CommunityPost post, AppStrings strings) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final palette = PitWallPalette.of(ctx);
        return AlertDialog(
          backgroundColor: palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: palette.border),
          ),
          title: Text(
            strings.communityDeletePost,
            style: AppTextStyles.titleMd(color: palette.textPrimary),
          ),
          content: Text(
            strings.isId
                ? 'Postingan ini akan dihapus secara permanen dari Paddock Community.'
                : 'This post will be permanently removed from Paddock Community.',
            style: AppTextStyles.bodySm(color: palette.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(strings.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.f1Red,
                foregroundColor: Colors.white,
              ),
              child: Text(strings.isId ? 'Hapus' : 'Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    try {
      await CommunityService.instance.deletePost(post.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isId ? 'Postingan berhasil dihapus.' : 'Post deleted.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      _showErrorSnackBar(
        'Gagal menghapus postingan: ${CommunityService.formatError(e)}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.instance.authStateChanges,
      initialData: AuthService.instance.currentUser,
      builder: (context, authSnapshot) {
        final currentUser = authSnapshot.data ?? AuthService.instance.currentUser;

        return ValueListenableBuilder<PitWallPreferences>(
          valueListenable: UserPreferencesService.instance.notifier,
          builder: (context, prefs, _) {
            final strings = AppStrings.of(prefs.language);
            final palette = PitWallPalette.of(context);

            return SafeArea(
              child: Column(
                children: [
                  // 1. Sticky Header + Horizontal Filter Chips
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
                          padding: const EdgeInsets.fromLTRB(16, 11, 16, 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          strings.communityTitle,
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
                                        const SizedBox(height: 3),
                                        Text(
                                          strings.communitySubtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.bodySm(
                                            color: palette.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (widget.onOpenProfile != null)
                                    UserAvatarBadge(
                                      size: 36,
                                      borderColor: _selectedFilter == 'MotoGP'
                                          ? AppColors.motoGpOrange
                                          : AppColors.f1Red,
                                      onTap: widget.onOpenProfile,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              // Thin Top Section Switcher: Feed | Voting Rider
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: palette.surfaceLow,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: palette.border),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _CommunitySectionTab(
                                        label: 'Feed',
                                        isActive: _activeSection == 0,
                                        onTap: () => setState(
                                          () => _activeSection = 0,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: _CommunitySectionTab(
                                        label: strings.isId
                                            ? 'Voting Rider'
                                            : 'Rider Voting',
                                        isActive: _activeSection == 1,
                                        onTap: () => setState(
                                          () => _activeSection = 1,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_activeSection == 0) ...[
                                const SizedBox(height: 10),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      _FilterChipPill(
                                        label: strings.communityFilterAll,
                                        isSelected: _selectedFilter == 'All',
                                        accentColor: AppColors.textPrimary,
                                        onTap: () => setState(
                                          () => _selectedFilter = 'All',
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _FilterChipPill(
                                        label: 'Formula 1',
                                        isSelected: _selectedFilter == 'F1',
                                        accentColor: AppColors.f1Red,
                                        onTap: () => setState(
                                          () => _selectedFilter = 'F1',
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _FilterChipPill(
                                        label: 'MotoGP',
                                        isSelected: _selectedFilter == 'MotoGP',
                                        accentColor: AppColors.motoGpOrange,
                                        onTap: () => setState(
                                          () => _selectedFilter = 'MotoGP',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 2. Body: Real-time Feed OR Real-time Rider Voting
                  Expanded(
                    child: _activeSection == 1
                        ? const RiderVotingView()
                        : StreamBuilder<List<CommunityPost>>(
                      stream: _postsStream,
                      builder: (context, snapshot) {
                        if (kDebugMode && snapshot.hasError) {
                          debugPrint(
                            '[CommunityScreen] Firestore stream error: ${snapshot.error}',
                          );
                        }

                        final isWaiting =
                            snapshot.connectionState == ConnectionState.waiting &&
                                !snapshot.hasData;
                        final hasError = snapshot.hasError;
                        final allPosts =
                            snapshot.data ?? const <CommunityPost>[];
                        final posts = CommunityService.filterPosts(
                          allPosts,
                          _selectedFilter,
                        );

                        return Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppTheme.maxContentWidth,
                            ),
                            child: ListView(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 12, 16, 28),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: _QuickComposerCard(
                                    hintText: strings.communityComposerHint,
                                    onTap: () =>
                                        _openCreatePostSheet(strings, prefs),
                                  ),
                                ),

                                // Series-Filtered Community News Strip (F1 / MotoGP / Combined)
                                FutureBuilder<List<NewsArticle>>(
                                  future: _newsFuture,
                                  builder: (context, newsSnap) {
                                    final newsItems = _filterCommunityNews(
                                      newsSnap.data ?? const <NewsArticle>[],
                                    );
                                    if (newsItems.isEmpty) {
                                      return const SizedBox.shrink();
                                    }
                                    final stripTitle = _selectedFilter == 'F1'
                                        ? strings.communityNewsF1Title
                                        : (_selectedFilter == 'MotoGP'
                                            ? strings.communityNewsMotoTitle
                                            : strings.communityNewsAllTitle);
                                    final stripAccent =
                                        _selectedFilter == 'MotoGP'
                                            ? AppColors.motoGpOrange
                                            : AppColors.f1Red;

                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 16),
                                      child: _CommunityNewsStrip(
                                        title: stripTitle,
                                        accentColor: stripAccent,
                                        articles: newsItems,
                                        discussLabel:
                                            strings.communityDiscussNews,
                                        seeAllLabel:
                                            strings.communitySeeAllNews,
                                        onSeeAll: () =>
                                            _openAllCommunityNewsSheet(
                                          title: stripTitle,
                                          accentColor: stripAccent,
                                          articles: newsItems,
                                          strings: strings,
                                          prefs: prefs,
                                        ),
                                        onReadArticle: (article) {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  ArticleDetailScreen(
                                                article: article.toCardMap(),
                                              ),
                                            ),
                                          );
                                        },
                                        onDiscussArticle: (article) {
                                          final isMoto =
                                              article.tag.toUpperCase() ==
                                                      'MOTOGP' ||
                                                  article.category
                                                      .toLowerCase()
                                                      .contains('motogp');
                                          _openCreatePostSheet(
                                            strings,
                                            prefs,
                                            initialCategoryOverride:
                                                isMoto ? 'MotoGP' : 'F1',
                                            initialText:
                                                '${article.title}\n\n',
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),
                                if (isWaiting)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 48),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.f1Red,
                                        strokeWidth: 2.5,
                                      ),
                                    ),
                                  )
                                else if (hasError)
                                  _FeedStatusCard(
                                    icon: Icons.cloud_off_rounded,
                                    accentColor: AppColors.error,
                                    title: strings.isId
                                        ? 'Gagal memuat Paddock Community'
                                        : 'Failed to load Paddock Community',
                                    message: CommunityService.formatError(
                                      snapshot.error!,
                                    ),
                                    actionLabel:
                                        strings.isId ? 'Coba Lagi' : 'Retry',
                                    onAction: _retryFeed,
                                  )
                                else if (posts.isEmpty)
                                  _FeedStatusCard(
                                    icon: Icons.forum_outlined,
                                    accentColor: AppColors.f1Red,
                                    title: strings.isId
                                        ? 'Belum ada postingan'
                                        : 'No posts yet',
                                    message: strings.isId
                                        ? 'Jadilah yang pertama berbagi diskusi atau momen F1 & MotoGP di Paddock Community!'
                                        : 'Be the first to share an F1 or MotoGP discussion in Paddock Community!',
                                    actionLabel: strings.communityCreatePost,
                                    onAction: () =>
                                        _openCreatePostSheet(strings, prefs),
                                  )
                                else
                                  ...posts.map((post) {
                                    final isLiked = currentUser != null &&
                                        post.likedBy.contains(currentUser.uid);
                                    final isOwner = currentUser != null &&
                                        post.authorUid == currentUser.uid;

                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 12),
                                      child: _CommunityPostCard(
                                        key: ValueKey(post.id),
                                        post: post,
                                        isLiked: isLiked,
                                        isOwner: isOwner,
                                        strings: strings,
                                        onLike: () =>
                                            _handleToggleLike(post, strings),
                                        onComment: () => _openCommentsSheet(
                                          post,
                                          strings,
                                          prefs,
                                        ),
                                        onEdit: isOwner
                                            ? () => _openEditPostSheet(
                                                  post,
                                                  strings,
                                                )
                                            : null,
                                        onDelete: isOwner
                                            ? () =>
                                                _handleDeletePost(post, strings)
                                            : null,
                                      ),
                                    );
                                  }),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _CommunitySectionTab extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _CommunitySectionTab({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
        decoration: BoxDecoration(
          color: isActive ? palette.textPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.labelSm(
            color: isActive ? palette.background : palette.textSecondary,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _FeedStatusCard extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  const _FeedStatusCard({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              shape: BoxShape.circle,
              border: Border.all(color: accentColor.withValues(alpha: 0.4)),
            ),
            child: Icon(icon, color: accentColor, size: 26),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.titleMd(color: palette.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySm(color: palette.textSecondary)
                .copyWith(height: 1.45),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onAction,
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            child: Text(
              actionLabel,
              style: AppTextStyles.labelMd(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color accentColor;
  final VoidCallback onTap;

  const _FilterChipPill({
    required this.label,
    required this.isSelected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final isNeutralAccent = accentColor == AppColors.textPrimary;
    return Material(
      color: isSelected
          ? (isNeutralAccent ? palette.textPrimary : accentColor)
          : palette.surface,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isSelected ? Colors.transparent : palette.border,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.labelSm(
              color: isSelected
                  ? (isNeutralAccent ? palette.background : Colors.white)
                  : palette.textSecondary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickComposerCard extends StatelessWidget {
  final String hintText;
  final VoidCallback onTap;

  const _QuickComposerCard({
    required this.hintText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              const UserAvatarBadge(
                size: 38,
                borderColor: AppColors.f1Red,
                borderWidth: 1.5,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surfaceLow,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: palette.border),
                  ),
                  child: Text(
                    hintText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySm(
                      color: palette.textMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.f1Red.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.f1Red.withValues(alpha: 0.4),
                  ),
                ),
                child: const Icon(
                  Icons.add_photo_alternate_rounded,
                  color: AppColors.f1Red,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommunityPostCard extends StatelessWidget {
  final CommunityPost post;
  final bool isLiked;
  final bool isOwner;
  final AppStrings strings;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _CommunityPostCard({
    super.key,
    required this.post,
    required this.isLiked,
    required this.isOwner,
    required this.strings,
    required this.onLike,
    required this.onComment,
    this.onEdit,
    this.onDelete,
  });

  Color _seriesBadgeColor(String category) {
    switch (category.toLowerCase()) {
      case 'f1':
        return AppColors.f1Red;
      case 'motogp':
        return AppColors.motoGpOrange;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final badgeColor = _seriesBadgeColor(post.category);
    final timeAgo = CommunityService.formatTimeAgo(
      post.createdAt,
      isId: strings.isId,
    );

    Uint8List? imageBytes;
    if (post.imageBase64 != null && post.imageBase64!.isNotEmpty) {
      try {
        imageBytes = base64Decode(post.imageBase64!);
      } catch (_) {}
    }

    final palette = PitWallPalette.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
        boxShadow: palette.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Author Row
          Row(
            children: [
              UserAvatarBadge(
                overrideAvatar: post.authorAvatar,
                overrideName: post.authorName,
                authorUid: post.authorUid,
                borderColor: badgeColor,
                borderWidth: 1.4,
                size: 40,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            post.authorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleSm(
                              color: palette.textPrimary,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: badgeColor.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            post.category.toUpperCase(),
                            style: AppTextStyles.telemetrySm(
                              color: badgeColor == AppColors.textSecondary
                                  ? palette.textPrimary
                                  : badgeColor,
                            ).copyWith(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      post.isEdited
                          ? '@${post.authorUsername} • $timeAgo • ${strings.communityEditedLabel}'
                          : '@${post.authorUsername} • $timeAgo',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySm(
                        color: palette.textSecondary,
                      ).copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              if (isOwner && (onEdit != null || onDelete != null))
                PopupMenuButton<String>(
                  color: palette.surfaceElevated,
                  icon: Icon(
                    Icons.more_horiz_rounded,
                    color: palette.textSecondary,
                    size: 20,
                  ),
                  onSelected: (value) {
                    if (value == 'edit' && onEdit != null) onEdit!();
                    if (value == 'delete' && onDelete != null) onDelete!();
                  },
                  itemBuilder: (_) => [
                    if (onEdit != null)
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              color: palette.textPrimary,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              strings.communityEditPost,
                              style: AppTextStyles.bodySm(
                                color: palette.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (onDelete != null)
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.f1Red,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              strings.communityDeletePost,
                              style: AppTextStyles.bodySm(
                                color: AppColors.f1Red,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          ),

          const SizedBox(height: 11),

          // Post Body Text
          Text(
            post.content,
            style: AppTextStyles.bodyMd(
              color: palette.textPrimary,
            ).copyWith(height: 1.45, fontSize: 13.8),
          ),

          // Optional Attached Photo
          if (imageBytes != null) ...[
            const SizedBox(height: 11),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: Image.memory(
                  imageBytes,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],

          const SizedBox(height: 10),
          Divider(
            color: palette.border,
            height: 1,
          ),
          const SizedBox(height: 4),

          // Bottom Action Row: Like + Comment
          Row(
            children: [
              InkWell(
                onTap: onLike,
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedScale(
                        scale: isLiked ? 1.18 : 1.0,
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutBack,
                        child: Icon(
                          isLiked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 19,
                          color: isLiked
                              ? AppColors.f1Red
                              : palette.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${post.likedBy.length}',
                        style: AppTextStyles.telemetrySm(
                          color: isLiked
                              ? AppColors.f1Red
                              : palette.textSecondary,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: onComment,
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        post.commentCount > 0
                            ? Icons.chat_bubble_rounded
                            : Icons.chat_bubble_outline_rounded,
                        size: 18,
                        color: post.commentCount > 0
                            ? palette.textPrimary
                            : palette.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${post.commentCount} ${strings.communityCommentsTitle}',
                        style: AppTextStyles.telemetrySm(
                          color: post.commentCount > 0
                              ? palette.textPrimary
                              : palette.textSecondary,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Live Latest-Comment Preview when post has comments
          if (post.commentCount > 0) ...[
            const SizedBox(height: 6),
            _LatestCommentPreview(
              postId: post.id,
              commentCount: post.commentCount,
              strings: strings,
              onTap: onComment,
            ),
          ],
        ],
      ),
    );
  }
}

/// Preview real-time komentar terakhir di bawah kartu postingan.
class _LatestCommentPreview extends StatefulWidget {
  final String postId;
  final int commentCount;
  final AppStrings strings;
  final VoidCallback onTap;

  const _LatestCommentPreview({
    required this.postId,
    required this.commentCount,
    required this.strings,
    required this.onTap,
  });

  @override
  State<_LatestCommentPreview> createState() => _LatestCommentPreviewState();
}

class _LatestCommentPreviewState extends State<_LatestCommentPreview> {
  late Stream<CommunityComment?> _latestStream;

  @override
  void initState() {
    super.initState();
    _latestStream =
        CommunityService.instance.streamLatestComment(widget.postId);
  }

  @override
  void didUpdateWidget(covariant _LatestCommentPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.postId != widget.postId) {
      _latestStream =
          CommunityService.instance.streamLatestComment(widget.postId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CommunityComment?>(
      stream: _latestStream,
      builder: (context, snapshot) {
        final latest = snapshot.data;
        final viewAllLabel = widget.strings.isId
            ? (widget.commentCount > 1
                ? 'Lihat semua ${widget.commentCount} komentar'
                : 'Lihat komentar')
            : (widget.commentCount > 1
                ? 'View all ${widget.commentCount} comments'
                : 'View comment');

        final palette = PitWallPalette.of(context);
        return Material(
          color: palette.surfaceLow,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: palette.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (latest != null) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: RichText(
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '@${latest.authorUsername}  ',
                                  style: AppTextStyles.labelSm(
                                    color: palette.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(
                                  text: latest.content,
                                  style: AppTextStyles.bodySm(
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    viewAllLabel,
                    style: AppTextStyles.labelSm(
                      color: palette.textMuted,
                      fontWeight: FontWeight.w600,
                    ).copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CommunityNewsStrip extends StatelessWidget {
  final String title;
  final Color accentColor;
  final List<NewsArticle> articles;
  final String discussLabel;
  final String seeAllLabel;
  final VoidCallback onSeeAll;
  final ValueChanged<NewsArticle> onReadArticle;
  final ValueChanged<NewsArticle> onDiscussArticle;

  const _CommunityNewsStrip({
    required this.title,
    required this.accentColor,
    required this.articles,
    required this.discussLabel,
    required this.seeAllLabel,
    required this.onSeeAll,
    required this.onReadArticle,
    required this.onDiscussArticle,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final preview = articles.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 13,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                title.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelSm(
                  color: palette.textSecondary,
                  fontWeight: FontWeight.w700,
                ).copyWith(letterSpacing: 0.7, fontSize: 10.5),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: onSeeAll,
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Text(
                  seeAllLabel,
                  style: AppTextStyles.labelSm(
                    color: accentColor,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: 11),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final useSideBySide =
                constraints.maxWidth >= 420 && preview.length == 2;
            if (useSideBySide) {
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _CommunityNewsCard(
                        article: preview[0],
                        discussLabel: discussLabel,
                        onRead: () => onReadArticle(preview[0]),
                        onDiscuss: () => onDiscussArticle(preview[0]),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _CommunityNewsCard(
                        article: preview[1],
                        discussLabel: discussLabel,
                        onRead: () => onReadArticle(preview[1]),
                        onDiscuss: () => onDiscussArticle(preview[1]),
                      ),
                    ),
                  ],
                ),
              );
            }
            return Column(
              children: List.generate(preview.length, (index) {
                final article = preview[index];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == preview.length - 1 ? 0 : 8,
                  ),
                  child: _CommunityNewsCard(
                    article: article,
                    discussLabel: discussLabel,
                    onRead: () => onReadArticle(article),
                    onDiscuss: () => onDiscussArticle(article),
                  ),
                );
              }),
            );
          },
        ),
      ],
    );
  }
}

class _CommunityNewsCard extends StatelessWidget {
  final NewsArticle article;
  final String discussLabel;
  final bool showSummary;
  final VoidCallback onRead;
  final VoidCallback onDiscuss;

  const _CommunityNewsCard({
    required this.article,
    required this.discussLabel,
    this.showSummary = false,
    required this.onRead,
    required this.onDiscuss,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final isMoto = article.tag.toUpperCase() == 'MOTOGP' ||
        article.category.toLowerCase().contains('motogp');
    final badgeColor = isMoto ? AppColors.motoGpOrange : AppColors.f1Red;

    return Material(
      color: showSummary ? palette.surfaceLow : palette.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: palette.border),
      ),
      child: InkWell(
        onTap: onRead,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      isMoto ? 'MOTOGP' : 'F1',
                      style: AppTextStyles.telemetrySm(
                        color: badgeColor,
                      ).copyWith(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      article.timeAgo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.telemetrySm(
                        color: palette.textMuted,
                      ).copyWith(fontSize: 9.5),
                    ),
                  ),
                  GestureDetector(
                    onTap: onDiscuss,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 11,
                          color: badgeColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          discussLabel,
                          style: AppTextStyles.labelSm(
                            color: badgeColor,
                            fontWeight: FontWeight.w600,
                          ).copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                article.title,
                maxLines: showSummary ? 3 : 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleSm(
                  color: palette.textPrimary,
                ).copyWith(
                  fontSize: 12.8,
                  height: 1.3,
                ),
              ),
              if (showSummary && article.summary.trim().isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  article.summary.trim(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySm(
                    color: palette.textSecondary,
                  ).copyWith(fontSize: 11.5, height: 1.4),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InlineErrorBanner extends StatelessWidget {
  final String message;

  const _InlineErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.error_outline_rounded,
              color: AppColors.error,
              size: 16,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySm(color: palette.textPrimary)
                  .copyWith(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// Modal Bottom Sheet untuk membuat postingan baru (teks + tag seri + foto terkompresi).
class _CreatePostSheet extends StatefulWidget {
  final AppStrings strings;
  final String authorName;
  final String authorUsername;
  final String authorAvatar;
  final String initialCategory;
  final String? initialText;

  const _CreatePostSheet({
    required this.strings,
    required this.authorName,
    required this.authorUsername,
    required this.authorAvatar,
    required this.initialCategory,
    this.initialText,
  });

  @override
  State<_CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends State<_CreatePostSheet> {
  final TextEditingController _contentController = TextEditingController();
  late String _selectedCategory;
  String? _imageBase64;
  Uint8List? _imagePreviewBytes;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedCategory =
        widget.initialCategory == 'MotoGP' ? 'MotoGP' : 'F1';
    if (widget.initialText != null && widget.initialText!.isNotEmpty) {
      _contentController.text = widget.initialText!;
    }
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 55,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (bytes.length > 220 * 1024) {
        if (!mounted) return;
        setState(() => _errorMessage = widget.strings.communityPhotoTooLarge);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.strings.communityPhotoTooLarge),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      setState(() {
        _errorMessage = null;
        _imagePreviewBytes = bytes;
        _imageBase64 = base64Encode(bytes);
      });
    } catch (e) {
      if (!mounted) return;
      final msg = 'Gagal memilih foto: $e';
      setState(() => _errorMessage = msg);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _submit() async {
    final text = _contentController.text.trim();
    if (text.isEmpty || _isSubmitting) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      await CommunityService.instance.createPost(
        authorName: widget.authorName,
        authorUsername: widget.authorUsername,
        authorAvatar: widget.authorAvatar,
        category: _selectedCategory,
        content: text,
        imageBase64: _imageBase64,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.strings.communityPostSuccess),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final msg = 'Gagal memposting: ${CommunityService.formatError(e)}';
      setState(() {
        _isSubmitting = false;
        _errorMessage = msg;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: Container(
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(
                top: BorderSide(color: palette.border),
                left: BorderSide(color: palette.border),
                right: BorderSide(color: palette.border),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: palette.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.strings.communityCreatePost,
                        style: GoogleFonts.rajdhani(
                          color: palette.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 8),
                    _InlineErrorBanner(message: _errorMessage!),
                  ],
                  const SizedBox(height: 8),

                  // Series Tag Selector (Formula 1 / MotoGP)
                  Wrap(
                    spacing: 8,
                    children: [
                      _FilterChipPill(
                        label: 'Formula 1',
                        isSelected: _selectedCategory == 'F1',
                        accentColor: AppColors.f1Red,
                        onTap: () => setState(() => _selectedCategory = 'F1'),
                      ),
                      _FilterChipPill(
                        label: 'MotoGP',
                        isSelected: _selectedCategory == 'MotoGP',
                        accentColor: AppColors.motoGpOrange,
                        onTap: () =>
                            setState(() => _selectedCategory = 'MotoGP'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: _contentController,
                    maxLines: 5,
                    minLines: 3,
                    maxLength: 500,
                    onChanged: (_) => setState(() {}),
                    style: AppTextStyles.bodyMd(color: palette.textPrimary),
                    decoration: InputDecoration(
                      hintText: widget.strings.communityComposerHint,
                      hintStyle: AppTextStyles.bodySm(
                        color: palette.textMuted,
                      ),
                      filled: true,
                      fillColor: palette.surfaceLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: palette.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: palette.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: AppColors.f1Red,
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),

                  if (_imagePreviewBytes != null) ...[
                    const SizedBox(height: 8),
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.memory(
                            _imagePreviewBytes!,
                            width: double.infinity,
                            height: 160,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Material(
                            color: Colors.black.withValues(alpha: 0.65),
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () => setState(() {
                                _imagePreviewBytes = null;
                                _imageBase64 = null;
                              }),
                              customBorder: const CircleBorder(),
                              child: const Padding(
                                padding: EdgeInsets.all(6),
                                child: Icon(
                                  Icons.close_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 14),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: _isSubmitting ? null : _pickImage,
                        icon: Icon(
                          Icons.photo_library_rounded,
                          size: 16,
                          color: palette.textPrimary,
                        ),
                        label: Text(
                          _imagePreviewBytes == null
                              ? widget.strings.communityAddPhoto
                              : widget.strings.communityChangePhoto,
                          style: AppTextStyles.labelSm(
                            color: palette.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: palette.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: (_contentController.text.trim().isEmpty ||
                                _isSubmitting)
                            ? null
                            : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.f1Red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 11,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                widget.strings.communityPostBtn,
                                style: AppTextStyles.labelMd(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Modal Bottom Sheet untuk mengedit postingan milik sendiri (Update).
class _EditPostSheet extends StatefulWidget {
  final CommunityPost post;
  final AppStrings strings;

  const _EditPostSheet({
    required this.post,
    required this.strings,
  });

  @override
  State<_EditPostSheet> createState() => _EditPostSheetState();
}

class _EditPostSheetState extends State<_EditPostSheet> {
  late final TextEditingController _contentController;
  late String _selectedCategory;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _contentController = TextEditingController(text: widget.post.content);
    final normCat = widget.post.category.trim().toLowerCase();
    _selectedCategory = normCat == 'motogp' ? 'MotoGP' : 'F1';
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _contentController.text.trim();
    if (text.isEmpty || _isSaving) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      await CommunityService.instance.updatePost(
        postId: widget.post.id,
        content: text,
        category: _selectedCategory,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.strings.communityPostUpdated),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final msg =
          'Gagal memperbarui postingan: ${CommunityService.formatError(e)}';
      setState(() {
        _isSaving = false;
        _errorMessage = msg;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: Container(
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(
                top: BorderSide(color: palette.border),
                left: BorderSide(color: palette.border),
                right: BorderSide(color: palette.border),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: palette.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.strings.communityEditPost,
                        style: GoogleFonts.rajdhani(
                          color: palette.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 8),
                    _InlineErrorBanner(message: _errorMessage!),
                  ],
                  const SizedBox(height: 8),

                  // Series Tag Selector (Formula 1 / MotoGP)
                  Wrap(
                    spacing: 8,
                    children: [
                      _FilterChipPill(
                        label: 'Formula 1',
                        isSelected: _selectedCategory == 'F1',
                        accentColor: AppColors.f1Red,
                        onTap: () => setState(() => _selectedCategory = 'F1'),
                      ),
                      _FilterChipPill(
                        label: 'MotoGP',
                        isSelected: _selectedCategory == 'MotoGP',
                        accentColor: AppColors.motoGpOrange,
                        onTap: () =>
                            setState(() => _selectedCategory = 'MotoGP'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: _contentController,
                    maxLines: 5,
                    minLines: 3,
                    maxLength: 500,
                    onChanged: (_) => setState(() {}),
                    style: AppTextStyles.bodyMd(color: palette.textPrimary),
                    decoration: InputDecoration(
                      hintText: widget.strings.communityComposerHint,
                      hintStyle: AppTextStyles.bodySm(
                        color: palette.textMuted,
                      ),
                      filled: true,
                      fillColor: palette.surfaceLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: palette.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: palette.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: AppColors.f1Red,
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed:
                            _isSaving ? null : () => Navigator.of(context).pop(),
                        child: Text(
                          widget.strings.cancel,
                          style: AppTextStyles.labelMd(
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: (_contentController.text.trim().isEmpty ||
                                _isSaving)
                            ? null
                            : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.f1Red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 11,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                widget.strings.saveChanges,
                                style: AppTextStyles.labelMd(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Comments Bottom Sheet real-time terhubung langsung ke
/// `community_posts/{postId}/comments` di Cloud Firestore.
class _CommentsBottomSheet extends StatefulWidget {
  final CommunityPost post;
  final AppStrings strings;
  final PitWallPreferences prefs;
  final VoidCallback onRequireSignIn;

  const _CommentsBottomSheet({
    required this.post,
    required this.strings,
    required this.prefs,
    required this.onRequireSignIn,
  });

  @override
  State<_CommentsBottomSheet> createState() => _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends State<_CommentsBottomSheet> {
  final TextEditingController _commentController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late Stream<List<CommunityComment>> _commentsStream;
  bool _sending = false;
  String? _actionError;

  @override
  void initState() {
    super.initState();
    _commentsStream = CommunityService.instance.streamComments(widget.post.id);
  }

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _retryComments() {
    setState(() {
      _commentsStream =
          CommunityService.instance.streamComments(widget.post.id);
    });
  }

  void _showError(String msg) {
    if (!mounted) return;
    setState(() => _actionError = msg);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _sendComment() async {
    final user = AuthService.instance.currentUser;
    if (user == null) {
      widget.onRequireSignIn();
      return;
    }
    final text = _commentController.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() {
      _sending = true;
      _actionError = null;
    });
    try {
      final avatar = widget.prefs.avatarBase64.isNotEmpty
          ? widget.prefs.avatarBase64
          : (widget.prefs.avatarPreset.isNotEmpty
              ? 'preset:${widget.prefs.avatarPreset}'
              : '');
      final name = widget.prefs.displayName.trim().isNotEmpty
          ? widget.prefs.displayName.trim()
          : ((user.displayName ?? '').trim().isNotEmpty
              ? user.displayName!.trim()
              : (user.email?.split('@').first ?? 'Paddock Member'));
      final username = widget.prefs.username.trim().isNotEmpty
          ? widget.prefs.username
              .trim()
              .replaceFirst(RegExp(r'^@+'), '')
              .toLowerCase()
          : (user.email?.split('@').first.toLowerCase() ?? 'paddock_fan');

      await CommunityService.instance.addComment(
        postId: widget.post.id,
        authorName: name,
        authorUsername: username,
        authorAvatar: avatar,
        content: text,
      );
      _commentController.clear();
      if (_scrollController.hasClients) {
        await Future<void>.delayed(const Duration(milliseconds: 120));
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          );
        }
      }
    } catch (e) {
      _showError(
        'Gagal mengirim komentar: ${CommunityService.formatError(e)}',
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _handleEditComment(CommunityComment comment) async {
    final editCtrl = TextEditingController(text: comment.content);
    final updatedText = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final palette = PitWallPalette.of(ctx);
        return AlertDialog(
          backgroundColor: palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: palette.border),
          ),
          title: Text(
            widget.strings.communityEditComment,
            style: AppTextStyles.titleMd(color: palette.textPrimary),
          ),
          content: TextField(
            controller: editCtrl,
            maxLines: 4,
            minLines: 2,
            autofocus: true,
            style: AppTextStyles.bodySm(color: palette.textPrimary),
            decoration: InputDecoration(
              hintText: widget.strings.communityCommentHint,
              filled: true,
              fillColor: palette.surfaceLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: palette.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: palette.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.f1Red),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(widget.strings.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                final trimmed = editCtrl.text.trim();
                if (trimmed.isEmpty) return;
                Navigator.of(ctx).pop(trimmed);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.f1Red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: Text(widget.strings.saveChanges),
            ),
          ],
        );
      },
    );
    editCtrl.dispose();

    if (updatedText == null || updatedText == comment.content) return;

    try {
      setState(() => _actionError = null);
      await CommunityService.instance.updateComment(
        postId: widget.post.id,
        commentId: comment.id,
        content: updatedText,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.strings.communityCommentUpdated),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      _showError(
        'Gagal mengedit komentar: ${CommunityService.formatError(e)}',
      );
    }
  }

  Future<void> _handleDeleteComment(CommunityComment comment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final palette = PitWallPalette.of(ctx);
        return AlertDialog(
          backgroundColor: palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: palette.border),
          ),
          title: Text(
            widget.strings.communityDeleteComment,
            style: AppTextStyles.titleMd(color: palette.textPrimary),
          ),
          content: Text(
            widget.strings.isId
                ? 'Hapus komentar ini secara permanen?'
                : 'Permanently delete this comment?',
            style: AppTextStyles.bodySm(color: palette.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(widget.strings.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.f1Red,
                foregroundColor: Colors.white,
              ),
              child: Text(widget.strings.isId ? 'Hapus' : 'Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    try {
      setState(() => _actionError = null);
      await CommunityService.instance.deleteComment(
        postId: widget.post.id,
        commentId: comment.id,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.strings.communityCommentDeleted),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      _showError(
        'Gagal menghapus komentar: ${CommunityService.formatError(e)}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: AppTheme.maxContentWidth,
            maxHeight: MediaQuery.of(context).size.height * 0.78,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(
                top: BorderSide(color: palette.border),
                left: BorderSide(color: palette.border),
                right: BorderSide(color: palette.border),
              ),
            ),
            child: StreamBuilder<List<CommunityComment>>(
              stream: _commentsStream,
              builder: (context, snapshot) {
                final comments = snapshot.data ?? const <CommunityComment>[];
                final isWaiting =
                    snapshot.connectionState == ConnectionState.waiting &&
                        !snapshot.hasData;
                final liveCount = snapshot.hasData
                    ? comments.length
                    : widget.post.commentCount;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: palette.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 8, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${widget.strings.communityCommentsTitle} ($liveCount)',
                            style: GoogleFonts.rajdhani(
                              color: palette.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: Icon(
                              Icons.close_rounded,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Context strip of the parent post
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: palette.surfaceLow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: palette.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${widget.post.authorName} (@${widget.post.authorUsername})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelSm(
                              color: palette.textSecondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.post.content,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySm(
                              color: palette.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_actionError != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                        child: _InlineErrorBanner(message: _actionError!),
                      ),
                    Divider(
                      color: palette.border,
                      height: 1,
                    ),
                    Expanded(
                      child: isWaiting
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.f1Red,
                                strokeWidth: 2.4,
                              ),
                            )
                          : snapshot.hasError
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _InlineErrorBanner(
                                          message:
                                              'Gagal memuat komentar: ${CommunityService.formatError(snapshot.error!)}',
                                        ),
                                        const SizedBox(height: 12),
                                        OutlinedButton(
                                          onPressed: _retryComments,
                                          child: Text(
                                            widget.strings.isId
                                                ? 'Coba Lagi'
                                                : 'Retry',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : comments.isEmpty
                                  ? Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(24),
                                        child: Text(
                                          widget.strings.communityNoComments,
                                          textAlign: TextAlign.center,
                                          style: AppTextStyles.bodySm(
                                            color: palette.textSecondary,
                                          ),
                                        ),
                                      ),
                                    )
                                  : ListView.separated(
                                      controller: _scrollController,
                                      padding: const EdgeInsets.all(16),
                                      itemCount: comments.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(height: 12),
                                      itemBuilder: (context, i) {
                                        final c = comments[i];
                                        final currentUid = AuthService
                                            .instance.currentUser?.uid;
                                        final isCommentOwner =
                                            currentUid != null &&
                                                c.authorUid == currentUid;
                                        final timeAgo =
                                            CommunityService.formatTimeAgo(
                                          c.createdAt,
                                          isId: widget.strings.isId,
                                        );
                                        return Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            UserAvatarBadge(
                                              overrideAvatar: c.authorAvatar,
                                              overrideName: c.authorName,
                                              authorUid: c.authorUid,
                                              borderColor: palette.border,
                                              borderWidth: 1.2,
                                              size: 32,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 9,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: palette.surfaceLow,
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                  border: Border.all(
                                                    color: palette.border,
                                                  ),
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: Row(
                                                            children: [
                                                              Flexible(
                                                                child: Text(
                                                                  c.authorName,
                                                                  maxLines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  style: AppTextStyles
                                                                      .labelMd(
                                                                    color: palette
                                                                        .textPrimary,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700,
                                                                  ),
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                width: 6,
                                                              ),
                                                              Flexible(
                                                                child: Text(
                                                                  c.isEdited
                                                                      ? '@${c.authorUsername} • $timeAgo • ${widget.strings.communityEditedLabel}'
                                                                      : '@${c.authorUsername} • $timeAgo',
                                                                  maxLines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  style: AppTextStyles
                                                                      .bodySm(
                                                                    color: palette
                                                                        .textMuted,
                                                                  ).copyWith(
                                                                    fontSize:
                                                                        10.5,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        if (isCommentOwner)
                                                          SizedBox(
                                                            width: 26,
                                                            height: 24,
                                                            child:
                                                                PopupMenuButton<
                                                                    String>(
                                                              padding:
                                                                  EdgeInsets
                                                                      .zero,
                                                              color: palette
                                                                  .surfaceElevated,
                                                              icon: Icon(
                                                                Icons
                                                                    .more_horiz_rounded,
                                                                size: 16,
                                                                color: palette
                                                                    .textSecondary,
                                                              ),
                                                              onSelected:
                                                                  (val) {
                                                                if (val ==
                                                                    'edit') {
                                                                  _handleEditComment(
                                                                    c,
                                                                  );
                                                                } else if (val ==
                                                                    'delete') {
                                                                  _handleDeleteComment(
                                                                    c,
                                                                  );
                                                                }
                                                              },
                                                              itemBuilder:
                                                                  (_) => [
                                                                PopupMenuItem<
                                                                    String>(
                                                                  value: 'edit',
                                                                  child: Row(
                                                                    children: [
                                                                      Icon(
                                                                        Icons
                                                                            .edit_outlined,
                                                                        size:
                                                                            16,
                                                                        color: palette
                                                                            .textPrimary,
                                                                      ),
                                                                      const SizedBox(
                                                                        width:
                                                                            8,
                                                                      ),
                                                                      Text(
                                                                        widget
                                                                            .strings
                                                                            .communityEditComment,
                                                                        style: AppTextStyles
                                                                            .bodySm(
                                                                          color:
                                                                              palette.textPrimary,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                                PopupMenuItem<
                                                                    String>(
                                                                  value:
                                                                      'delete',
                                                                  child: Row(
                                                                    children: [
                                                                      const Icon(
                                                                        Icons
                                                                            .delete_outline_rounded,
                                                                        size:
                                                                            16,
                                                                        color: AppColors
                                                                            .f1Red,
                                                                      ),
                                                                      const SizedBox(
                                                                        width:
                                                                            8,
                                                                      ),
                                                                      Text(
                                                                        widget
                                                                            .strings
                                                                            .communityDeleteComment,
                                                                        style: AppTextStyles
                                                                            .bodySm(
                                                                          color:
                                                                              AppColors.f1Red,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      c.content,
                                                      style:
                                                          AppTextStyles.bodySm(
                                                        color: palette
                                                            .textPrimary,
                                                      ).copyWith(height: 1.35),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                    ),

                    // Comment Input Bar
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
                      decoration: BoxDecoration(
                        color: palette.surfaceLow,
                        border: Border(
                          top: BorderSide(
                            color: palette.border,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _commentController,
                              style: AppTextStyles.bodySm(
                                color: palette.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: widget.strings.communityCommentHint,
                                hintStyle: AppTextStyles.bodySm(
                                  color: palette.textMuted,
                                ),
                                filled: true,
                                fillColor: palette.surface,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(999),
                                  borderSide: BorderSide(
                                    color: palette.border,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(999),
                                  borderSide: BorderSide(
                                    color: palette.border,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(999),
                                  borderSide: const BorderSide(
                                    color: AppColors.f1Red,
                                  ),
                                ),
                              ),
                              onSubmitted: (_) => _sendComment(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Material(
                            color: AppColors.f1Red,
                            shape: const CircleBorder(),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: _sending ? null : _sendComment,
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: _sending
                                    ? const Padding(
                                        padding: EdgeInsets.all(10),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.send_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
