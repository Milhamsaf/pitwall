import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';

class ArticleDetailScreen extends StatefulWidget {
  final Map<String, dynamic> article;

  const ArticleDetailScreen({super.key, required this.article});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  bool _isBookmarked = false;

  Future<void> _openSourceUrl(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open article link.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open article link.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Widget _buildFallbackHero(Color accent, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.38),
            AppColors.surface,
            AppColors.background,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          icon,
          color: accent.withValues(alpha: 0.85),
          size: 86,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;
    final accent = (article['color'] as Color?) ?? AppColors.f1Red;
    final tag = (article['category'] as String?) ?? 'FORMULA 1';
    final title = (article['title'] as String?) ?? 'Paddock News';
    final timeAgo = (article['timeAgo'] as String?) ?? '2h ago';
    final readTime = (article['readTime'] as String?) ?? '4 min read';
    final author = (article['author'] as String?) ?? 'Paddock Desk';
    final summary = (article['summary'] as String?) ??
        'Latest paddock updates from Formula 1 and MotoGP teams ahead of race weekend.';
    final body = (article['body'] as String?)?.trim() ?? '';
    final imageUrl = ((article['imageUrl'] as String?) ?? '').trim();
    final sourceUrl = ((article['sourceUrl'] as String?) ?? '').trim();
    final heroIcon = (article['icon'] as IconData?) ??
        Icons.directions_car_filled_rounded;

    final upperTag = tag.toUpperCase();
    final isMotoGp = upperTag.contains('MOTOGP');
    final badgeTextColor =
        isMotoGp ? AppColors.onMotoGpOrange : AppColors.onF1Red;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 230,
            pinned: true,
            backgroundColor: AppColors.background,
            leadingWidth: 56,
            leading: Padding(
              padding: const EdgeInsets.only(left: 12, top: 8, bottom: 8),
              child: Material(
                color: AppColors.background.withValues(alpha: 0.85),
                shape: const CircleBorder(
                  side: BorderSide(color: AppColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Material(
                  color: _isBookmarked
                      ? AppColors.f1Red
                      : AppColors.background.withValues(alpha: 0.85),
                  shape: CircleBorder(
                    side: BorderSide(
                      color:
                          _isBookmarked ? AppColors.f1Red : AppColors.border,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      setState(() => _isBookmarked = !_isBookmarked);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            _isBookmarked
                                ? 'Saved to bookmarks.'
                                : 'Removed from bookmarks.',
                          ),
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        _isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: AppColors.textPrimary,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
                child: Material(
                  color: AppColors.background.withValues(alpha: 0.85),
                  shape: const CircleBorder(
                    side: BorderSide(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Link copied to share.'),
                          behavior: SnackBarBehavior.floating,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.share_outlined,
                        color: AppColors.textPrimary,
                        size: 19,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (imageUrl.isNotEmpty)
                    Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          _buildFallbackHero(accent, heroIcon),
                    )
                  else
                    _buildFallbackHero(accent, heroIcon),
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.55, 1.0],
                          colors: [
                            Colors.transparent,
                            AppColors.background,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.maxContentWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tag + Meta Row
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: accent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              upperTag,
                              style: AppTextStyles.labelSm(
                                color: badgeTextColor,
                                fontWeight: FontWeight.w700,
                              ).copyWith(fontSize: 10),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '$timeAgo • $readTime',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.telemetrySm(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Headline
                      Text(
                        title,
                        style: GoogleFonts.rajdhani(
                          color: AppColors.textPrimary,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Author Row
                      Container(
                        padding: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.border.withValues(alpha: 0.65),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.edit_note_rounded,
                              color: AppColors.textSecondary,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'By $author',
                              style: AppTextStyles.bodySm(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Summary Paragraph
                      Text(
                        summary,
                        style: AppTextStyles.bodyMd(
                          color: AppColors.textPrimary,
                        ).copyWith(fontSize: 15, height: 1.65),
                      ),
                      if (body.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          body,
                          style: AppTextStyles.bodyMd(
                            color: AppColors.textPrimary.withValues(alpha: 0.9),
                          ).copyWith(height: 1.65),
                        ),
                      ],
                      const SizedBox(height: 18),

                      // Stitch Blockquote Card with Thin Left Accent Bar
                      Material(
                        color: AppColors.surface,
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: const BorderSide(color: AppColors.border),
                        ),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(width: 4, color: accent),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '"Track conditions and long-run tire degradation will tell us the real story once qualifying wraps up."',
                                        style: AppTextStyles.bodyMd(
                                          color: AppColors.textPrimary,
                                        ).copyWith(
                                          fontStyle: FontStyle.italic,
                                          height: 1.55,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'PADDOCK TRACKSIDE BRIEFING',
                                        style: AppTextStyles.labelSm(
                                          color: AppColors.textSecondary,
                                          fontWeight: FontWeight.w600,
                                        ).copyWith(fontSize: 10),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (sourceUrl.isEmpty) ...[
                        const SizedBox(height: 18),

                        // Closing Paragraph (demo / Firestore articles without external link)
                        Text(
                          'Teams will spend Friday practice balancing low-fuel qualifying pace against heavy-fuel consistency, keeping a close eye on wind direction and track temperature changes heading into the weekend.',
                          style: AppTextStyles.bodyMd(
                            color: AppColors.textPrimary.withValues(alpha: 0.9),
                          ).copyWith(height: 1.65),
                        ),
                      ] else ...[
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: () => _openSourceUrl(sourceUrl),
                            icon: const Icon(
                              Icons.open_in_new_rounded,
                              size: 18,
                            ),
                            label: Text(
                              'Read Full Article',
                              style: AppTextStyles.labelMd(
                                color: badgeTextColor,
                                fontWeight: FontWeight.w700,
                              ).copyWith(fontSize: 14),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accent,
                              foregroundColor: badgeTextColor,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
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
