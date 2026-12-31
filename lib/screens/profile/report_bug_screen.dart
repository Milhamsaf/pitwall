import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_strings.dart';
import '../../services/auth_service.dart';
import '../../services/bug_report_service.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/user_preferences_service.dart';
import '../auth/login_screen.dart';

/// Halaman Report Bug & Feedback dengan CRUD penuh ke Firestore (`bug_reports`)
/// dan pengiriman salinan otomatis ke email developer via Web3Forms API.
class ReportBugScreen extends StatefulWidget {
  const ReportBugScreen({super.key});

  @override
  State<ReportBugScreen> createState() => _ReportBugScreenState();
}

class _ReportBugScreenState extends State<ReportBugScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  String _selectedCategory = BugReportService.categories.first;
  bool _isSubmitting = false;
  String? _titleError;
  String? _descError;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  String _categoryLabel(String key, bool isId) {
    switch (key) {
      case 'Wrong Data':
        return isId ? 'Data Salah' : 'Wrong Data';
      case 'UI/UX':
        return 'UI / UX';
      case 'Feature Idea':
        return isId ? 'Saran Fitur' : 'Feature Idea';
      default:
        return 'Bug';
    }
  }

  Color _categoryColor(String key) {
    switch (key) {
      case 'Wrong Data':
        return AppColors.motoGpOrange;
      case 'UI/UX':
        return const Color(0xFF38BDF8);
      case 'Feature Idea':
        return AppColors.success;
      default:
        return AppColors.f1Red;
    }
  }

  String _statusLabel(String status, bool isId) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return isId ? 'SELESAI' : 'RESOLVED';
      case 'in_review':
        return isId ? 'DITINJAU' : 'IN REVIEW';
      default:
        return isId ? 'TERKIRIM' : 'OPEN';
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return AppColors.success;
      case 'in_review':
        return AppColors.metallicGold;
      default:
        return const Color(0xFF60A5FA);
    }
  }

  String _formatRelativeTime(DateTime dt, bool isId) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return isId ? 'Baru saja' : 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return isId ? '${diff.inHours}j' : '${diff.inHours}h';
    if (diff.inDays < 7) return isId ? '${diff.inDays}h' : '${diff.inDays}d';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  String _resolveReporterName(User user, PitWallPreferences prefs) {
    if (prefs.displayName.trim().isNotEmpty) return prefs.displayName.trim();
    final authName = (user.displayName ?? '').trim();
    if (authName.isNotEmpty) return authName;
    if (prefs.username.trim().isNotEmpty) return prefs.username.trim();
    final email = (user.email ?? '').trim();
    if (email.contains('@')) return email.split('@').first;
    return 'Paddock Member';
  }

  Future<void> _handleSubmit(
    User user,
    PitWallPreferences prefs,
    AppStrings strings,
  ) async {
    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    final isId = strings.isId;

    String? titleErr;
    String? descErr;
    if (title.isEmpty) {
      titleErr = isId ? 'Judul laporan wajib diisi.' : 'Report title is required.';
    } else if (title.length < 4) {
      titleErr = isId
          ? 'Judul minimal 4 karakter.'
          : 'Title must be at least 4 characters.';
    }
    if (desc.isEmpty) {
      descErr = isId
          ? 'Deskripsi laporan wajib diisi.'
          : 'Report description is required.';
    } else if (desc.length < 10) {
      descErr = isId
          ? 'Deskripsi minimal 10 karakter agar mudah ditindaklanjuti.'
          : 'Description must be at least 10 characters.';
    }

    if (titleErr != null || descErr != null) {
      setState(() {
        _titleError = titleErr;
        _descError = descErr;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(titleErr ?? descErr ?? strings.bugReportValidationEmpty),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_isSubmitting) return;
    setState(() {
      _titleError = null;
      _descError = null;
      _isSubmitting = true;
    });

    try {
      final result = await BugReportService.instance.submitReport(
        authorName: _resolveReporterName(user, prefs),
        authorEmail: user.email ?? '',
        category: _selectedCategory,
        title: title,
        description: desc,
      );
      if (!mounted) return;
      _titleController.clear();
      _descController.clear();
      FocusScope.of(context).unfocus();

      final msg = result.emailDelivered
          ? strings.bugReportSubmittedWithEmail
          : strings.bugReportSubmittedFirestoreOnly;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(BugReportService.formatError(e)),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _openEditSheet(
    BugReportItem item,
    AppStrings strings,
  ) async {
    final isId = strings.isId;
    final titleCtrl = TextEditingController(text: item.title);
    final descCtrl = TextEditingController(text: item.description);
    String editCategory = BugReportService.categories.contains(item.category)
        ? item.category
        : BugReportService.categories.first;
    bool isSaving = false;
    String? editTitleError;
    String? editDescError;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final p = PitWallPalette.of(ctx);
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppTheme.maxContentWidth,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      border: Border(
                        top: BorderSide(color: p.border),
                        left: BorderSide(color: p.border),
                        right: BorderSide(color: p.border),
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
                                color: p.border,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                strings.bugReportEditTitle,
                                style: GoogleFonts.rajdhani(
                                  color: p.textPrimary,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              IconButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                icon: Icon(
                                  Icons.close_rounded,
                                  color: p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: BugReportService.categories.map((cat) {
                              final active = cat == editCategory;
                              final cColor = _categoryColor(cat);
                              return ChoiceChip(
                                label: Text(_categoryLabel(cat, isId)),
                                selected: active,
                                selectedColor: cColor.withValues(alpha: 0.18),
                                backgroundColor: p.surfaceLow,
                                side: BorderSide(
                                  color: active ? cColor : p.border,
                                ),
                                labelStyle: AppTextStyles.labelSm(
                                  color: active ? cColor : p.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                                onSelected: (_) =>
                                    setModalState(() => editCategory = cat),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: titleCtrl,
                            maxLength: 100,
                            onChanged: (_) {
                              if (editTitleError != null) {
                                setModalState(() => editTitleError = null);
                              }
                            },
                            style: AppTextStyles.bodyMd(color: p.textPrimary),
                            decoration: InputDecoration(
                              labelText: strings.bugReportFieldTitle,
                              errorText: editTitleError,
                              labelStyle:
                                  AppTextStyles.bodySm(color: p.textSecondary),
                              filled: true,
                              fillColor: p.surfaceLow,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: p.border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: p.border),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: descCtrl,
                            maxLines: 4,
                            maxLength: 1000,
                            onChanged: (_) {
                              if (editDescError != null) {
                                setModalState(() => editDescError = null);
                              }
                            },
                            style: AppTextStyles.bodyMd(color: p.textPrimary),
                            decoration: InputDecoration(
                              labelText: strings.bugReportFieldDesc,
                              errorText: editDescError,
                              labelStyle:
                                  AppTextStyles.bodySm(color: p.textSecondary),
                              filled: true,
                              fillColor: p.surfaceLow,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: p.border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: p.border),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton(
                              onPressed: isSaving
                                  ? null
                                  : () async {
                                      final t = titleCtrl.text.trim();
                                      final d = descCtrl.text.trim();
                                      String? tErr;
                                      String? dErr;
                                      if (t.isEmpty) {
                                        tErr = isId
                                            ? 'Judul laporan wajib diisi.'
                                            : 'Report title is required.';
                                      } else if (t.length < 4) {
                                        tErr = isId
                                            ? 'Judul minimal 4 karakter.'
                                            : 'Title must be at least 4 characters.';
                                      }
                                      if (d.isEmpty) {
                                        dErr = isId
                                            ? 'Deskripsi laporan wajib diisi.'
                                            : 'Report description is required.';
                                      } else if (d.length < 10) {
                                        dErr = isId
                                            ? 'Deskripsi minimal 10 karakter.'
                                            : 'Description must be at least 10 characters.';
                                      }
                                      if (tErr != null || dErr != null) {
                                        setModalState(() {
                                          editTitleError = tErr;
                                          editDescError = dErr;
                                        });
                                        return;
                                      }
                                      setModalState(() {
                                        editTitleError = null;
                                        editDescError = null;
                                        isSaving = true;
                                      });
                                      try {
                                        await BugReportService.instance
                                            .updateReport(
                                          reportId: item.id,
                                          category: editCategory,
                                          title: t,
                                          description: d,
                                        );
                                        if (!ctx.mounted) return;
                                        Navigator.of(ctx).pop();
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content:
                                                Text(strings.bugReportUpdated),
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      } catch (e) {
                                        setModalState(() => isSaving = false);
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              BugReportService.formatError(e),
                                            ),
                                            backgroundColor: AppColors.error,
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.f1Red,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              child: isSaving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      strings.saveChanges,
                                      style: AppTextStyles.labelMd(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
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
            );
          },
        );
      },
    );

    titleCtrl.dispose();
    descCtrl.dispose();
  }

  Future<void> _confirmDelete(
    BugReportItem item,
    AppStrings strings,
  ) async {
    final palette = PitWallPalette.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.border),
        ),
        title: Text(
          strings.bugReportDeleteTitle,
          style: AppTextStyles.titleMd(color: palette.textPrimary),
        ),
        content: Text(
          strings.bugReportDeleteConfirm,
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
      ),
    );

    if (confirmed != true) return;
    try {
      await BugReportService.instance.deleteReport(item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.bugReportDeleted),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(BugReportService.formatError(e)),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final platform = BugReportService.detectPlatformLabel();

    return StreamBuilder<User?>(
      stream: FirebaseBootstrap.isInitialized
          ? AuthService.instance.authStateChanges
          : const Stream<User?>.empty(),
      initialData: FirebaseBootstrap.isInitialized
          ? AuthService.instance.currentUser
          : null,
      builder: (context, authSnap) {
        final user = authSnap.data ??
            (FirebaseBootstrap.isInitialized
                ? AuthService.instance.currentUser
                : null);

        return ValueListenableBuilder<PitWallPreferences>(
          valueListenable: UserPreferencesService.instance.notifier,
          builder: (context, prefs, _) {
            final strings = AppStrings.of(prefs.language);
            final isId = strings.isId;

            return Scaffold(
              backgroundColor: palette.background,
              body: SafeArea(
                child: Column(
                  children: [
                    // 1. Sticky Header
                    Container(
                      decoration: BoxDecoration(
                        color: palette.background.withValues(alpha: 0.96),
                        border: Border(
                          bottom: BorderSide(
                            color: palette.border.withValues(alpha: 0.6),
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
                                  color: palette.surface,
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
                                    strings.bugReportHeader,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.rajdhani(
                                      color: palette.textPrimary,
                                      fontSize: 21,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                      height: 1.0,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.surfaceElevated,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: palette.border),
                                  ),
                                  child: Text(
                                    '$platform • v${BugReportService.appVersion}',
                                    style: AppTextStyles.telemetrySm(
                                      color: palette.textSecondary,
                                    ).copyWith(fontSize: 10),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // 2. Scrollable Body
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppTheme.maxContentWidth,
                            ),
                            child: user == null
                                ? _buildGuestCard(palette, strings)
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildCreateFormCard(
                                        palette: palette,
                                        user: user,
                                        prefs: prefs,
                                        strings: strings,
                                        isId: isId,
                                        platform: platform,
                                      ),
                                      const SizedBox(height: 22),
                                      _buildMyReportsSection(
                                        palette: palette,
                                        uid: user.uid,
                                        strings: strings,
                                        isId: isId,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildGuestCard(PitWallPalette palette, AppStrings strings) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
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
              shape: BoxShape.circle,
              color: AppColors.f1Red.withValues(alpha: 0.14),
            ),
            child: const Icon(
              Icons.bug_report_outlined,
              color: AppColors.f1Red,
              size: 26,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            strings.bugReportLoginTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.titleMd(color: palette.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            strings.bugReportLoginSubtitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySm(color: palette.textSecondary)
                .copyWith(height: 1.5),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const LoginScreen()))
                    .then((_) {
                  if (mounted) setState(() {});
                });
              },
              icon: const Icon(Icons.login_rounded, size: 18),
              label: Text(strings.signIn),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.f1Red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateFormCard({
    required PitWallPalette palette,
    required User user,
    required PitWallPreferences prefs,
    required AppStrings strings,
    required bool isId,
    required String platform,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.f1Red,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                strings.bugReportNewSection,
                style: AppTextStyles.labelSm(
                  color: palette.textSecondary,
                  fontWeight: FontWeight.w700,
                ).copyWith(letterSpacing: 0.7),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            strings.bugReportSubtitle,
            style: AppTextStyles.bodySm(color: palette.textSecondary)
                .copyWith(height: 1.45),
          ),
          const SizedBox(height: 14),

          // Category Chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: BugReportService.categories.map((cat) {
              final active = cat == _selectedCategory;
              final cColor = _categoryColor(cat);
              return ChoiceChip(
                label: Text(_categoryLabel(cat, isId)),
                selected: active,
                selectedColor: cColor.withValues(alpha: 0.18),
                backgroundColor: palette.surfaceLow,
                side: BorderSide(color: active ? cColor : palette.border),
                labelStyle: AppTextStyles.labelSm(
                  color: active ? cColor : palette.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() => _selectedCategory = cat),
              );
            }).toList(),
          ),

          const SizedBox(height: 14),

          // Title Field
          TextField(
            controller: _titleController,
            maxLength: 100,
            onChanged: (_) {
              if (_titleError != null) setState(() => _titleError = null);
            },
            style: AppTextStyles.bodyMd(color: palette.textPrimary),
            decoration: InputDecoration(
              labelText: strings.bugReportFieldTitle,
              hintText: strings.bugReportTitleHint,
              errorText: _titleError,
              labelStyle: AppTextStyles.bodySm(color: palette.textSecondary),
              hintStyle: AppTextStyles.bodySm(color: palette.textMuted),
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
                borderSide: const BorderSide(
                  color: AppColors.f1Red,
                  width: 1.3,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Description Field
          TextField(
            controller: _descController,
            maxLines: 4,
            maxLength: 1000,
            onChanged: (_) {
              if (_descError != null) setState(() => _descError = null);
            },
            style: AppTextStyles.bodyMd(color: palette.textPrimary),
            decoration: InputDecoration(
              labelText: strings.bugReportFieldDesc,
              hintText: strings.bugReportDescHint,
              errorText: _descError,
              alignLabelWithHint: true,
              labelStyle: AppTextStyles.bodySm(color: palette.textSecondary),
              hintStyle: AppTextStyles.bodySm(color: palette.textMuted),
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
                borderSide: const BorderSide(
                  color: AppColors.f1Red,
                  width: 1.3,
                ),
              ),
            ),
          ),

          const SizedBox(height: 6),

          // Auto-attached Diagnostics Info
          Row(
            children: [
              Icon(
                Icons.mail_outline_rounded,
                size: 14,
                color: palette.textMuted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isId
                      ? 'Info perangkat ($platform • v${BugReportService.appVersion}) & salinan email otomatis disertakan.'
                      : 'Device info ($platform • v${BugReportService.appVersion}) & developer email copy attached.',
                  style: AppTextStyles.bodySm(color: palette.textMuted)
                      .copyWith(fontSize: 11),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _isSubmitting
                  ? null
                  : () => _handleSubmit(user, prefs, strings),
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded, size: 17),
              label: Text(
                strings.bugReportSubmitBtn,
                style: AppTextStyles.labelMd(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ).copyWith(fontSize: 14),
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
        ],
      ),
    );
  }

  Widget _buildMyReportsSection({
    required PitWallPalette palette,
    required String uid,
    required AppStrings strings,
    required bool isId,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.motoGpOrange,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              strings.bugReportHistorySection,
              style: AppTextStyles.labelSm(
                color: palette.textSecondary,
                fontWeight: FontWeight.w700,
              ).copyWith(letterSpacing: 0.7),
            ),
          ],
        ),
        const SizedBox(height: 10),
        StreamBuilder<List<BugReportItem>>(
          stream: BugReportService.instance.streamUserReports(uid),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.f1Red,
                    ),
                  ),
                ),
              );
            }

            if (snapshot.hasError) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  BugReportService.formatError(snapshot.error!),
                  style: AppTextStyles.bodySm(color: AppColors.error),
                ),
              );
            }

            final reports = snapshot.data ?? const <BugReportItem>[];
            if (reports.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 24,
                ),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 28,
                      color: palette.textMuted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      strings.bugReportEmptyHistory,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySm(color: palette.textSecondary),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: reports.map((item) {
                final catColor = _categoryColor(item.category);
                final stColor = _statusColor(item.status);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 12, 8, 13),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: palette.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: catColor.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                _categoryLabel(item.category, isId),
                                style: AppTextStyles.telemetrySm(
                                  color: catColor,
                                ).copyWith(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: stColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: stColor.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Text(
                                _statusLabel(item.status, isId),
                                style: AppTextStyles.telemetrySm(
                                  color: stColor,
                                ).copyWith(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Spacer(),
                            if (item.emailSent)
                              Tooltip(
                                message: isId
                                    ? 'Salinan email terkirim'
                                    : 'Email copy sent',
                                child: const Padding(
                                  padding: EdgeInsets.only(right: 4),
                                  child: Icon(
                                    Icons.mark_email_read_outlined,
                                    size: 15,
                                    color: AppColors.success,
                                  ),
                                ),
                              ),
                            PopupMenuButton<String>(
                              padding: EdgeInsets.zero,
                              icon: Icon(
                                Icons.more_vert_rounded,
                                size: 18,
                                color: palette.textSecondary,
                              ),
                              color: palette.surfaceElevated,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(color: palette.border),
                              ),
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _openEditSheet(item, strings);
                                } else if (value == 'delete') {
                                  _confirmDelete(item, strings);
                                }
                              },
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.edit_outlined,
                                        size: 16,
                                        color: palette.textPrimary,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        isId ? 'Edit' : 'Edit',
                                        style: AppTextStyles.bodySm(
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 16,
                                        color: AppColors.error,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        isId ? 'Hapus' : 'Delete',
                                        style: AppTextStyles.bodySm(
                                          color: AppColors.error,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: AppTextStyles.titleSm(
                                  color: palette.textPrimary,
                                ).copyWith(fontSize: 14.5),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.description,
                                style: AppTextStyles.bodySm(
                                  color: palette.textSecondary,
                                ).copyWith(height: 1.48),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Text(
                                    '${item.platform} • v${item.appVersion}',
                                    style: AppTextStyles.telemetrySm(
                                      color: palette.textMuted,
                                    ).copyWith(fontSize: 10),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '• ${_formatRelativeTime(item.createdAt, isId)}',
                                    style: AppTextStyles.telemetrySm(
                                      color: palette.textMuted,
                                    ).copyWith(fontSize: 10),
                                  ),
                                  if (item.isEdited) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      strings.communityEditedLabel,
                                      style: AppTextStyles.telemetrySm(
                                        color: palette.textMuted,
                                      ).copyWith(
                                        fontSize: 10,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
