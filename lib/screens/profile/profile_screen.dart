import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/firestore_service.dart';
import '../auth/login_screen.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _formatFavoriteName(String value) {
    final parts = value.split('•');
    return parts.first.trim();
  }

  String _formatFavoriteSubtitle(String value, String fallback) {
    final parts = value.split('•');
    if (parts.length > 1) return parts[1].trim();
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    if (FirebaseBootstrap.isInitialized && user != null) {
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
          final favF1 = profile?.favoriteF1Driver ?? 'Max Verstappen • VER';
          final favMoto =
              profile?.favoriteMotoRider ?? 'Francesco Bagnaia • BAG';
          final remindersOn = profile?.raceRemindersEnabled ?? true;

          return _buildScaffold(
            context,
            name: name,
            email: email,
            favF1Name: _formatFavoriteName(favF1),
            favF1Team: _formatFavoriteSubtitle(favF1, 'Formula 1'),
            favMotoName: _formatFavoriteName(favMoto),
            favMotoTeam: _formatFavoriteSubtitle(favMoto, 'MotoGP'),
            remindersOn: remindersOn,
            onToggleReminders: (val) async {
              try {
                await FirestoreService.instance.updateUserProfile(
                  uid: user.uid,
                  raceRemindersEnabled: val,
                );
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Failed to update notification setting.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
          );
        },
      );
    }

    return _buildScaffold(
      context,
      name: 'Alex Pratama',
      email: 'alex@example.com',
      favF1Name: 'Max Verstappen',
      favF1Team: 'Red Bull Racing',
      favMotoName: 'Francesco Bagnaia',
      favMotoTeam: 'Ducati Lenovo',
      remindersOn: true,
      onToggleReminders: null,
    );
  }

  Widget _buildScaffold(
    BuildContext context, {
    required String name,
    required String email,
    required String favF1Name,
    required String favF1Team,
    required String favMotoName,
    required String favMotoTeam,
    required bool remindersOn,
    required ValueChanged<bool>? onToggleReminders,
  }) {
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
                        Expanded(
                          child: Text(
                            'PROFILE',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.rajdhani(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              height: 1.0,
                            ),
                          ),
                        ),
                        Material(
                          color: AppColors.surface,
                          shape: const CircleBorder(
                            side: BorderSide(color: AppColors.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const EditProfileScreen(),
                                ),
                              );
                            },
                            child: const SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(
                                Icons.settings_outlined,
                                color: AppColors.textSecondary,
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
                          // User Identity Card (Stitch centered layout)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 22,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 82,
                                  height: 82,
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppColors.f1Red,
                                        AppColors.motoGpOrange,
                                      ],
                                    ),
                                  ),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.surfaceElevated,
                                    ),
                                    child: const Icon(
                                      Icons.person_rounded,
                                      color: AppColors.textPrimary,
                                      size: 40,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.rajdhani(
                                    color: AppColors.textPrimary,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.telemetrySm(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Material(
                                  color: AppColors.surfaceElevated,
                                  clipBehavior: Clip.antiAlias,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(999),
                                    side: const BorderSide(
                                      color: AppColors.border,
                                    ),
                                  ),
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const EditProfileScreen(),
                                        ),
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 8,
                                      ),
                                      child: Text(
                                        'Edit Profile',
                                        style: AppTextStyles.labelMd(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // Favorites Section
                          const _SectionHeader(title: 'MY FAVORITES'),
                          const SizedBox(height: 10),
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _FavoriteCard(
                                    series: 'FORMULA 1',
                                    name: favF1Name,
                                    team: favF1Team,
                                    accentColor: AppColors.f1Red,
                                    badgeBg: AppColors.f1RedContainer,
                                    badgeText: AppColors.onF1RedContainer,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _FavoriteCard(
                                    series: 'MOTOGP',
                                    name: favMotoName,
                                    team: favMotoTeam,
                                    accentColor: AppColors.motoGpOrange,
                                    badgeBg: AppColors.motoGpOrangeContainer,
                                    badgeText:
                                        AppColors.onMotoGpOrangeContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // Preferences Section
                          const _SectionHeader(title: 'PREFERENCES'),
                          const SizedBox(height: 10),
                          Material(
                            color: AppColors.surface,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: const BorderSide(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                ListTile(
                                  leading: const Icon(
                                    Icons.notifications_active_outlined,
                                    color: AppColors.textPrimary,
                                    size: 20,
                                  ),
                                  title: Text(
                                    'Race Notifications',
                                    style: AppTextStyles.bodyMd(
                                      color: AppColors.textPrimary,
                                    ).copyWith(fontWeight: FontWeight.w500),
                                  ),
                                  subtitle: Text(
                                    'Qualifying, Sprint & Race reminders',
                                    style: AppTextStyles.bodySm(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  trailing: Switch(
                                    value: remindersOn,
                                    activeThumbColor: AppColors.textPrimary,
                                    activeTrackColor: AppColors.primary,
                                    inactiveThumbColor: AppColors.textSecondary,
                                    inactiveTrackColor: AppColors.surfaceHighest,
                                    onChanged: onToggleReminders ?? (_) {},
                                  ),
                                ),
                                const Divider(
                                  height: 1,
                                  color: AppColors.border,
                                ),
                                _SettingsTile(
                                  icon: Icons.schedule_rounded,
                                  title: 'Timezone',
                                  trailingText: 'WIB (UTC+7)',
                                  onTap: () {},
                                ),
                                const Divider(
                                  height: 1,
                                  color: AppColors.border,
                                ),
                                _SettingsTile(
                                  icon: Icons.sports_score_rounded,
                                  title: 'Followed Series',
                                  trailingText: 'F1 & MotoGP',
                                  onTap: () {},
                                ),
                                const Divider(
                                  height: 1,
                                  color: AppColors.border,
                                ),
                                _SettingsTile(
                                  icon: Icons.dark_mode_outlined,
                                  title: 'App Appearance',
                                  trailingText: 'Dark',
                                  onTap: () {},
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // Account & Support Section
                          const _SectionHeader(title: 'ACCOUNT & SUPPORT'),
                          const SizedBox(height: 10),
                          Material(
                            color: AppColors.surface,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: const BorderSide(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                _SettingsTile(
                                  icon: Icons.lock_reset_rounded,
                                  title: 'Change Password',
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const ChangePasswordScreen(),
                                      ),
                                    );
                                  },
                                ),
                                const Divider(
                                  height: 1,
                                  color: AppColors.border,
                                ),
                                _SettingsTile(
                                  icon: Icons.help_outline_rounded,
                                  title: 'Help & Feedback',
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'PitWall Support • support@pitwall.app',
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                ),
                                const Divider(
                                  height: 1,
                                  color: AppColors.border,
                                ),
                                _SettingsTile(
                                  icon: Icons.verified_user_outlined,
                                  title: 'Privacy Policy',
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Your profile data is secured with Firebase.',
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // Logout Pill Button
                          SizedBox(
                            height: 50,
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await AuthService.instance.signOut();
                                if (!context.mounted) return;
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(
                                    builder: (_) => const LoginScreen(),
                                  ),
                                  (route) => false,
                                );
                              },
                              icon: const Icon(Icons.logout_rounded, size: 18),
                              label: Text(
                                'Sign Out',
                                style: AppTextStyles.labelMd(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w700,
                                ).copyWith(fontSize: 14),
                              ),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.surface,
                                foregroundColor: AppColors.error,
                                side: BorderSide(
                                  color:
                                      AppColors.f1Red.withValues(alpha: 0.55),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),
                          Text(
                            'Version 1.0.0',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.telemetrySm(
                              color: AppColors.textMuted,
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
    return Text(
      title,
      style: AppTextStyles.headlineSm(color: AppColors.textSecondary)
          .copyWith(fontSize: 15, letterSpacing: 0.8),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  final String series;
  final String name;
  final String team;
  final Color accentColor;
  final Color badgeBg;
  final Color badgeText;

  const _FavoriteCard({
    required this.series,
    required this.name,
    required this.team,
    required this.accentColor,
    required this.badgeBg,
    required this.badgeText,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 3, color: accentColor),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    series,
                    style: AppTextStyles.labelSm(
                      color: badgeText,
                      fontWeight: FontWeight.w600,
                    ).copyWith(fontSize: 10),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMd(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  team,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySm(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailingText;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.trailingText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.textSecondary, size: 20),
      title: Text(
        title,
        style: AppTextStyles.bodyMd(color: AppColors.textPrimary)
            .copyWith(fontWeight: FontWeight.w500),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null) ...[
            Text(
              trailingText!,
              style: AppTextStyles.bodySm(color: AppColors.textSecondary),
            ),
            const SizedBox(width: 4),
          ],
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textMuted,
            size: 20,
          ),
        ],
      ),
    );
  }
}
