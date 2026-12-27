import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import '../services/auth_service.dart';
import '../services/user_preferences_service.dart';

/// Widget avatar profil user reusable yang secara otomatis menyimak perubahan
/// `UserPreferencesService` (`avatarBase64`, `avatarPreset`, atau fallback inisial/ikon).
///
/// Gunakan [overrideAvatar] + [overrideName] untuk menampilkan avatar author lain
/// (mis. kartu postingan/komentar komunitas), atau biarkan kosong untuk menampilkan
/// avatar user yang sedang aktif login.
class UserAvatarBadge extends StatelessWidget {
  final double size;
  final Color borderColor;
  final double borderWidth;
  final VoidCallback? onTap;
  final String? overrideAvatar; // base64 | 'preset:<key>' | ''
  final String? overrideName;
  final String? authorUid; // jika cocok dengan currentUser.uid, pakai avatar live user

  const UserAvatarBadge({
    super.key,
    this.size = 36,
    this.borderColor = AppColors.primary,
    this.borderWidth = 1.5,
    this.onTap,
    this.overrideAvatar,
    this.overrideName,
    this.authorUid,
  });

  Widget _buildInner({
    required String avatarValue,
    required String displayName,
    required bool isGuest,
  }) {
    // 1. Foto profil base64
    if (avatarValue.isNotEmpty && !avatarValue.startsWith('preset:')) {
      try {
        final bytes = base64Decode(avatarValue);
        return ClipOval(
          child: Image.memory(
            bytes,
            width: size,
            height: size,
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
        );
      } catch (_) {}
    }

    // 2. Preset Motorsport Avatar
    if (avatarValue.startsWith('preset:')) {
      final presetKey = avatarValue.substring('preset:'.length);
      final (IconData icon, Color color) = switch (presetKey) {
        'helmet_red' => (Icons.sports_motorsports_rounded, AppColors.f1Red),
        'helmet_orange' => (
            Icons.two_wheeler_rounded,
            AppColors.motoGpOrange,
          ),
        'helmet_gold' => (Icons.emoji_events_rounded, AppColors.metallicGold),
        'helmet_blue' => (Icons.speed_rounded, const Color(0xFF38BDF8)),
        'flag' => (Icons.flag_rounded, AppColors.success),
        _ => (Icons.sports_motorsports_rounded, AppColors.f1Red),
      };

      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.22),
        ),
        child: Icon(icon, color: color, size: size * 0.52),
      );
    }

    // 3. Fallback inisial (jika sudah login atau ada nama) atau ikon person (guest)
    if (!isGuest && displayName.trim().isNotEmpty) {
      final initial = displayName.trim()[0].toUpperCase();
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.f1Red.withValues(alpha: 0.85),
              AppColors.motoGpOrange.withValues(alpha: 0.85),
            ],
          ),
        ),
        child: Text(
          initial,
          style: GoogleFonts.rajdhani(
            color: Colors.white,
            fontSize: size * 0.48,
            fontWeight: FontWeight.w700,
            height: 1.0,
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: AppColors.surfaceElevated,
      child: Icon(
        Icons.person_rounded,
        color: AppColors.textPrimary,
        size: size * 0.54,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final currentUser = AuthService.instance.currentUser;
        final isSelf = overrideAvatar == null ||
            (authorUid != null &&
                currentUser != null &&
                authorUid == currentUser.uid);

        String resolvedAvatar;
        String resolvedName;
        bool isGuest = false;

        if (isSelf) {
          if (prefs.avatarBase64.isNotEmpty) {
            resolvedAvatar = prefs.avatarBase64;
          } else if (prefs.avatarPreset.isNotEmpty) {
            resolvedAvatar = 'preset:${prefs.avatarPreset}';
          } else {
            resolvedAvatar = overrideAvatar ?? '';
          }

          final userDisplay = (currentUser?.displayName ?? '').trim();
          final userEmail = (currentUser?.email ?? '').trim();
          if (userDisplay.isNotEmpty) {
            resolvedName = userDisplay;
          } else if (prefs.username.trim().isNotEmpty) {
            resolvedName = prefs.username.trim();
          } else if (userEmail.contains('@')) {
            resolvedName = userEmail.split('@').first;
          } else {
            resolvedName = overrideName ?? '';
            isGuest = currentUser == null && (overrideName == null || overrideName!.isEmpty);
          }
        } else {
          resolvedAvatar = overrideAvatar ?? '';
          resolvedName = overrideName ?? '';
        }

        final avatarWidget = Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: borderColor.withValues(alpha: 0.78),
              width: borderWidth,
            ),
          ),
          child: ClipOval(
            child: _buildInner(
              avatarValue: resolvedAvatar,
              displayName: resolvedName,
              isGuest: isGuest,
            ),
          ),
        );

        if (onTap == null) return avatarWidget;

        return Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: avatarWidget,
          ),
        );
      },
    );
  }
}
