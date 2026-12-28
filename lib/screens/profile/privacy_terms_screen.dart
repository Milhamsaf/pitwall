import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_strings.dart';
import '../../services/user_preferences_service.dart';

/// Halaman lengkap Privacy Policy & Terms of Use dengan Segmented Tab (ID / EN).
class PrivacyTermsScreen extends StatefulWidget {
  /// 0 = Privacy Policy, 1 = Terms of Use
  final int initialTab;

  const PrivacyTermsScreen({
    super.key,
    this.initialTab = 0,
  });

  @override
  State<PrivacyTermsScreen> createState() => _PrivacyTermsScreenState();
}

class _PrivacyTermsScreenState extends State<PrivacyTermsScreen> {
  late int _activeTab;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab.clamp(0, 1);
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);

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
                              color: palette.surfaceElevated,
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
                                    size: 19,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    strings.privacyAndTerms.toUpperCase(),
                                    style: GoogleFonts.rajdhani(
                                      color: palette.textPrimary,
                                      fontSize: 21,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                      height: 1.0,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    strings.legalLastUpdated,
                                    style: AppTextStyles.bodySm(
                                      color: palette.textSecondary,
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

                // Segmented Tab Selector
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppTheme.maxContentWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: palette.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _LegalSegmentButton(
                                label: strings.privacyPolicyTab,
                                active: _activeTab == 0,
                                accent: AppColors.f1Red,
                                onTap: () => setState(() => _activeTab = 0),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: _LegalSegmentButton(
                                label: strings.termsOfUseTab,
                                active: _activeTab == 1,
                                accent: AppColors.motoGpOrange,
                                onTap: () => setState(() => _activeTab = 1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppTheme.maxContentWidth,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                          child: _activeTab == 0
                              ? _buildPrivacyContent(palette, isId)
                              : _buildTermsContent(palette, isId),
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
  }

  Widget _buildPrivacyContent(PitWallPalette palette, bool isId) {
    return Column(
      children: [
        _NumberedLegalCard(
          number: '01',
          accentColor: AppColors.f1Red,
          title: isId ? 'Informasi yang Dikumpulkan' : 'Information We Collect',
          body: isId
              ? 'Saat Anda mendaftar dan menggunakan PitWall, kami menyimpan data akun yang Anda berikan melalui Firebase Authentication & Cloud Firestore: alamat email, username, nama tampilan, bio singkat, foto/avatar profil, pilihan My Garage, serta postingan dan komentar yang Anda kirimkan di Paddock Community.'
              : 'When you sign up and use PitWall, we store account data you provide via Firebase Authentication & Cloud Firestore: email address, username, display name, short bio, profile photo/avatar, My Garage favorites, as well as posts and comments you publish in Paddock Community.',
        ),
        const SizedBox(height: 12),
        _NumberedLegalCard(
          number: '02',
          accentColor: AppColors.motoGpOrange,
          title: isId
              ? 'Penyimpanan Lokal di Perangkat'
              : 'On-Device Local Storage',
          body: isId
              ? 'PitWall menyimpan preferensi aplikasi seperti pilihan bahasa (Indonesia/Inggris), tampilan tema (Midnight Navy / AMOLED / Light Paddock), zona waktu, satuan kecepatan, status onboarding, serta cache foto profil secara lokal di perangkat agar aplikasi tetap cepat dan dapat digunakan secara offline-first.'
              : 'PitWall stores app preferences such as language (Indonesian/English), appearance theme (Midnight Navy / AMOLED / Light Paddock), timezone, speed units, onboarding status, and cached profile avatar locally on your device so the app stays fast and offline-first.',
        ),
        const SizedBox(height: 12),
        _NumberedLegalCard(
          number: '03',
          accentColor: const Color(0xFF38BDF8),
          title: isId ? 'Layanan Pihak Ketiga' : 'Third-Party Services',
          body: isId
              ? 'PitWall menggunakan Google Firebase (Authentication & Firestore) untuk pengelolaan akun dan komunitas, serta mengakses API data motorsport publik seperti Jolpica F1, OpenF1, Wikimedia, Motorsport RSS, dan YouTube. Tautan keluar menuju YouTube, Instagram, X, maupun platform siaran resmi tunduk pada kebijakan privasi masing-masing penyedia.'
              : 'PitWall uses Google Firebase (Authentication & Firestore) for accounts and community features, and fetches public motorsport data from Jolpica F1, OpenF1, Wikimedia, Motorsport RSS, and YouTube. External links to YouTube, Instagram, X, and official streaming services are governed by their respective privacy policies.',
        ),
        const SizedBox(height: 12),
        _NumberedLegalCard(
          number: '04',
          accentColor: AppColors.success,
          title: isId ? 'Kontrol & Hak Pengguna' : 'Your Controls & Rights',
          body: isId
              ? 'Anda memiliki kendali penuh atas data Anda. Anda dapat memperbarui nama, username, bio, atau foto profil kapan saja melalui Edit Profil, menghapus postingan komunitas milik Anda sendiri, keluar (Sign Out), atau menghapus akun beserta seluruh data profil secara permanen melalui menu Hapus Akun di halaman Profil.'
              : 'You remain in full control of your data. You can update your name, username, bio, or profile photo at any time in Edit Profile, delete your own community posts, sign out, or permanently delete your account and stored profile data via Delete Account in Profile.',
        ),
      ],
    );
  }

  Widget _buildTermsContent(PitWallPalette palette, bool isId) {
    return Column(
      children: [
        // Highlighted Official Disclaimer Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.f1Red.withValues(alpha: 0.55),
              width: 1.3,
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.f1Red.withValues(alpha: 0.18),
                palette.surface,
                AppColors.motoGpOrange.withValues(alpha: 0.14),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.metallicGold,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isId ? 'DISCLAIMER RESMI' : 'OFFICIAL DISCLAIMER',
                      style: AppTextStyles.labelSm(
                        color: AppColors.metallicGold,
                        fontWeight: FontWeight.w700,
                      ).copyWith(letterSpacing: 0.8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                isId
                    ? 'PitWall adalah aplikasi pendamping penggemar independen (unofficial fan app) dan TIDAK berafiliasi, disponsori, maupun disahkan oleh Formula One Group, FIA, MotoGP, ataupun Dorna Sports. Seluruh logo, nama tim, nama sirkuit, dan merek dagang yang ditampilkan adalah milik pemegang hak cipta masing-masing.'
                    : 'PitWall is an independent unofficial fan companion app and is NOT affiliated with, sponsored by, or endorsed by Formula One Group, FIA, MotoGP, or Dorna Sports. All logos, team names, circuit names, and trademarks belong strictly to their respective copyright holders.',
                style: AppTextStyles.bodySm(
                  color: palette.textPrimary,
                ).copyWith(height: 1.52, fontSize: 12.8),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _NumberedLegalCard(
          number: '01',
          accentColor: AppColors.motoGpOrange,
          title: isId
              ? 'Etika Paddock Community'
              : 'Paddock Community Guidelines',
          body: isId
              ? 'Pengguna wajib menjaga sportivitas dan saling menghormati di Paddock Community. Dilarang memposting spam, ujaran kebencian, pelecehan, konten pornografi/kekerasan, atau materi ilegal. Kami berhak melakukan moderasi dan menghapus konten yang melanggar demi menjaga ruang diskusi motorsport yang sehat.'
              : 'Users must uphold sportsmanship and mutual respect in Paddock Community. Spam, hate speech, harassment, explicit/violent material, and illegal content are strictly prohibited. We reserve the right to moderate and remove violating content to keep the community welcoming.',
        ),
        const SizedBox(height: 12),
        _NumberedLegalCard(
          number: '02',
          accentColor: AppColors.f1Red,
          title: isId
              ? 'Akurasi Data & Tautan Eksternal'
              : 'Data Accuracy & External Links',
          body: isId
              ? 'Seluruh statistik balapan, klasemen, jadwal sesi, dan data telemetri disajikan untuk keperluan informasi penggemar dan dapat berubah sewaktu-waktu mengikuti penalti resmi maupun pembaruan penyedia API publik. PitWall tidak bertanggung jawab atas konten pada situs atau aplikasi pihak ketiga yang dibuka melalui tautan eksternal.'
              : 'All race statistics, standings, session schedules, and telemetry are provided for informational purposes and may change following official steward decisions or public API updates. PitWall is not responsible for third-party content opened via external links.',
        ),
        const SizedBox(height: 12),
        _NumberedLegalCard(
          number: '03',
          accentColor: AppColors.metallicGold,
          title: isId ? 'Perubahan Ketentuan' : 'Changes to These Terms',
          body: isId
              ? 'Kami dapat memperbarui Kebijakan Privasi dan Ketentuan Layanan ini sewaktu-waktu seiring penambahan fitur baru di PitWall. Tanggal pembaruan terbaru akan selalu ditampilkan di bagian atas halaman ini.'
              : 'We may update this Privacy Policy and Terms of Use periodically as new features are introduced in PitWall. The latest revision date will always be displayed at the top of this page.',
        ),
      ],
    );
  }
}

class _LegalSegmentButton extends StatelessWidget {
  final String label;
  final bool active;
  final Color accent;
  final VoidCallback onTap;

  const _LegalSegmentButton({
    required this.label,
    required this.active,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
        decoration: BoxDecoration(
          color: active ? accent : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.labelSm(
            color: active ? Colors.white : palette.textSecondary,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _NumberedLegalCard extends StatelessWidget {
  final String number;
  final Color accentColor;
  final String title;
  final String body;

  const _NumberedLegalCard({
    required this.number,
    required this.accentColor,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Container(
      width: double.infinity,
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  number,
                  style: AppTextStyles.telemetrySm(
                    color: accentColor,
                  ).copyWith(fontSize: 10, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.titleMd(
                    color: palette.textPrimary,
                  ).copyWith(fontSize: 15.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: AppTextStyles.bodySm(
              color: palette.textSecondary,
            ).copyWith(height: 1.52, fontSize: 12.8),
          ),
        ],
      ),
    );
  }
}
