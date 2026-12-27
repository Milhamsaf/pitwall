import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_strings.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/firestore_service.dart';
import '../../services/user_preferences_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController(text: 'Alex Pratama');
  final _emailController = TextEditingController(text: 'alex@example.com');
  String _selectedF1Driver = 'Max Verstappen • VER';
  String _selectedMotoRider = 'Francesco Bagnaia • BAG';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = AuthService.instance.currentUser;
    if (!FirebaseBootstrap.isInitialized || user == null) return;

    _nameController.text = user.displayName ?? _nameController.text;
    _emailController.text = user.email ?? _emailController.text;

    try {
      final profile = await FirestoreService.instance.getUserProfile(user.uid);
      if (!mounted || profile == null) return;
      setState(() {
        if (profile.name.isNotEmpty) _nameController.text = profile.name;
        if (profile.email.isNotEmpty) _emailController.text = profile.email;
        if (_f1Drivers.contains(profile.favoriteF1Driver)) {
          _selectedF1Driver = profile.favoriteF1Driver;
        }
        if (_motoRiders.contains(profile.favoriteMotoRider)) {
          _selectedMotoRider = profile.favoriteMotoRider;
        }
      });
    } catch (_) {
      // Tetap gunakan nilai default jika gagal memuat profil
    }
  }

  Future<void> _handleSave() async {
    final user = AuthService.instance.currentUser;
    if (!FirebaseBootstrap.isInitialized || user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated (demo).'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
      return;
    }

    final trimmedName = _nameController.text.trim();
    if (trimmedName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Name cannot be empty.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await user.updateDisplayName(trimmedName);
      await FirestoreService.instance.updateUserProfile(
        uid: user.uid,
        name: trimmedName,
        favoriteF1Driver: _selectedF1Driver,
        favoriteMotoRider: _selectedMotoRider,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update profile.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  final List<String> _f1Drivers = const [
    'Max Verstappen • VER',
    'Charles Leclerc • LEC',
    'Lando Norris • NOR',
    'Oscar Piastri • PIA',
    'Lewis Hamilton • HAM',
  ];

  final List<String> _motoRiders = const [
    'Francesco Bagnaia • BAG',
    'Marc Márquez • MAR',
    'Jorge Martín • JMA',
    'Pedro Acosta • ACO',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final strings = AppStrings.of(UserPreferencesService.instance.current.language);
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
                  constraints: const BoxConstraints(maxWidth: 440),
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

            // Form Body
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Avatar Editor
                          Center(
                            child: Column(
                              children: [
                                Stack(
                                  children: [
                                    Container(
                                      width: 88,
                                      height: 88,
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
                                          size: 44,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: AppColors.surfaceHighest,
                                          border: Border.all(
                                            color: AppColors.background,
                                            width: 2,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt_outlined,
                                          color: AppColors.textPrimary,
                                          size: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Change Photo',
                                  style: AppTextStyles.bodySm(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 26),

                          _buildInput(
                            label: 'Full Name',
                            controller: _nameController,
                            icon: Icons.person_outline_rounded,
                          ),
                          const SizedBox(height: 16),
                          _buildInput(
                            label: 'Email Address',
                            controller: _emailController,
                            icon: Icons.mail_outline_rounded,
                            readOnly: true,
                          ),
                          const SizedBox(height: 16),
                          _buildDropdown(
                            label: 'Favorite F1 Driver',
                            value: _selectedF1Driver,
                            items: _f1Drivers,
                            dotColor: AppColors.f1Red,
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedF1Driver = val);
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          _buildDropdown(
                            label: 'Favorite MotoGP Rider',
                            value: _selectedMotoRider,
                            items: _motoRiders,
                            dotColor: AppColors.motoGpOrange,
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedMotoRider = val);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Save Pill Button
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.f1Red.withValues(alpha: 0.35),
                          blurRadius: 18,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.f1Red,
                        foregroundColor: AppColors.onF1Red,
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
                              'Save Changes',
                              style: AppTextStyles.labelMd(
                                color: AppColors.onF1Red,
                                fontWeight: FontWeight.w700,
                              ).copyWith(fontSize: 15),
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

  Widget _buildInput({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSm(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ).copyWith(fontSize: 12),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          readOnly: readOnly,
          style: AppTextStyles.bodyMd(
            color: readOnly ? AppColors.textSecondary : AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(
              icon,
              color: readOnly ? AppColors.textMuted : AppColors.textSecondary,
              size: 20,
            ),
            suffixIcon: readOnly
                ? const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.textMuted,
                    size: 18,
                  )
                : null,
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: readOnly ? AppColors.border : AppColors.f1Red,
                width: readOnly ? 1 : 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required Color dotColor,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSm(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ).copyWith(fontSize: 12),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: value,
                    isExpanded: true,
                    dropdownColor: AppColors.surfaceElevated,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondary,
                    ),
                    style: AppTextStyles.bodyMd(color: AppColors.textPrimary),
                    items: items
                        .map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text(
                              e,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: onChanged,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
