import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_strings.dart';
import '../../services/user_preferences_service.dart';

class _FaqItem {
  final String category; // 'Account' | 'Features' | 'Community'
  final String questionId;
  final String answerId;
  final String questionEn;
  final String answerEn;

  const _FaqItem({
    required this.category,
    required this.questionId,
    required this.answerId,
    required this.questionEn,
    required this.answerEn,
  });
}

/// Halaman Bantuan & FAQ interaktif (Search + Category Filter + Accordion + Contact Card).
class HelpFaqScreen extends StatefulWidget {
  const HelpFaqScreen({super.key});

  @override
  State<HelpFaqScreen> createState() => _HelpFaqScreenState();
}

class _HelpFaqScreenState extends State<HelpFaqScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _selectedCategory = 'All'; // 'All' | 'Account' | 'Features' | 'Community'

  static const String _appVersion = 'PitWall v1.2.5';
  static const String _supportEmailUri =
      'mailto:pitwall.support@example.com?subject=PitWall%20Feedback%20v1.2.5';

  static const List<_FaqItem> _faqItems = [
    _FaqItem(
      category: 'Account',
      questionId:
          'Bagaimana cara masuk menggunakan Username atau mode Tamu (Guest)?',
      answerId:
          'Di halaman Sign In, Anda dapat memasukkan Email maupun Username (tanpa perlu @) beserta kata sandi Anda. Jika ingin menjelajah aplikasi tanpa membuat akun terlebih dahulu, tekan tombol "Lanjut sebagai Tamu" di bagian bawah halaman Login.',
      questionEn: 'How do I sign in using a Username or Guest Mode?',
      answerEn:
          'On the Sign In screen, you can enter either your Email or Username along with your password. If you want to explore the app right away without signing up, tap "Continue as Guest" at the bottom of the Login screen.',
    ),
    _FaqItem(
      category: 'Features',
      questionId:
          'Apakah PitWall bisa digunakan tanpa internet (offline-first)?',
      answerId:
          'Ya! Katalog 46 sirkuit F1 & MotoGP 2026, logo tim lokal, profil 44 pembalap aktif, Hall of Legends, serta jadwal musim 2026 tersimpan secara offline-first di perangkat. Koneksi internet hanya dibutuhkan untuk telemetri live OpenF1, pembaruan Jolpica, berita RSS, YouTube Highlights, dan sinkronisasi Paddock Community.',
      questionEn: 'Can PitWall be used without internet (offline-first)?',
      answerEn:
          'Yes! All 46 F1 & MotoGP 2026 circuits, local team logos, 44 active driver profiles, Hall of Legends, and the 2026 schedule work offline-first. An internet connection is only needed for live OpenF1 telemetry, Jolpica updates, RSS news, YouTube Highlights, and Paddock Community sync.',
    ),
    _FaqItem(
      category: 'Account',
      questionId:
          'Bagaimana cara mengatur pembalap/tim favorit di My Garage & mengganti foto profil?',
      answerId:
          'Buka halaman Profil lewat ikon avatar di pojok kanan atas. Di bagian My Garage, ketuk slot Favorite F1 Driver, F1 Team, MotoGP Rider, atau MotoGP Team untuk memilih favorit Anda. Untuk mengganti foto profil atau memilih avatar preset motorsport, tekan tombol "Edit Profil".',
      questionEn:
          'How do I customize My Garage favorites and change my profile photo?',
      answerEn:
          'Open Profile via the avatar button at the top-right corner. Under My Garage, tap any F1/MotoGP driver or team slot to pick your favorites. Tap "Edit Profile" to upload a photo from your gallery or pick a motorsport preset avatar.',
    ),
    _FaqItem(
      category: 'Features',
      questionId:
          'Dari mana sumber data klasemen, hasil balap, dan telemetri 2026?',
      answerId:
          'Data Formula 1 ditarik dari Jolpica F1 API (klasemen & hasil balapan) serta OpenF1 API (cuaca trek, timing, dan Race Control). Data MotoGP 2026 menggunakan katalog resmi musim 2026 yang terkurasi, sedangkan berita dan cuplikan video berasal dari Motorsport RSS dan channel YouTube resmi F1 & MotoGP.',
      questionEn:
          'Where do the 2026 standings, race results, and telemetry data come from?',
      answerEn:
          'Formula 1 data is sourced from the Jolpica F1 API (standings & race results) and OpenF1 API (track weather, live timing, and Race Control). MotoGP 2026 uses our curated 2026 season dataset, while news and highlights come from Motorsport RSS and official F1 & MotoGP YouTube channels.',
    ),
    _FaqItem(
      category: 'Features',
      questionId:
          'Bagaimana cara membandingkan pembalap di fitur Head-to-Head?',
      answerId:
          'Masuk ke tab Hub (Series Hub), pilih Formula 1 atau MotoGP di pojok kanan atas, lalu ketuk kartu "Head-to-Head / Adu Statistik". Ketuk tombol Switch pada kartu kiri atau kanan untuk memilih pembalap berdasarkan tim, atau gunakan preset cepat seperti Top 2 Title Fight dan Teammate Battle.',
      questionEn: 'How do I compare drivers in the Head-to-Head feature?',
      answerEn:
          'Open the Hub tab (Series Hub), select Formula 1 or MotoGP at the top-right, then tap the "Head-to-Head" card. Tap Switch on either side to pick competitors grouped by team, or use 1-tap presets like Top 2 Title Fight and Teammate Battle.',
    ),
    _FaqItem(
      category: 'Community',
      questionId:
          'Bagaimana cara memposting, memberi like, dan menghapus unggahan di Paddock Community?',
      answerId:
          'Buka tab Komunitas di navigasi bawah. Pastikan Anda sudah masuk (Sign In), lalu ketuk kotak "Ada kabar apa di paddock hari ini?" untuk menulis teks, memilih tag seri (F1/MotoGP/Umum), dan melampirkan foto opsional. Untuk menghapus postingan milik Anda sendiri, ketuk ikon titik tiga (•••) di pojok kanan atas kartu postingan.',
      questionEn:
          'How do I post, like, and delete posts in Paddock Community?',
      answerEn:
          'Open the Community tab on the bottom navigation bar. Make sure you are signed in, then tap the composer bar to write a post, choose a series tag (F1/MotoGP/General), and optionally attach a photo. To delete your own post, tap the three-dot menu (•••) at the top-right of the post card.',
    ),
    _FaqItem(
      category: 'Features',
      questionId:
          'Kenapa link Official Highlights atau sosial media pembalap membuka aplikasi eksternal?',
      answerId:
          'Untuk menjaga kenyamanan pemutaran video HD, hak cipta siaran resmi, dan keamanan akun sosial media Anda, tautan ke YouTube, Instagram, X (Twitter), dan layanan streaming resmi (Vidio, SPOTV/Vision+, F1 TV, MotoGP VideoPass) dibuka langsung melalui aplikasi atau browser eksternal perangkat Anda.',
      questionEn:
          'Why do Official Highlights and driver social links open external apps?',
      answerEn:
          'To ensure smooth HD playback, respect official broadcast rights, and keep your social accounts secure, links to YouTube, Instagram, X (Twitter), and official streaming platforms (Vidio, SPOTV/Vision+, F1 TV, MotoGP VideoPass) open directly in your device’s native apps or browser.',
    ),
    _FaqItem(
      category: 'Account',
      questionId:
          'Bagaimana cara mengganti bahasa aplikasi antara Indonesia dan Inggris?',
      answerId:
          'Buka halaman Profil → bagian Pengaturan (Preferences) → ketuk baris "Bahasa / Language", lalu pilih Indonesia atau English. Seluruh label aplikasi akan berubah seketika secara real-time tanpa perlu memuat ulang aplikasi.',
      questionEn:
          'How do I switch the app language between Indonesian and English?',
      answerEn:
          'Go to Profile → Preferences → tap "Language / Bahasa", then choose English or Indonesia. All app labels update instantly in real-time without needing to restart.',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _sendFeedbackEmail(AppStrings strings) async {
    final uri = Uri.parse(_supportEmailUri);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        await _copyVersionInfo(strings);
      }
    } catch (_) {
      if (mounted) {
        await _copyVersionInfo(strings);
      }
    }
  }

  Future<void> _copyVersionInfo(AppStrings strings) async {
    await Clipboard.setData(
      const ClipboardData(
        text: '$_appVersion (pitwall.support@example.com)',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(strings.helpCopiedSnackbar),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);

    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final strings = AppStrings.of(prefs.language);
        final isId = strings.isId;
        final q = _query.trim().toLowerCase();

        final filtered = _faqItems.where((item) {
          if (_selectedCategory != 'All' &&
              item.category != _selectedCategory) {
            return false;
          }
          if (q.isEmpty) return true;
          final question = (isId ? item.questionId : item.questionEn).toLowerCase();
          final answer = (isId ? item.answerId : item.answerEn).toLowerCase();
          return question.contains(q) || answer.contains(q);
        }).toList();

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
                                    strings.helpAndFaq.toUpperCase(),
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
                                    '$_appVersion • Support Center',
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

                // Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppTheme.maxContentWidth,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Quick Search Bar
                              TextField(
                                controller: _searchController,
                                onChanged: (val) =>
                                    setState(() => _query = val),
                                style: AppTextStyles.bodyMd(
                                  color: palette.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  hintText: strings.helpSearchHint,
                                  hintStyle: AppTextStyles.bodySm(
                                    color: palette.textMuted,
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.search_rounded,
                                    color: AppColors.f1Red,
                                    size: 20,
                                  ),
                                  suffixIcon: _query.isNotEmpty
                                      ? IconButton(
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() => _query = '');
                                          },
                                          icon: Icon(
                                            Icons.close_rounded,
                                            color: palette.textSecondary,
                                            size: 18,
                                          ),
                                        )
                                      : null,
                                  filled: true,
                                  fillColor: palette.surface,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 11,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: palette.border,
                                    ),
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

                              // Category Filter Chips
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    _FaqFilterChip(
                                      label: strings.helpCatAll,
                                      selected: _selectedCategory == 'All',
                                      accent: palette.textPrimary,
                                      onTap: () => setState(
                                        () => _selectedCategory = 'All',
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _FaqFilterChip(
                                      label: strings.helpCatAccount,
                                      selected: _selectedCategory == 'Account',
                                      accent: AppColors.f1Red,
                                      onTap: () => setState(
                                        () => _selectedCategory = 'Account',
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _FaqFilterChip(
                                      label: strings.helpCatFeatures,
                                      selected: _selectedCategory == 'Features',
                                      accent: AppColors.motoGpOrange,
                                      onTap: () => setState(
                                        () => _selectedCategory = 'Features',
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _FaqFilterChip(
                                      label: strings.helpCatCommunity,
                                      selected:
                                          _selectedCategory == 'Community',
                                      accent: AppColors.metallicGold,
                                      onTap: () => setState(
                                        () => _selectedCategory = 'Community',
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 16),

                              // FAQ Accordion List
                              if (filtered.isEmpty)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: palette.surface,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: palette.border),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.help_outline_rounded,
                                        size: 36,
                                        color: palette.textMuted,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        strings.helpEmptySearch,
                                        style: AppTextStyles.bodyMd(
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                ...filtered.map((item) {
                                  final catColor = switch (item.category) {
                                    'Account' => AppColors.f1Red,
                                    'Features' => AppColors.motoGpOrange,
                                    _ => AppColors.metallicGold,
                                  };
                                  final catLabel = switch (item.category) {
                                    'Account' => strings.helpCatAccount,
                                    'Features' => strings.helpCatFeatures,
                                    _ => strings.helpCatCommunity,
                                  };

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: palette.surface,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: palette.border,
                                        ),
                                      ),
                                      child: Theme(
                                        data: Theme.of(context).copyWith(
                                          dividerColor: Colors.transparent,
                                        ),
                                        child: ExpansionTile(
                                          tilePadding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 15,
                                            vertical: 4,
                                          ),
                                          childrenPadding:
                                              const EdgeInsets.fromLTRB(
                                            15,
                                            0,
                                            15,
                                            15,
                                          ),
                                          iconColor: catColor,
                                          collapsedIconColor:
                                              palette.textSecondary,
                                          title: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 7,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: catColor.withValues(
                                                    alpha: 0.16,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    999,
                                                  ),
                                                ),
                                                child: Text(
                                                  catLabel.toUpperCase(),
                                                  style:
                                                      AppTextStyles.telemetrySm(
                                                    color: catColor,
                                                  ).copyWith(
                                                    fontSize: 8.5,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                isId
                                                    ? item.questionId
                                                    : item.questionEn,
                                                style: AppTextStyles.titleSm(
                                                  color: palette.textPrimary,
                                                ).copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  height: 1.3,
                                                ),
                                              ),
                                            ],
                                          ),
                                          children: [
                                            Align(
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                isId
                                                    ? item.answerId
                                                    : item.answerEn,
                                                style: AppTextStyles.bodySm(
                                                  color: palette.textSecondary,
                                                ).copyWith(
                                                  height: 1.5,
                                                  fontSize: 12.8,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }),

                              const SizedBox(height: 12),

                              // Bottom "Still need help?" Contact Card
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: palette.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.f1Red.withValues(
                                      alpha: 0.42,
                                    ),
                                  ),
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.f1Red.withValues(alpha: 0.14),
                                      palette.surface,
                                      AppColors.motoGpOrange.withValues(
                                        alpha: 0.12,
                                      ),
                                    ],
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: AppColors.f1Red.withValues(
                                              alpha: 0.18,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(11),
                                          ),
                                          child: const Icon(
                                            Icons.support_agent_rounded,
                                            color: AppColors.f1Red,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 11),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                strings.helpStillNeedHelp,
                                                style: AppTextStyles.titleMd(
                                                  color: palette.textPrimary,
                                                ),
                                              ),
                                              Text(
                                                _appVersion,
                                                style:
                                                    AppTextStyles.telemetrySm(
                                                  color: AppColors.metallicGold,
                                                ).copyWith(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      strings.helpContactSubtitle,
                                      style: AppTextStyles.bodySm(
                                        color: palette.textSecondary,
                                      ).copyWith(height: 1.45),
                                    ),
                                    const SizedBox(height: 14),
                                    Wrap(
                                      spacing: 10,
                                      runSpacing: 8,
                                      children: [
                                        ElevatedButton.icon(
                                          onPressed: () =>
                                              _sendFeedbackEmail(strings),
                                          icon: const Icon(
                                            Icons.mail_outline_rounded,
                                            size: 16,
                                          ),
                                          label: Text(
                                            strings.helpEmailFeedback,
                                            style: AppTextStyles.labelSm(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.f1Red,
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                          ),
                                        ),
                                        OutlinedButton.icon(
                                          onPressed: () =>
                                              _copyVersionInfo(strings),
                                          icon: const Icon(
                                            Icons.copy_rounded,
                                            size: 15,
                                          ),
                                          label: Text(
                                            strings.helpCopyVersion,
                                            style: AppTextStyles.labelSm(
                                              color: palette.textPrimary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            side: BorderSide(
                                              color: palette.border,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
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
}

class _FaqFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _FaqFilterChip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final isLightFill = accent == palette.textPrimary ||
        accent == AppColors.metallicGold;
    return Material(
      color: selected ? accent : palette.surface,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? Colors.transparent : palette.border,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.labelSm(
              color: selected
                  ? (isLightFill ? const Color(0xFF0A0F1C) : Colors.white)
                  : palette.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
