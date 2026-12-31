import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/motorsport_profiles.dart';
import '../../data/team_catalog.dart';
import '../../l10n/app_strings.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/firestore_service.dart';
import '../../services/user_preferences_service.dart';
import '../../widgets/driver_portrait.dart';
import '../../widgets/profile_cover_banner.dart';
import '../../widgets/team_logo_badge.dart';
import '../auth/login_screen.dart';
import '../splash/animated_splash_screen.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';
import 'help_faq_screen.dart';
import 'privacy_terms_screen.dart';
import 'report_bug_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    UserPreferencesService.instance.loadLocal();
    final user = AuthService.instance.currentUser;
    if (user != null) {
      UserPreferencesService.instance.loadProfileFromFirestore(user.uid);
    }
  }

  void _showSyncErrorSnackBar(Object error) {
    if (!mounted) return;
    final msg = error is ProfileSyncException
        ? error.message
        : 'Gagal menyinkronkan ke Firestore: $error';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _updatePrefAndSync({
    required String? uid,
    String? favoriteF1Driver,
    String? favoriteF1Team,
    String? favoriteMotoRider,
    String? favoriteMotoTeam,
    String? defaultSeries,
    String? timezone,
    String? speedUnit,
    String? language,
    String? appearance,
    bool? raceRemindersEnabled,
  }) async {
    try {
      await UserPreferencesService.instance.update(
        uid: uid,
        favoriteF1Driver: favoriteF1Driver,
        favoriteF1Team: favoriteF1Team,
        favoriteMotoRider: favoriteMotoRider,
        favoriteMotoTeam: favoriteMotoTeam,
        defaultSeries: defaultSeries,
        timezone: timezone,
        speedUnit: speedUnit,
        language: language,
        appearance: appearance,
        raceRemindersEnabled: raceRemindersEnabled,
      );
    } catch (e) {
      _showSyncErrorSnackBar(e);
    }
  }

  Future<void> _showDriverPicker({
    required String series, // 'f1' or 'motogp'
    required String currentName,
    required String? uid,
    required AppStrings strings,
  }) async {
    final isF1 = series == 'f1';
    final drivers = MotorsportProfiles.activeDrivers
        .where((d) => d.series == series)
        .toList();
    final accentColor = isF1 ? AppColors.f1Red : AppColors.motoGpOrange;
    final palette = PitWallPalette.of(context);

    final selected = await showModalBottomSheet<DriverCharacterProfile>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _DriverPickerSheet(
        title: isF1 ? strings.chooseF1Driver : strings.chooseMotoRider,
        searchHint: strings.searchDriverHint,
        drivers: drivers,
        currentName: currentName,
        accentColor: accentColor,
      ),
    );

    if (selected != null) {
      await _updatePrefAndSync(
        uid: uid,
        favoriteF1Driver: isF1 ? selected.name : null,
        favoriteMotoRider: !isF1 ? selected.name : null,
      );
    }
  }

  Future<void> _showTeamPicker({
    required String series, // 'f1' or 'motogp'
    required String currentTeam,
    required String? uid,
    required AppStrings strings,
  }) async {
    final isF1 = series == 'f1';
    final teams =
        TeamCatalog.allTeams.where((t) => t.series == series).toList();
    final accentColor = isF1 ? AppColors.f1Red : AppColors.motoGpOrange;
    final palette = PitWallPalette.of(context);

    final selected = await showModalBottomSheet<TeamInfo>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _TeamPickerSheet(
        title: isF1 ? strings.chooseF1Team : strings.chooseMotoTeam,
        searchHint: strings.searchTeamHint,
        teams: teams,
        currentTeam: currentTeam,
        accentColor: accentColor,
      ),
    );

    if (selected != null) {
      await _updatePrefAndSync(
        uid: uid,
        favoriteF1Team: isF1 ? selected.name : null,
        favoriteMotoTeam: !isF1 ? selected.name : null,
      );
    }
  }

  Future<void> _showOptionPicker({
    required String title,
    required List<({String value, String label, String? subtitle})> options,
    required String currentValue,
    required ValueChanged<String> onSelected,
  }) async {
    final palette = PitWallPalette.of(context);
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final p = PitWallPalette.of(ctx);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: p.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: AppTextStyles.headlineSm(color: p.textPrimary),
                ),
                const SizedBox(height: 12),
                ...options.map((opt) {
                  final isSelected = opt.value == currentValue;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.16)
                          : p.surfaceLow,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isSelected ? AppColors.primary : p.border,
                        ),
                      ),
                      child: ListTile(
                        dense: opt.subtitle == null,
                        onTap: () => Navigator.of(ctx).pop(opt.value),
                        title: Text(
                          opt.label,
                          style: AppTextStyles.bodyMd(color: p.textPrimary)
                              .copyWith(
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        subtitle: opt.subtitle != null
                            ? Text(
                                opt.subtitle!,
                                style: AppTextStyles.bodySm(
                                  color: p.textSecondary,
                                ),
                              )
                            : null,
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primary,
                                size: 20,
                              )
                            : null,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (picked != null) {
      onSelected(picked);
    }
  }

  Future<void> _showFontPicker({
    required String currentFont,
    required AppStrings strings,
  }) async {
    final palette = PitWallPalette.of(context);
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final p = PitWallPalette.of(ctx);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: p.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  strings.fontPickerTitle,
                  style: AppTextStyles.headlineSm(color: p.textPrimary),
                ),
                const SizedBox(height: 12),
                ...kPitWallFontOptions.map((opt) {
                  final isSelected = opt.key == currentFont;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: Material(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.14)
                          : p.surfaceLow,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isSelected ? AppColors.primary : p.border,
                          width: isSelected ? 1.3 : 1,
                        ),
                      ),
                      child: ListTile(
                        onTap: () => Navigator.of(ctx).pop(opt.key),
                        title: Text(
                          opt.label,
                          style: UserPreferencesService.textStyleFor(
                            opt.key,
                            color: p.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          opt.sample,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: UserPreferencesService.textStyleFor(
                            opt.key,
                            color: p.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primary,
                                size: 20,
                              )
                            : null,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (picked == null || !mounted) return;

    // WAJIB LOGIN SAAT MEMILIH FONT (Guest tetap boleh lihat daftar, tidak bisa ganti)
    final currentUser = FirebaseBootstrap.isInitialized
        ? FirebaseAuth.instance.currentUser
        : null;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.fontLoginRequired),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Login',
            textColor: AppColors.f1Red,
            onPressed: () {
              if (!mounted) return;
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ),
      );
      return;
    }

    if (picked == currentFont) return;

    try {
      await UserPreferencesService.instance.update(
        uid: currentUser.uid,
        fontFamily: picked,
      );
    } on ProfileSyncException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyinkronkan font: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _confirmAndDeleteAccount(AppStrings strings) async {
    final user = AuthService.instance.currentUser;
    if (user == null) return;
    final isId = strings.isId;
    final palette = PitWallPalette.of(context);

    // Langkah 1: Konfirmasi awal
    final firstConfirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.border),
        ),
        title: Text(
          isId ? 'Hapus Akun?' : 'Delete Account?',
          style: AppTextStyles.headlineSm(color: palette.textPrimary),
        ),
        content: Text(
          isId
              ? 'Semua data profil, pilihan My Garage, dan pengaturan tersimpan Anda akan dihapus secara permanen.'
              : 'All your profile data, My Garage favorites, and saved preferences will be permanently removed.',
          style: AppTextStyles.bodySm(color: palette.textSecondary)
              .copyWith(height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              isId ? 'Lanjutkan' : 'Continue',
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (firstConfirm != true || !mounted) return;

    // Langkah 2: Konfirmasi ganda permanen
    final finalConfirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.f1Red.withValues(alpha: 0.6)),
        ),
        title: Text(
          isId ? 'Konfirmasi Akhir' : 'Final Confirmation',
          style: AppTextStyles.headlineSm(color: AppColors.error),
        ),
        content: Text(
          isId
              ? 'Tindakan ini tidak dapat dibatalkan. Yakin ingin menghapus akun ${user.email ?? ''}?'
              : 'This action cannot be undone. Are you sure you want to permanently delete ${user.email ?? 'your account'}?',
          style: AppTextStyles.bodySm(color: palette.textSecondary)
              .copyWith(height: 1.45),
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
            child: Text(strings.deleteAccount),
          ),
        ],
      ),
    );

    if (finalConfirm != true || !mounted) return;

    try {
      if (FirebaseBootstrap.isInitialized) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .delete();
      }
      await user.delete();
      UserPreferencesService.instance.resetLoadedUser();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final msg = e.code == 'requires-recent-login'
          ? (isId
              ? 'Demi keamanan, silakan keluar dan masuk ulang terlebih dahulu sebelum menghapus akun.'
              : 'For security, please sign out and sign in again before deleting your account.')
          : (e.message ?? e.code);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isId
                ? 'Gagal menghapus akun. Silakan coba lagi.'
                : 'Failed to delete account. Please try again.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final isMember = FirebaseBootstrap.isInitialized && user != null;

    if (isMember) {
      return StreamBuilder<UserProfile?>(
        stream: FirestoreService.instance.watchUserProfile(user.uid),
        builder: (context, snapshot) {
          final profile = snapshot.data;
          final name = (profile?.name.isNotEmpty ?? false)
              ? profile!.name
              : (user.displayName ?? 'PitWall Fan');
          final email = (profile?.email.isNotEmpty ?? false)
              ? profile!.email
              : (user.email ?? '');

          return ValueListenableBuilder<PitWallPreferences>(
            valueListenable: UserPreferencesService.instance.notifier,
            builder: (context, prefs, _) {
              final resolvedName = (profile?.name.isNotEmpty ?? false)
                  ? profile!.name
                  : (prefs.displayName.isNotEmpty
                      ? prefs.displayName
                      : name);
              return _buildScaffold(
                context,
                uid: user.uid,
                isMember: true,
                name: resolvedName,
                email: email,
                prefs: prefs,
              );
            },
          );
        },
      );
    }

    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final strings = AppStrings.of(prefs.language);
        return _buildScaffold(
          context,
          uid: null,
          isMember: false,
          name: strings.guestName,
          email: strings.guestSubtitle,
          prefs: prefs,
        );
      },
    );
  }

  String _timezoneLabel(String tz) {
    switch (tz) {
      case 'WITA':
        return 'WITA (UTC+8)';
      case 'WIT':
        return 'WIT (UTC+9)';
      default:
        return 'WIB (UTC+7)';
    }
  }

  void _promptGuestMyGarage(AppStrings strings) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            strings.isId
                ? 'Login dulu untuk mengatur My Garage'
                : 'Sign in first to customize My Garage',
          ),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: strings.signIn,
            textColor: AppColors.f1Red,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ),
      );
  }

  Widget _buildScaffold(
    BuildContext context, {
    required String? uid,
    required bool isMember,
    required String name,
    required String email,
    required PitWallPreferences prefs,
  }) {
    final palette = PitWallPalette.of(context);
    final strings = AppStrings.of(prefs.language);
    final favF1DriverProfile =
        MotorsportProfiles.findDriver(prefs.favoriteF1Driver);
    final favMotoDriverProfile =
        MotorsportProfiles.findDriver(prefs.favoriteMotoRider);
    final favF1TeamInfo =
        TeamCatalog.findTeam(prefs.favoriteF1Team, isMotoGP: false);
    final favMotoTeamInfo =
        TeamCatalog.findTeam(prefs.favoriteMotoTeam, isMotoGP: true);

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
                        Expanded(
                          child: Text(
                            strings.profileTitle,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.rajdhani(
                              color: palette.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              height: 1.0,
                            ),
                          ),
                        ),
                        Material(
                          color: palette.surface,
                          shape: CircleBorder(
                            side: BorderSide(color: palette.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () {
                              if (isMember) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const EditProfileScreen(),
                                  ),
                                );
                              } else {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const LoginScreen(),
                                  ),
                                );
                              }
                            },
                            child: SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(
                                isMember
                                    ? Icons.edit_outlined
                                    : Icons.login_rounded,
                                color: palette.textSecondary,
                                size: 19,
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

            // 2. Scrollable Body
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppTheme.maxContentWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // User Identity Card with Motorsport Cover Banner
                          Container(
                            decoration: BoxDecoration(
                              color: palette.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: palette.border),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(19),
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: ProfileCoverBanner(
                                      coverBase64: prefs.coverBase64,
                                      coverPreset: prefs.coverPreset,
                                      borderRadius: 19,
                                    ),
                                  ),
                                  SizedBox(
                                    width: double.infinity,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 22,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          UserProfileAvatar(
                                            name: name,
                                            avatarBase64: prefs.avatarBase64,
                                            avatarPreset: prefs.avatarPreset,
                                            size: 80,
                                          ),
                                          const SizedBox(height: 12),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isMember
                                                  ? AppColors.success
                                                      .withValues(alpha: 0.2)
                                                  : Colors.white
                                                      .withValues(alpha: 0.14),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              border: Border.all(
                                                color: isMember
                                                    ? AppColors.success
                                                        .withValues(alpha: 0.55)
                                                    : Colors.white
                                                        .withValues(alpha: 0.28),
                                              ),
                                            ),
                                            child: Text(
                                              isMember
                                                  ? strings.paddockMember
                                                  : strings.guestMode,
                                              style: AppTextStyles.labelSm(
                                                color: isMember
                                                    ? AppColors.success
                                                    : Colors.white
                                                        .withValues(alpha: 0.92),
                                                fontWeight: FontWeight.w700,
                                              ).copyWith(fontSize: 9.5),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            name,
                                            textAlign: TextAlign.center,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.rajdhani(
                                              color: Colors.white,
                                              fontSize: 23,
                                              fontWeight: FontWeight.w700,
                                              height: 1.1,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            prefs.username.isNotEmpty
                                                ? '@${prefs.username} • $email'
                                                : email,
                                            textAlign: TextAlign.center,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyles.telemetrySm(
                                              color: Colors.white
                                                  .withValues(alpha: 0.78),
                                            ),
                                          ),
                                          if (prefs.bio.isNotEmpty) ...[
                                            const SizedBox(height: 6),
                                            Text(
                                              prefs.bio,
                                              textAlign: TextAlign.center,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTextStyles.bodySm(
                                                color: Colors.white
                                                    .withValues(alpha: 0.78),
                                              ),
                                            ),
                                          ],
                                          const SizedBox(height: 14),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 8,
                                            alignment: WrapAlignment.center,
                                            runAlignment: WrapAlignment.center,
                                            children: [
                                              if (isMember) ...[
                                                _PillActionButton(
                                                  label: strings.editProfile,
                                                  icon: Icons.edit_outlined,
                                                  onTap: () {
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder: (_) =>
                                                            const EditProfileScreen(),
                                                      ),
                                                    );
                                                  },
                                                ),
                                                _PillActionButton(
                                                  label: strings.passwordLabel,
                                                  icon:
                                                      Icons.lock_reset_rounded,
                                                  onTap: () {
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder: (_) =>
                                                            const ChangePasswordScreen(),
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ] else
                                                _PillActionButton(
                                                  label: strings.signInJoin,
                                                  icon: Icons.login_rounded,
                                                  accent: AppColors.f1Red,
                                                  filled: true,
                                                  onTap: () {
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder: (_) =>
                                                            const LoginScreen(),
                                                      ),
                                                    );
                                                  },
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 22),

                          // MY GARAGE (4 Interactive Favorite Slots — Locked/Unknown saat Guest)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _SectionHeader(title: strings.myGarage),
                              Text(
                                isMember
                                    ? strings.tapSlotToChange
                                    : (strings.isId
                                        ? 'Login untuk membuka'
                                        : 'Sign in to unlock'),
                                style: AppTextStyles.telemetrySm(
                                  color: palette.textMuted,
                                ).copyWith(fontSize: 10),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _GarageDriverSlot(
                                    badge: 'F1 DRIVER',
                                    name: prefs.favoriteF1Driver,
                                    number: favF1DriverProfile?.number ?? '',
                                    wikiTitle: favF1DriverProfile?.wikiTitle,
                                    code: favF1DriverProfile?.code ?? '',
                                    isF1: true,
                                    isLocked: !isMember,
                                    lockedSubtitle: strings.isId
                                        ? 'Login untuk membuka'
                                        : 'Sign in to unlock',
                                    accentColor: AppColors.f1Red,
                                    badgeBg: AppColors.f1RedContainer,
                                    badgeText: AppColors.onF1RedContainer,
                                    onTap: () {
                                      if (!isMember) {
                                        _promptGuestMyGarage(strings);
                                        return;
                                      }
                                      _showDriverPicker(
                                        series: 'f1',
                                        currentName: prefs.favoriteF1Driver,
                                        uid: uid,
                                        strings: strings,
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _GarageTeamSlot(
                                    badge: 'F1 TEAM',
                                    teamName: prefs.favoriteF1Team,
                                    isMotoGP: false,
                                    isLocked: !isMember,
                                    lockedSubtitle: strings.isId
                                        ? 'Login untuk membuka'
                                        : 'Sign in to unlock',
                                    teamCode: favF1TeamInfo?.code ?? 'F1',
                                    teamColor: favF1TeamInfo != null
                                        ? Color(favF1TeamInfo.colorValue)
                                        : AppColors.f1Red,
                                    accentColor: AppColors.f1Red,
                                    badgeBg: AppColors.f1RedContainer,
                                    badgeText: AppColors.onF1RedContainer,
                                    onTap: () {
                                      if (!isMember) {
                                        _promptGuestMyGarage(strings);
                                        return;
                                      }
                                      _showTeamPicker(
                                        series: 'f1',
                                        currentTeam: prefs.favoriteF1Team,
                                        uid: uid,
                                        strings: strings,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _GarageDriverSlot(
                                    badge: 'MOTOGP RIDER',
                                    name: prefs.favoriteMotoRider,
                                    number: favMotoDriverProfile?.number ?? '',
                                    wikiTitle: favMotoDriverProfile?.wikiTitle,
                                    code: favMotoDriverProfile?.code ?? '',
                                    isF1: false,
                                    isLocked: !isMember,
                                    lockedSubtitle: strings.isId
                                        ? 'Login untuk membuka'
                                        : 'Sign in to unlock',
                                    accentColor: AppColors.motoGpOrange,
                                    badgeBg: AppColors.motoGpOrangeContainer,
                                    badgeText:
                                        AppColors.onMotoGpOrangeContainer,
                                    onTap: () {
                                      if (!isMember) {
                                        _promptGuestMyGarage(strings);
                                        return;
                                      }
                                      _showDriverPicker(
                                        series: 'motogp',
                                        currentName: prefs.favoriteMotoRider,
                                        uid: uid,
                                        strings: strings,
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _GarageTeamSlot(
                                    badge: 'MOTOGP TEAM',
                                    teamName: prefs.favoriteMotoTeam,
                                    isMotoGP: true,
                                    isLocked: !isMember,
                                    lockedSubtitle: strings.isId
                                        ? 'Login untuk membuka'
                                        : 'Sign in to unlock',
                                    teamCode: favMotoTeamInfo?.code ?? 'MGP',
                                    teamColor: favMotoTeamInfo != null
                                        ? Color(favMotoTeamInfo.colorValue)
                                        : AppColors.motoGpOrange,
                                    accentColor: AppColors.motoGpOrange,
                                    badgeBg: AppColors.motoGpOrangeContainer,
                                    badgeText:
                                        AppColors.onMotoGpOrangeContainer,
                                    onTap: () {
                                      if (!isMember) {
                                        _promptGuestMyGarage(strings);
                                        return;
                                      }
                                      _showTeamPicker(
                                        series: 'motogp',
                                        currentTeam: prefs.favoriteMotoTeam,
                                        uid: uid,
                                        strings: strings,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // PREFERENCES (termasuk Language & App Appearance real-time)
                          _SectionHeader(title: strings.preferences),
                          const SizedBox(height: 10),
                          Material(
                            color: palette.surface,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(color: palette.border),
                            ),
                            child: Column(
                              children: [
                                _SettingsTile(
                                  icon: Icons.sports_score_rounded,
                                  title: strings.defaultSeries,
                                  trailingText: strings
                                      .defaultSeriesLabel(prefs.defaultSeries),
                                  onTap: () => _showOptionPicker(
                                    title: strings.defaultSeries,
                                    options: [
                                      const (
                                        value: 'Formula 1',
                                        label: 'Formula 1',
                                        subtitle:
                                            '24 Grands Prix • OpenF1 Telemetry',
                                      ),
                                      const (
                                        value: 'MotoGP',
                                        label: 'MotoGP',
                                        subtitle:
                                            '22 Grands Prix • Official 2026 Grid',
                                      ),
                                      (
                                        value: 'Both',
                                        label: strings.bothSeriesLabel,
                                        subtitle: strings.bothSeriesSubtitle,
                                      ),
                                    ],
                                    currentValue: prefs.defaultSeries,
                                    onSelected: (val) {
                                      _updatePrefAndSync(
                                        uid: uid,
                                        defaultSeries: val,
                                      );
                                    },
                                  ),
                                ),
                                Divider(height: 1, color: palette.border),
                                _SettingsTile(
                                  icon: Icons.schedule_rounded,
                                  title: strings.timezone,
                                  trailingText: _timezoneLabel(prefs.timezone),
                                  onTap: () => _showOptionPicker(
                                    title: strings.timezone,
                                    options: const [
                                      (
                                        value: 'WIB',
                                        label: 'WIB (UTC+7)',
                                        subtitle: null
                                      ),
                                      (
                                        value: 'WITA',
                                        label: 'WITA (UTC+8)',
                                        subtitle: null
                                      ),
                                      (
                                        value: 'WIT',
                                        label: 'WIT (UTC+9)',
                                        subtitle: null
                                      ),
                                    ],
                                    currentValue: prefs.timezone,
                                    onSelected: (val) {
                                      _updatePrefAndSync(
                                        uid: uid,
                                        timezone: val,
                                      );
                                    },
                                  ),
                                ),
                                Divider(height: 1, color: palette.border),
                                _SettingsTile(
                                  icon: Icons.speed_rounded,
                                  title: strings.speedUnit,
                                  trailingText: prefs.speedUnit,
                                  onTap: () => _showOptionPicker(
                                    title: strings.speedUnit,
                                    options: const [
                                      (
                                        value: 'km/h',
                                        label: 'km/h',
                                        subtitle: null
                                      ),
                                      (
                                        value: 'mph',
                                        label: 'mph',
                                        subtitle: null
                                      ),
                                    ],
                                    currentValue: prefs.speedUnit,
                                    onSelected: (val) {
                                      _updatePrefAndSync(
                                        uid: uid,
                                        speedUnit: val,
                                      );
                                    },
                                  ),
                                ),
                                Divider(height: 1, color: palette.border),
                                _SettingsTile(
                                  icon: Icons.translate_rounded,
                                  title: strings.language,
                                  trailingText: strings.languageDisplay,
                                  onTap: () => _showOptionPicker(
                                    title: strings.language,
                                    options: const [
                                      (
                                        value: 'id',
                                        label: 'Indonesia',
                                        subtitle: 'Bahasa Indonesia'
                                      ),
                                      (
                                        value: 'en',
                                        label: 'English',
                                        subtitle: 'English (International)'
                                      ),
                                    ],
                                    currentValue: prefs.language,
                                    onSelected: (val) {
                                      _updatePrefAndSync(
                                        uid: uid,
                                        language: val,
                                      );
                                    },
                                  ),
                                ),
                                Divider(height: 1, color: palette.border),
                                _SettingsTile(
                                  icon: Icons.font_download_outlined,
                                  title: strings.fontFamilyLabel,
                                  trailingText: UserPreferencesService
                                      .fontDisplayName(prefs.fontFamily),
                                  onTap: () => _showFontPicker(
                                    currentFont: prefs.fontFamily,
                                    strings: strings,
                                  ),
                                ),
                                Divider(height: 1, color: palette.border),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    12,
                                    16,
                                    14,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.palette_outlined,
                                            color: palette.textPrimary,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Text(
                                              strings.appAppearance,
                                              style: AppTextStyles.bodyMd(
                                                color: palette.textPrimary,
                                              ).copyWith(
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            strings.appearanceLabel(
                                              prefs.appearance,
                                            ),
                                            style: AppTextStyles.labelSm(
                                              color: palette.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: BoxDecoration(
                                          color: palette.surfaceLow,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: palette.border,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            (
                                              key: 'system',
                                              icon: Icons
                                                  .brightness_auto_rounded,
                                              label: strings.themeSystemShort,
                                            ),
                                            (
                                              key: 'light',
                                              icon: Icons.light_mode_rounded,
                                              label: strings.themeLightShort,
                                            ),
                                            (
                                              key: 'dark',
                                              icon: Icons.dark_mode_rounded,
                                              label: strings.themeDarkShort,
                                            ),
                                          ].map((opt) {
                                            final normalized =
                                                AppTheme.normalizeAppearance(
                                              prefs.appearance,
                                            );
                                            final active =
                                                normalized == opt.key;
                                            return Expanded(
                                              child: GestureDetector(
                                                onTap: () => _updatePrefAndSync(
                                                  uid: uid,
                                                  appearance: opt.key,
                                                ),
                                                behavior:
                                                    HitTestBehavior.opaque,
                                                child: AnimatedContainer(
                                                  duration: const Duration(
                                                    milliseconds: 180,
                                                  ),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    vertical: 8,
                                                    horizontal: 6,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: active
                                                        ? AppColors.f1Red
                                                        : Colors.transparent,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      11,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Icon(
                                                        opt.icon,
                                                        size: 14,
                                                        color: active
                                                            ? Colors.white
                                                            : palette
                                                                .textSecondary,
                                                      ),
                                                      const SizedBox(width: 5),
                                                      Flexible(
                                                        child: Text(
                                                          opt.label,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: AppTextStyles
                                                              .labelSm(
                                                            color: active
                                                                ? Colors.white
                                                                : palette
                                                                    .textSecondary,
                                                            fontWeight: active
                                                                ? FontWeight
                                                                    .w700
                                                                : FontWeight
                                                                    .w500,
                                                          ).copyWith(
                                                            fontSize: 11,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Divider(height: 1, color: palette.border),
                                ListTile(
                                  leading: Icon(
                                    Icons.notifications_active_outlined,
                                    color: palette.textPrimary,
                                    size: 20,
                                  ),
                                  title: Text(
                                    strings.raceReminderTitle,
                                    style: AppTextStyles.bodyMd(
                                      color: palette.textPrimary,
                                    ).copyWith(fontWeight: FontWeight.w500),
                                  ),
                                  subtitle: Text(
                                    strings.raceReminderSubtitle,
                                    style: AppTextStyles.bodySm(
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                  trailing: Switch(
                                    value: prefs.raceRemindersEnabled,
                                    activeThumbColor: Colors.white,
                                    activeTrackColor: AppColors.primary,
                                    inactiveThumbColor: palette.textSecondary,
                                    inactiveTrackColor: palette.surfaceHighest,
                                    onChanged: (val) {
                                      _updatePrefAndSync(
                                        uid: uid,
                                        raceRemindersEnabled: val,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // ACCOUNT & SUPPORT (tepat di atas ABOUT PITWALL)
                          _SectionHeader(title: strings.accountAndSupport),
                          const SizedBox(height: 10),
                          Material(
                            color: palette.surface,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(color: palette.border),
                            ),
                            child: Column(
                              children: [
                                _SettingsTile(
                                  icon: Icons.help_outline_rounded,
                                  title: strings.helpAndFaq,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const HelpFaqScreen(),
                                      ),
                                    );
                                  },
                                ),
                                Divider(height: 1, color: palette.border),
                                _SettingsTile(
                                  icon: Icons.bug_report_outlined,
                                  title: strings.reportBugFeedback,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const ReportBugScreen(),
                                      ),
                                    );
                                  },
                                ),
                                Divider(height: 1, color: palette.border),
                                _SettingsTile(
                                  icon: Icons.privacy_tip_outlined,
                                  title: strings.privacyPolicyTab,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const PrivacyTermsScreen(
                                          initialTab: 0,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                Divider(height: 1, color: palette.border),
                                _SettingsTile(
                                  icon: Icons.description_outlined,
                                  title: strings.termsOfUseTab,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const PrivacyTermsScreen(
                                          initialTab: 1,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                Divider(height: 1, color: palette.border),
                                _SettingsTile(
                                  icon: isMember
                                      ? Icons.logout_rounded
                                      : Icons.login_rounded,
                                  title: isMember
                                      ? strings.signOut
                                      : strings.signIn,
                                  titleColor: isMember
                                      ? AppColors.error
                                      : AppColors.primary,
                                  iconColor: isMember
                                      ? AppColors.error
                                      : AppColors.primary,
                                  onTap: () async {
                                    if (isMember) {
                                      await AuthService.instance.signOut();
                                      UserPreferencesService.instance
                                          .resetLoadedUser();
                                    }
                                    if (!context.mounted) return;
                                    Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(
                                        builder: (_) => const LoginScreen(),
                                      ),
                                      (route) => false,
                                    );
                                  },
                                ),
                                if (isMember) ...[
                                  Divider(height: 1, color: palette.border),
                                  _SettingsTile(
                                    icon: Icons.delete_forever_outlined,
                                    title: strings.deleteAccount,
                                    titleColor:
                                        AppColors.error.withValues(alpha: 0.9),
                                    iconColor:
                                        AppColors.error.withValues(alpha: 0.9),
                                    onTap: () =>
                                        _confirmAndDeleteAccount(strings),
                                  ),
                                ],
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // ABOUT PITWALL
                          _SectionHeader(title: strings.aboutPitwall),
                          const SizedBox(height: 10),
                          Container(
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
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(11),
                                        border: Border.all(
                                          color: palette.border,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.asset(
                                          'assets/branding/pitwall_icon.png',
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        strings.aboutTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.titleSm(
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.surfaceElevated,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color: palette.border,
                                        ),
                                      ),
                                      child: Text(
                                        'v1.6.0',
                                        style: AppTextStyles.telemetrySm(
                                          color: AppColors.primary,
                                        ).copyWith(fontSize: 10),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  strings.aboutSources,
                                  style: AppTextStyles.bodySm(
                                    color: palette.textSecondary,
                                  ).copyWith(height: 1.45),
                                ),
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const AnimatedSplashScreen(
                                            replayMode: true,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.play_circle_outline_rounded,
                                      size: 16,
                                    ),
                                    label: Text(
                                      strings.replayOpening,
                                      style: AppTextStyles.labelSm(
                                        color: palette.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: palette.textPrimary,
                                      side: BorderSide(color: palette.border),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(999),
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Text(
      title,
      style: AppTextStyles.headlineSm(color: palette.textSecondary)
          .copyWith(fontSize: 15, letterSpacing: 0.8),
    );
  }
}

class _PillActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color? accent;
  final bool filled;
  final VoidCallback onTap;

  const _PillActionButton({
    required this.label,
    required this.icon,
    this.accent,
    this.filled = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = filled && accent != null
        ? accent!
        : (accent != null
            ? accent!.withValues(alpha: 0.25)
            : Colors.white.withValues(alpha: 0.14));
    final border = filled && accent != null
        ? accent!
        : (accent ?? Colors.white.withValues(alpha: 0.3));

    return Material(
      color: bg,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(color: border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.labelMd(
                  color: Colors.white,
                  fontWeight: filled ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GarageDriverSlot extends StatelessWidget {
  final String badge;
  final String name;
  final String number;
  final String? wikiTitle;
  final String code;
  final bool isF1;
  final bool isLocked;
  final String lockedSubtitle;
  final Color accentColor;
  final Color badgeBg;
  final Color badgeText;
  final VoidCallback onTap;

  const _GarageDriverSlot({
    required this.badge,
    required this.name,
    required this.number,
    required this.wikiTitle,
    required this.code,
    required this.isF1,
    this.isLocked = false,
    this.lockedSubtitle = 'Sign in to unlock',
    required this.accentColor,
    required this.badgeBg,
    required this.badgeText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 3,
              color: isLocked
                  ? accentColor.withValues(alpha: 0.35)
                  : accentColor,
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.42),
                            ),
                          ),
                          child: Text(
                            badge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelSm(
                              color: accentColor,
                              fontWeight: FontWeight.w700,
                            ).copyWith(fontSize: 9),
                          ),
                        ),
                      ),
                      Icon(
                        isLocked
                            ? Icons.lock_outline_rounded
                            : Icons.swap_horiz_rounded,
                        size: 15,
                        color: palette.textMuted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (isLocked)
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: palette.surfaceLow,
                            shape: BoxShape.circle,
                            border: Border.all(color: palette.border),
                          ),
                          child: Icon(
                            Icons.lock_outline_rounded,
                            size: 18,
                            color: palette.textMuted,
                          ),
                        )
                      else
                        DriverPortrait(
                          name: name,
                          code: code,
                          number: number,
                          wikiTitle: wikiTitle,
                          isF1: isF1,
                          accentColor: accentColor,
                          size: 40,
                        ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isLocked ? 'Unknown' : name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleSm(
                                color: isLocked
                                    ? palette.textSecondary
                                    : palette.textPrimary,
                              ).copyWith(height: 1.15),
                            ),
                            if (isLocked) ...[
                              const SizedBox(height: 2),
                              Text(
                                lockedSubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySm(
                                  color: palette.textMuted,
                                ).copyWith(fontSize: 10.5),
                              ),
                            ] else if (number.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                '#$number',
                                style: AppTextStyles.telemetrySm(
                                  color: accentColor,
                                ).copyWith(fontSize: 11),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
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

class _GarageTeamSlot extends StatelessWidget {
  final String badge;
  final String teamName;
  final bool isMotoGP;
  final bool isLocked;
  final String lockedSubtitle;
  final String teamCode;
  final Color teamColor;
  final Color accentColor;
  final Color badgeBg;
  final Color badgeText;
  final VoidCallback onTap;

  const _GarageTeamSlot({
    required this.badge,
    required this.teamName,
    required this.isMotoGP,
    this.isLocked = false,
    this.lockedSubtitle = 'Sign in to unlock',
    required this.teamCode,
    required this.teamColor,
    required this.accentColor,
    required this.badgeBg,
    required this.badgeText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 3,
              color: isLocked
                  ? accentColor.withValues(alpha: 0.35)
                  : teamColor,
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.42),
                            ),
                          ),
                          child: Text(
                            badge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelSm(
                              color: accentColor,
                              fontWeight: FontWeight.w700,
                            ).copyWith(fontSize: 9),
                          ),
                        ),
                      ),
                      Icon(
                        isLocked
                            ? Icons.lock_outline_rounded
                            : Icons.swap_horiz_rounded,
                        size: 15,
                        color: palette.textMuted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (isLocked)
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: palette.surfaceLow,
                            shape: BoxShape.circle,
                            border: Border.all(color: palette.border),
                          ),
                          child: Icon(
                            Icons.lock_outline_rounded,
                            size: 18,
                            color: palette.textMuted,
                          ),
                        )
                      else
                        TeamLogoBadge(
                          teamName: teamName,
                          isMotoGP: isMotoGP,
                          fallbackColor: teamColor,
                          size: 40,
                          borderRadius: 10,
                        ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isLocked ? 'Unknown' : teamName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleSm(
                                color: isLocked
                                    ? palette.textSecondary
                                    : palette.textPrimary,
                              ).copyWith(height: 1.15),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isLocked ? lockedSubtitle : teamCode,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: isLocked
                                  ? AppTextStyles.bodySm(
                                      color: palette.textMuted,
                                    ).copyWith(fontSize: 10.5)
                                  : AppTextStyles.telemetrySm(
                                      color: palette.textSecondary,
                                    ).copyWith(fontSize: 10.5),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailingText;
  final Color? titleColor;
  final Color? iconColor;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.trailingText,
    this.titleColor,
    this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: iconColor ?? palette.textSecondary, size: 20),
      title: Text(
        title,
        style: AppTextStyles.bodyMd(color: titleColor ?? palette.textPrimary)
            .copyWith(fontWeight: FontWeight.w500),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null) ...[
            Text(
              trailingText!,
              style: AppTextStyles.bodySm(color: palette.textSecondary),
            ),
            const SizedBox(width: 4),
          ],
          Icon(
            Icons.chevron_right_rounded,
            color: palette.textMuted,
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _DriverPickerSheet extends StatefulWidget {
  final String title;
  final String searchHint;
  final List<DriverCharacterProfile> drivers;
  final String currentName;
  final Color accentColor;

  const _DriverPickerSheet({
    required this.title,
    required this.searchHint,
    required this.drivers,
    required this.currentName,
    required this.accentColor,
  });

  @override
  State<_DriverPickerSheet> createState() => _DriverPickerSheetState();
}

class _DriverPickerSheetState extends State<_DriverPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final p = PitWallPalette.of(context);
    final filtered = widget.drivers.where((d) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return d.name.toLowerCase().contains(q) ||
          d.code.toLowerCase().contains(q) ||
          d.number.contains(q);
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.9,
      expand: false,
      builder: (ctx, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                widget.title,
                style: AppTextStyles.headlineSm(color: p.textPrimary),
              ),
              const SizedBox(height: 10),
              TextField(
                onChanged: (v) => setState(() => _query = v.trim()),
                style: AppTextStyles.bodyMd(color: p.textPrimary),
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  hintStyle: AppTextStyles.bodySm(color: p.textMuted),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: p.textSecondary,
                    size: 19,
                  ),
                  filled: true,
                  fillColor: p.surfaceLow,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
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
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final d = filtered[index];
                    final isSelected =
                        d.name.toLowerCase() == widget.currentName.toLowerCase();
                    return Material(
                      color: isSelected
                          ? widget.accentColor.withValues(alpha: 0.14)
                          : p.surfaceLow,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isSelected ? widget.accentColor : p.border,
                        ),
                      ),
                      child: ListTile(
                        onTap: () => Navigator.of(context).pop(d),
                        leading: DriverPortrait(
                          name: d.name,
                          code: d.code,
                          number: d.number,
                          wikiTitle: d.wikiTitle,
                          isF1: d.series == 'f1',
                          accentColor: widget.accentColor,
                          size: 40,
                        ),
                        title: Text(
                          d.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleSm(color: p.textPrimary),
                        ),
                        subtitle: Text(
                          '#${d.number} • ${d.nationality}',
                          style: AppTextStyles.bodySm(color: p.textSecondary),
                        ),
                        trailing: isSelected
                            ? Icon(
                                Icons.check_circle_rounded,
                                color: widget.accentColor,
                                size: 20,
                              )
                            : null,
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

class _TeamPickerSheet extends StatefulWidget {
  final String title;
  final String searchHint;
  final List<TeamInfo> teams;
  final String currentTeam;
  final Color accentColor;

  const _TeamPickerSheet({
    required this.title,
    required this.searchHint,
    required this.teams,
    required this.currentTeam,
    required this.accentColor,
  });

  @override
  State<_TeamPickerSheet> createState() => _TeamPickerSheetState();
}

class _TeamPickerSheetState extends State<_TeamPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final p = PitWallPalette.of(context);
    final filtered = widget.teams.where((t) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return t.name.toLowerCase().contains(q) ||
          t.code.toLowerCase().contains(q);
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.68,
      minChildSize: 0.45,
      maxChildSize: 0.88,
      expand: false,
      builder: (ctx, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                widget.title,
                style: AppTextStyles.headlineSm(color: p.textPrimary),
              ),
              const SizedBox(height: 10),
              TextField(
                onChanged: (v) => setState(() => _query = v.trim()),
                style: AppTextStyles.bodyMd(color: p.textPrimary),
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  hintStyle: AppTextStyles.bodySm(color: p.textMuted),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: p.textSecondary,
                    size: 19,
                  ),
                  filled: true,
                  fillColor: p.surfaceLow,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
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
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final team = filtered[index];
                    final isSelected = team.name.toLowerCase() ==
                        widget.currentTeam.toLowerCase();
                    final teamColor = Color(team.colorValue);
                    return Material(
                      color: isSelected
                          ? teamColor.withValues(alpha: 0.16)
                          : p.surfaceLow,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isSelected ? teamColor : p.border,
                        ),
                      ),
                      child: ListTile(
                        onTap: () => Navigator.of(context).pop(team),
                        leading: TeamLogoBadge(
                          teamName: team.name,
                          isMotoGP: team.series == 'motogp',
                          fallbackColor: teamColor,
                          size: 38,
                          borderRadius: 10,
                        ),
                        title: Text(
                          team.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleSm(color: p.textPrimary),
                        ),
                        subtitle: Text(
                          team.code,
                          style: AppTextStyles.telemetrySm(
                            color: p.textSecondary,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(
                                Icons.check_circle_rounded,
                                color: teamColor,
                                size: 20,
                              )
                            : null,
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
