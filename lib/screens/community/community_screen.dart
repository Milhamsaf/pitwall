import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_strings.dart';
import '../../services/auth_service.dart';
import '../../services/community_service.dart';
import '../../services/user_preferences_service.dart';
import '../../widgets/user_avatar_badge.dart';
import '../auth/login_screen.dart';

/// Halaman feed sosial Paddock Community (gaya Facebook / IG / X dark mode)
/// terhubung ke Firebase Firestore (`community_posts` & `comments`).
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
  String _selectedFilter = 'All'; // 'All' | 'F1' | 'MotoGP'

  String _currentAuthorAvatar(PitWallPreferences prefs) {
    if (prefs.avatarBase64.isNotEmpty) return prefs.avatarBase64;
    if (prefs.avatarPreset.isNotEmpty) return 'preset:${prefs.avatarPreset}';
    return '';
  }

  String _currentAuthorName() {
    final user = AuthService.instance.currentUser;
    final display = (user?.displayName ?? '').trim();
    if (display.isNotEmpty) return display;
    final email = (user?.email ?? '').trim();
    if (email.contains('@')) return email.split('@').first;
    return 'Paddock Member';
  }

  String _currentAuthorUsername(PitWallPreferences prefs) {
    if (prefs.username.trim().isNotEmpty) {
      return prefs.username.trim().toLowerCase();
    }
    final email = (AuthService.instance.currentUser?.email ?? '').trim();
    if (email.contains('@')) {
      return email
          .split('@')
          .first
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9_]'), '');
    }
    return 'paddock_fan';
  }

  bool _requireSignedIn(AppStrings strings) {
    if (AuthService.instance.currentUser != null) return true;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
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
                style: AppTextStyles.titleMd(color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
        content: Text(
          strings.communitySignInPrompt,
          style: AppTextStyles.bodySm(color: AppColors.textSecondary)
              .copyWith(height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              strings.cancel,
              style: AppTextStyles.labelMd(color: AppColors.textSecondary),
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
      ),
    );
    return false;
  }

  void _openCreatePostSheet(AppStrings strings, PitWallPreferences prefs) {
    if (!_requireSignedIn(strings)) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _CreatePostSheet(
        strings: strings,
        authorUid: AuthService.instance.currentUser!.uid,
        authorName: _currentAuthorName(),
        authorUsername: _currentAuthorUsername(prefs),
        authorAvatar: _currentAuthorAvatar(prefs),
        initialSeries: _selectedFilter == 'All' ? 'F1' : _selectedFilter,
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
    final uid = AuthService.instance.currentUser!.uid;
    try {
      await CommunityService.instance.toggleLike(post: post, uid: uid);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui like: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _handleDeletePost(CommunityPost post, AppStrings strings) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text(
          strings.communityDeletePost,
          style: AppTextStyles.titleMd(color: AppColors.textPrimary),
        ),
        content: Text(
          strings.isId
              ? 'Postingan ini akan dihapus secara permanen dari Paddock Community.'
              : 'This post will be permanently removed from Paddock Community.',
          style: AppTextStyles.bodySm(color: AppColors.textSecondary),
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
      ),
    );

    if (confirmed != true) return;
    try {
      await CommunityService.instance.deletePost(post.id);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus postingan: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = AuthService.instance.currentUser;

    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final strings = AppStrings.of(prefs.language);

        return SafeArea(
          child: Column(
            children: [
              // 1. Sticky Header + Horizontal Filter Chips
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
                      padding: const EdgeInsets.fromLTRB(16, 11, 16, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      strings.communityTitle,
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
                                    const SizedBox(height: 3),
                                    Text(
                                      strings.communitySubtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.bodySm(
                                        color: AppColors.textSecondary,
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
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _FilterChipPill(
                                  label: strings.communityFilterAll,
                                  isSelected: _selectedFilter == 'All',
                                  accentColor: AppColors.textPrimary,
                                  onTap: () =>
                                      setState(() => _selectedFilter = 'All'),
                                ),
                                const SizedBox(width: 8),
                                _FilterChipPill(
                                  label: 'Formula 1',
                                  isSelected: _selectedFilter == 'F1',
                                  accentColor: AppColors.f1Red,
                                  onTap: () =>
                                      setState(() => _selectedFilter = 'F1'),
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
                      ),
                    ),
                  ),
                ),
              ),

              // 2. Feed Body
              Expanded(
                child: StreamBuilder<List<CommunityPost>>(
                  stream: CommunityService.instance.streamPosts(
                    seriesFilter: _selectedFilter,
                  ),
                  builder: (context, snapshot) {
                    if (kDebugMode && snapshot.hasError) {
                      debugPrint(
                        '[CommunityScreen] Firestore stream error: ${snapshot.error}',
                      );
                    }
                    final posts = snapshot.data ??
                        CommunityService.instance.starterPosts(
                          seriesFilter: _selectedFilter,
                        );

                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppTheme.maxContentWidth,
                        ),
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                          itemCount: posts.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: _QuickComposerCard(
                                  hintText: strings.communityComposerHint,
                                  onTap: () =>
                                      _openCreatePostSheet(strings, prefs),
                                ),
                              );
                            }

                            final post = posts[index - 1];
                            final isLiked = currentUser != null &&
                                post.likedBy.contains(currentUser.uid);
                            final isOwner = currentUser != null &&
                                !post.isStarter &&
                                post.authorUid == currentUser.uid;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _CommunityPostCard(
                                post: post,
                                isLiked: isLiked,
                                isOwner: isOwner,
                                strings: strings,
                                onLike: () => _handleToggleLike(post, strings),
                                onComment: () =>
                                    _openCommentsSheet(post, strings, prefs),
                                onDelete: isOwner
                                    ? () => _handleDeletePost(post, strings)
                                    : null,
                              ),
                            );
                          },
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
    final isWhiteAccent = accentColor == AppColors.textPrimary;
    return Material(
      color: isSelected
          ? (isWhiteAccent ? AppColors.textPrimary : accentColor)
          : AppColors.surface,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isSelected
                  ? Colors.transparent
                  : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.labelSm(
              color: isSelected
                  ? (isWhiteAccent ? AppColors.background : Colors.white)
                  : AppColors.textSecondary,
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
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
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
                    color: AppColors.surfaceLow,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    hintText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySm(
                      color: AppColors.textMuted,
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
  final VoidCallback? onDelete;

  const _CommunityPostCard({
    required this.post,
    required this.isLiked,
    required this.isOwner,
    required this.strings,
    required this.onLike,
    required this.onComment,
    this.onDelete,
  });

  Color _seriesBadgeColor(String series) {
    switch (series.toLowerCase()) {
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
    final badgeColor = _seriesBadgeColor(post.series);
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

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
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
                              color: AppColors.textPrimary,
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
                            color: badgeColor.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: badgeColor.withValues(alpha: 0.55),
                            ),
                          ),
                          child: Text(
                            post.series.toUpperCase(),
                            style: AppTextStyles.telemetrySm(
                              color: badgeColor == AppColors.textSecondary
                                  ? AppColors.textPrimary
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
                      '@${post.authorUsername} • $timeAgo',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySm(
                        color: AppColors.textSecondary,
                      ).copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              if (isOwner && onDelete != null)
                PopupMenuButton<String>(
                  color: AppColors.surfaceElevated,
                  icon: const Icon(
                    Icons.more_horiz_rounded,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  onSelected: (value) {
                    if (value == 'delete') onDelete!();
                  },
                  itemBuilder: (_) => [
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
              color: AppColors.textPrimary,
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
            color: AppColors.border.withValues(alpha: 0.7),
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
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${post.likedBy.length}',
                        style: AppTextStyles.telemetrySm(
                          color: isLiked
                              ? AppColors.f1Red
                              : AppColors.textSecondary,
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
                      const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${post.commentCount}',
                        style: AppTextStyles.telemetrySm(
                          color: AppColors.textSecondary,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Modal Bottom Sheet untuk membuat postingan baru (teks + tag seri + foto terkompresi).
class _CreatePostSheet extends StatefulWidget {
  final AppStrings strings;
  final String authorUid;
  final String authorName;
  final String authorUsername;
  final String authorAvatar;
  final String initialSeries;

  const _CreatePostSheet({
    required this.strings,
    required this.authorUid,
    required this.authorName,
    required this.authorUsername,
    required this.authorAvatar,
    required this.initialSeries,
  });

  @override
  State<_CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends State<_CreatePostSheet> {
  final TextEditingController _contentController = TextEditingController();
  late String _selectedSeries;
  String? _imageBase64;
  Uint8List? _imagePreviewBytes;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedSeries = widget.initialSeries;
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.strings.communityPhotoTooLarge),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      setState(() {
        _imagePreviewBytes = bytes;
        _imageBase64 = base64Encode(bytes);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih foto: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _submit() async {
    final text = _contentController.text.trim();
    if (text.isEmpty || _isSubmitting) return;

    setState(() => _isSubmitting = true);
    try {
      await CommunityService.instance.createPost(
        authorUid: widget.authorUid,
        authorName: widget.authorName,
        authorUsername: widget.authorUsername,
        authorAvatar: widget.authorAvatar,
        series: _selectedSeries,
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
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memposting: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(
                top: BorderSide(color: AppColors.border),
                left: BorderSide(color: AppColors.border),
                right: BorderSide(color: AppColors.border),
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
                        color: AppColors.border,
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
                          color: AppColors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Series Tag Selector
                  Wrap(
                    spacing: 8,
                    children: [
                      _FilterChipPill(
                        label: 'F1',
                        isSelected: _selectedSeries == 'F1',
                        accentColor: AppColors.f1Red,
                        onTap: () => setState(() => _selectedSeries = 'F1'),
                      ),
                      _FilterChipPill(
                        label: 'MotoGP',
                        isSelected: _selectedSeries == 'MotoGP',
                        accentColor: AppColors.motoGpOrange,
                        onTap: () => setState(() => _selectedSeries = 'MotoGP'),
                      ),
                      _FilterChipPill(
                        label: widget.strings.communityFilterGeneral,
                        isSelected: _selectedSeries == 'General',
                        accentColor: AppColors.textPrimary,
                        onTap: () =>
                            setState(() => _selectedSeries = 'General'),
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
                    style: AppTextStyles.bodyMd(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: widget.strings.communityComposerHint,
                      hintStyle: AppTextStyles.bodySm(
                        color: AppColors.textMuted,
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.border),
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
                        icon: const Icon(
                          Icons.photo_library_rounded,
                          size: 16,
                        ),
                        label: Text(
                          _imagePreviewBytes == null
                              ? widget.strings.communityAddPhoto
                              : widget.strings.communityChangePhoto,
                          style: AppTextStyles.labelSm(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.border),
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

/// Comments Bottom Sheet real-time.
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
  bool _sending = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final user = AuthService.instance.currentUser;
    if (user == null) {
      widget.onRequireSignIn();
      return;
    }
    final text = _commentController.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() => _sending = true);
    try {
      final avatar = widget.prefs.avatarBase64.isNotEmpty
          ? widget.prefs.avatarBase64
          : (widget.prefs.avatarPreset.isNotEmpty
              ? 'preset:${widget.prefs.avatarPreset}'
              : '');
      final name = (user.displayName ?? '').trim().isNotEmpty
          ? user.displayName!.trim()
          : (user.email?.split('@').first ?? 'Paddock Member');
      final username = widget.prefs.username.trim().isNotEmpty
          ? widget.prefs.username.trim().toLowerCase()
          : (user.email?.split('@').first.toLowerCase() ?? 'paddock_fan');

      await CommunityService.instance.addComment(
        post: widget.post,
        authorUid: user.uid,
        authorName: name,
        authorUsername: username,
        authorAvatar: avatar,
        text: text,
      );
      _commentController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengirim komentar: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: AppTheme.maxContentWidth,
            maxHeight: MediaQuery.of(context).size.height * 0.72,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(
                top: BorderSide(color: AppColors.border),
                left: BorderSide(color: AppColors.border),
                right: BorderSide(color: AppColors.border),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 8, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.strings.communityCommentsTitle,
                        style: GoogleFonts.rajdhani(
                          color: AppColors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(
                  color: AppColors.border.withValues(alpha: 0.7),
                  height: 1,
                ),
                Expanded(
                  child: StreamBuilder<List<CommunityComment>>(
                    stream: CommunityService.instance.streamComments(
                      widget.post,
                    ),
                    builder: (context, snapshot) {
                      final comments = snapshot.data ?? const [];
                      if (comments.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              widget.strings.communityNoComments,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodySm(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: comments.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final c = comments[i];
                          final timeAgo = CommunityService.formatTimeAgo(
                            c.createdAt,
                            isId: widget.strings.isId,
                          );
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              UserAvatarBadge(
                                overrideAvatar: c.authorAvatar,
                                overrideName: c.authorName,
                                authorUid: c.authorUid,
                                borderColor: AppColors.border,
                                borderWidth: 1.2,
                                size: 32,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLow,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.border,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              c.authorName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTextStyles.labelMd(
                                                color: AppColors.textPrimary,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            '@${c.authorUsername} • $timeAgo',
                                            style: AppTextStyles.bodySm(
                                              color: AppColors.textMuted,
                                            ).copyWith(fontSize: 10.5),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        c.text,
                                        style: AppTextStyles.bodySm(
                                          color: AppColors.textPrimary,
                                        ).copyWith(height: 1.35),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),

                // Comment Input Bar
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLow,
                    border: Border(
                      top: BorderSide(
                        color: AppColors.border.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          style: AppTextStyles.bodySm(
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: widget.strings.communityCommentHint,
                            hintStyle: AppTextStyles.bodySm(
                              color: AppColors.textMuted,
                            ),
                            filled: true,
                            fillColor: AppColors.surface,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(999),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(999),
                              borderSide: const BorderSide(
                                color: AppColors.border,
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
            ),
          ),
        ),
      ),
    );
  }
}
