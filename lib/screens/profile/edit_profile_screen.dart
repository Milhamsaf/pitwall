import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_strings.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/firestore_service.dart';
import '../../services/user_preferences_service.dart';
import '../../widgets/profile_cover_banner.dart';
import 'change_password_screen.dart';

class MotorsportAvatarPreset {
  final String id;
  final String label;
  final IconData icon;
  final Color color;

  const MotorsportAvatarPreset({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });
}

const List<MotorsportAvatarPreset> kMotorsportAvatarPresets = [
  MotorsportAvatarPreset(
    id: 'helmet_red',
    label: 'F1 Red',
    icon: Icons.sports_motorsports_rounded,
    color: AppColors.f1Red,
  ),
  MotorsportAvatarPreset(
    id: 'helmet_orange',
    label: 'MotoGP',
    icon: Icons.two_wheeler_rounded,
    color: AppColors.motoGpOrange,
  ),
  MotorsportAvatarPreset(
    id: 'helmet_gold',
    label: 'Champion',
    icon: Icons.emoji_events_rounded,
    color: AppColors.metallicGold,
  ),
  MotorsportAvatarPreset(
    id: 'helmet_blue',
    label: 'Paddock',
    icon: Icons.speed_rounded,
    color: AppColors.primary,
  ),
  MotorsportAvatarPreset(
    id: 'flag',
    label: 'Chequered',
    icon: Icons.flag_rounded,
    color: AppColors.success,
  ),
];

/// Widget avatar profil reusable (foto galeri base64 / preset motorsport / inisial nama).
class UserProfileAvatar extends StatelessWidget {
  final String name;
  final String avatarBase64;
  final String avatarPreset;
  final double size;

  const UserProfileAvatar({
    super.key,
    required this.name,
    required this.avatarBase64,
    required this.avatarPreset,
    this.size = 78,
  });

  String _initials() {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'PW';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    Widget inner;

    if (avatarBase64.isNotEmpty) {
      try {
        final bytes = base64Decode(avatarBase64);
        inner = Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildInitialsOrPreset(),
        );
      } catch (_) {
        inner = _buildInitialsOrPreset();
      }
    } else {
      inner = _buildInitialsOrPreset();
    }

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.f1Red, AppColors.motoGpOrange],
        ),
      ),
      child: ClipOval(
        child: Container(
          color: AppColors.surfaceElevated,
          child: inner,
        ),
      ),
    );
  }

  Widget _buildInitialsOrPreset() {
    if (avatarPreset.isNotEmpty) {
      final preset = kMotorsportAvatarPresets.firstWhere(
        (p) => p.id == avatarPreset,
        orElse: () => kMotorsportAvatarPresets.first,
      );
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              preset.color.withValues(alpha: 0.35),
              AppColors.surfaceElevated,
            ],
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          preset.icon,
          color: preset.color,
          size: size * 0.44,
        ),
      );
    }

    return Center(
      child: Text(
        _initials(),
        style: GoogleFonts.rajdhani(
          color: AppColors.textPrimary,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          height: 1.0,
        ),
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _usernameController = TextEditingController();
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final _picker = ImagePicker();

  String _favoriteSeries = 'Formula 1';
  String _avatarBase64 = '';
  String _avatarPreset = '';
  String _coverBase64 = '';
  String _coverPreset = 'dual_grid';
  String _originalUsername = '';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    await UserPreferencesService.instance.loadLocal();
    final prefs = UserPreferencesService.instance.current;
    final user = AuthService.instance.currentUser;

    _usernameController.text = prefs.username;
    _originalUsername = prefs.username.trim().toLowerCase();
    _bioController.text = prefs.bio;
    _favoriteSeries = prefs.defaultSeries;
    _avatarBase64 = prefs.avatarBase64;
    _avatarPreset = prefs.avatarPreset;
    _coverBase64 = prefs.coverBase64;
    _coverPreset =
        prefs.coverPreset.isNotEmpty ? prefs.coverPreset : 'dual_grid';
    _nameController.text = prefs.displayName.isNotEmpty
        ? prefs.displayName
        : (user?.displayName ?? 'PitWall Fan');

    if (FirebaseBootstrap.isInitialized && user != null) {
      try {
        final profile = await FirestoreService.instance.getUserProfile(user.uid);
        if (!mounted) return;
        setState(() {
          if (profile != null && profile.name.isNotEmpty) {
            _nameController.text = profile.name;
          }
        });
      } catch (_) {}
    } else if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickPhotoFromGallery() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 300,
        maxHeight: 300,
        imageQuality: 65,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (bytes.length > 160 * 1024) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Ukuran foto profil terlalu besar (maks 160KB). Pilih foto lain.',
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      final b64 = base64Encode(bytes);
      if (!mounted) return;
      setState(() {
        _avatarBase64 = b64;
        _avatarPreset = '';
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengambil foto dari galeri.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _pickCoverFromGallery() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 720,
        maxHeight: 420,
        imageQuality: 60,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (bytes.length > 300 * 1024) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Ukuran foto latar terlalu besar (maks 300KB). Pilih foto lain.',
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      final b64 = base64Encode(bytes);
      if (!mounted) return;
      setState(() {
        _coverBase64 = b64;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengambil foto latar dari galeri.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showCoverOptionsSheet() {
    final palette = PitWallPalette.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final p = PitWallPalette.of(ctx);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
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
                  'Ganti Latar Belakang Profil',
                  style: AppTextStyles.headlineSm(color: p.textPrimary),
                ),
                const SizedBox(height: 12),
                Material(
                  color: p.surfaceLow,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: p.border),
                  ),
                  child: ListTile(
                    onTap: () {
                      Navigator.of(ctx).pop();
                      _pickCoverFromGallery();
                    },
                    leading: const Icon(
                      Icons.wallpaper_rounded,
                      color: AppColors.f1Red,
                    ),
                    title: Text(
                      'Upload Foto Latar dari Galeri',
                      style: AppTextStyles.titleSm(color: p.textPrimary),
                    ),
                    subtitle: Text(
                      'Tersimpan otomatis ke profil & Firestore Anda',
                      style: AppTextStyles.bodySm(color: p.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'ATAU PILIH PRESET LATAR MOTORSPORT',
                  style: AppTextStyles.labelSm(
                    color: p.textSecondary,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: 10),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: kMotorsportCoverPresets.map((preset) {
                    final selected =
                        _coverBase64.isEmpty && _coverPreset == preset.id;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _coverBase64 = '';
                          _coverPreset = preset.id;
                        });
                        Navigator.of(ctx).pop();
                      },
                      child: Container(
                        width: 112,
                        height: 62,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected ? preset.primaryColor : p.border,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ProfileCoverBanner(
                              coverBase64: '',
                              coverPreset: preset.id,
                              borderRadius: 11,
                            ),
                            Align(
                              alignment: Alignment.bottomLeft,
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: Text(
                                  preset.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.labelSm(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ).copyWith(fontSize: 9.5),
                                ),
                              ),
                            ),
                            if (selected)
                              const Positioned(
                                top: 5,
                                right: 5,
                                child: Icon(
                                  Icons.check_circle_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAvatarOptionsSheet() {
    final palette = PitWallPalette.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final p = PitWallPalette.of(ctx);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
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
                  'Ubah Foto Profil',
                  style: AppTextStyles.headlineSm(color: p.textPrimary),
                ),
                const SizedBox(height: 12),
                Material(
                  color: p.surfaceLow,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: p.border),
                  ),
                  child: ListTile(
                    onTap: () {
                      Navigator.of(ctx).pop();
                      _pickPhotoFromGallery();
                    },
                    leading: const Icon(
                      Icons.photo_library_outlined,
                      color: AppColors.primary,
                    ),
                    title: Text(
                      'Pilih Foto dari Galeri',
                      style: AppTextStyles.titleSm(color: p.textPrimary),
                    ),
                    subtitle: Text(
                      'Tersimpan otomatis di perangkat & profil Anda',
                      style: AppTextStyles.bodySm(color: p.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'ATAU PILIH AVATAR MOTORSPORT',
                  style: AppTextStyles.labelSm(
                    color: p.textSecondary,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: 10),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: kMotorsportAvatarPresets.map((preset) {
                    final selected =
                        _avatarBase64.isEmpty && _avatarPreset == preset.id;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _avatarBase64 = '';
                          _avatarPreset = preset.id;
                        });
                        Navigator.of(ctx).pop();
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: preset.color.withValues(alpha: 0.18),
                              border: Border.all(
                                color: selected ? preset.color : p.border,
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: Icon(
                              preset.icon,
                              color: preset.color,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            preset.label,
                            style: AppTextStyles.labelSm(
                              color: p.textSecondary,
                            ).copyWith(fontSize: 10),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                if (_avatarBase64.isNotEmpty || _avatarPreset.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        setState(() {
                          _avatarBase64 = '';
                          _avatarPreset = '';
                        });
                        Navigator.of(ctx).pop();
                      },
                      child: const Text(
                        'Kembali ke Inisial Nama',
                        style: TextStyle(color: AppColors.error),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleSave() async {
    FocusScope.of(context).unfocus();
    final trimmedName = _nameController.text.trim();
    final trimmedUsername = _usernameController.text.trim().toLowerCase();
    final trimmedBio = _bioController.text.trim();

    if (trimmedName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Display Name tidak boleh kosong.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (trimmedUsername.isNotEmpty &&
        !AuthService.isValidUsername(trimmedUsername)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Username harus 3–20 karakter (huruf kecil, angka, atau underscore).',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final user = AuthService.instance.currentUser;
      final uid = user?.uid;

      if (FirebaseBootstrap.isInitialized && user != null) {
        final db = FirebaseFirestore.instance;
        // Jika username baru diubah, cek ketersediaan & perbarui mapping usernames/{username}
        if (trimmedUsername.isNotEmpty &&
            trimmedUsername != _originalUsername) {
          final doc =
              await db.collection('usernames').doc(trimmedUsername).get();
          if (doc.exists && doc.data()?['uid'] != user.uid) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Username "@$trimmedUsername" sudah dipakai.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
            return;
          }
          await db.collection('usernames').doc(trimmedUsername).set({
            'email': user.email ?? '',
            'uid': user.uid,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }

        await user.updateDisplayName(trimmedName);
        await FirestoreService.instance.updateUserProfile(
          uid: user.uid,
          name: trimmedName,
        );
      }

      await UserPreferencesService.instance.update(
        uid: uid,
        displayName: trimmedName,
        username: trimmedUsername,
        bio: trimmedBio,
        defaultSeries: _favoriteSeries,
        avatarBase64: _avatarBase64,
        avatarPreset: _avatarPreset,
        coverBase64: _coverBase64,
        coverPreset: _coverPreset,
        syncToCloud: false,
      );

      if (uid != null && uid.isNotEmpty) {
        await UserPreferencesService.instance.syncProfileToFirestore(uid);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil disimpan & disinkronkan.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    } on ProfileSyncException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } on FirebaseException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal sinkronisasi Firestore: ${e.message ?? e.code} [${e.code}]',
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memperbarui profil: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final strings =
        AppStrings.of(UserPreferencesService.instance.current.language);
    final isF1 = _favoriteSeries == 'Formula 1';

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Column(
          children: [
            // Sticky Header
            Container(
              decoration: BoxDecoration(
                color: palette.background.withValues(alpha: 0.96),
                border: Border(
                  bottom: BorderSide(
                    color: palette.border.withValues(alpha: 0.6),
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
                            strings.editProfileHeader,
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
                        const SizedBox(width: 36),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Scrollable Form Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppTheme.maxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. Avatar & Cover Banner Card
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
                                    coverBase64: _coverBase64,
                                    coverPreset: _coverPreset,
                                    borderRadius: 19,
                                  ),
                                ),
                                Positioned(
                                  top: 12,
                                  right: 12,
                                  child: Material(
                                    color: AppColors.background
                                        .withValues(alpha: 0.78),
                                    borderRadius: BorderRadius.circular(999),
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: _showCoverOptionsSheet,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5.5,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.22),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.wallpaper_rounded,
                                              size: 13,
                                              color: Colors.white,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              'Ganti Latar',
                                              style: AppTextStyles.labelSm(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                              ).copyWith(fontSize: 10),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    28,
                                    20,
                                    18,
                                  ),
                                  child: Center(
                                    child: Column(
                                      children: [
                                        GestureDetector(
                                          onTap: _showAvatarOptionsSheet,
                                          child: Stack(
                                            children: [
                                              UserProfileAvatar(
                                                name: _nameController
                                                        .text.isNotEmpty
                                                    ? _nameController.text
                                                    : 'PitWall',
                                                avatarBase64: _avatarBase64,
                                                avatarPreset: _avatarPreset,
                                                size: 96,
                                              ),
                                              Positioned(
                                                right: 0,
                                                bottom: 0,
                                                child: Container(
                                                  width: 32,
                                                  height: 32,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: AppColors.f1Red,
                                                    border: Border.all(
                                                      color: palette.surface,
                                                      width: 2.5,
                                                    ),
                                                  ),
                                                  child: const Icon(
                                                    Icons.camera_alt_rounded,
                                                    color: Colors.white,
                                                    size: 15,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        TextButton(
                                          onPressed: _showAvatarOptionsSheet,
                                          child: Text(
                                            'Ganti Foto / Pilih Avatar Motorsport',
                                            style: AppTextStyles.labelMd(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // 2. Identity & Bio Card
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
                              _EditField(
                                controller: _usernameController,
                                label: 'Username',
                                hint: 'mis. alex_paddock',
                                icon: Icons.alternate_email_rounded,
                                palette: palette,
                              ),
                              const SizedBox(height: 14),
                              _EditField(
                                controller: _nameController,
                                label: 'Display Name',
                                hint: 'Nama tampilan Anda',
                                icon: Icons.person_outline_rounded,
                                palette: palette,
                                onChanged: (_) => setState(() {}),
                              ),
                              const SizedBox(height: 14),
                              _EditField(
                                controller: _bioController,
                                label: 'Bio Singkat',
                                hint: 'Tulis tim, sirkuit, atau catatan singkat...',
                                icon: Icons.short_text_rounded,
                                maxLines: 3,
                                palette: palette,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Favorite Series',
                                style: AppTextStyles.labelSm(
                                  color: palette.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: _SeriesPill(
                                      label: 'Formula 1',
                                      accent: AppColors.f1Red,
                                      selected: isF1,
                                      onTap: () => setState(
                                        () => _favoriteSeries = 'Formula 1',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _SeriesPill(
                                      label: 'MotoGP',
                                      accent: AppColors.motoGpOrange,
                                      selected: !isF1,
                                      onTap: () => setState(
                                        () => _favoriteSeries = 'MotoGP',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // 3. Security Action Card (Ganti Password)
                        Material(
                          color: palette.surface,
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(color: palette.border),
                          ),
                          child: ListTile(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const ChangePasswordScreen(),
                                ),
                              );
                            },
                            leading: Icon(
                              Icons.lock_reset_rounded,
                              color: palette.textPrimary,
                            ),
                            title: Text(
                              'Ganti Password',
                              style: AppTextStyles.titleSm(
                                color: palette.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              'Perbarui kata sandi akun Firebase Auth Anda',
                              style: AppTextStyles.bodySm(
                                color: palette.textSecondary,
                              ),
                            ),
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              color: palette.textMuted,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // 4. Primary Save Button
                        SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _handleSave,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.f1Red,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            child: _isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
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
                                    ).copyWith(fontSize: 14.5),
                                  ),
                          ),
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
  }
}

class _EditField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final int maxLines;
  final PitWallPalette palette;
  final ValueChanged<String>? onChanged;

  const _EditField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    required this.palette,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSm(
            color: palette.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          onChanged: onChanged,
          style: AppTextStyles.bodyMd(color: palette.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.bodySm(color: palette.textMuted),
            prefixIcon: Icon(icon, color: palette.textSecondary, size: 19),
            filled: true,
            fillColor: palette.surfaceLow,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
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
              borderSide: const BorderSide(color: AppColors.f1Red, width: 1.4),
            ),
          ),
        ),
      ],
    );
  }
}

class _SeriesPill extends StatelessWidget {
  final String label;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  const _SeriesPill({
    required this.label,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? accent.withValues(alpha: 0.2) : AppColors.surfaceLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(
          color: selected ? accent : AppColors.border,
          width: selected ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.labelMd(
                color: selected ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
