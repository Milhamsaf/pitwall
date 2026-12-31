/// Helper terjemahan ringkas real-time untuk PitWall (`en` / `id`).
class AppStrings {
  final String languageCode; // 'en' | 'id'

  const AppStrings(this.languageCode);

  bool get isId => languageCode == 'id';

  static AppStrings of(String languageCode) => AppStrings(languageCode);

  // Bottom Navigation & Main Sections
  String get navHome => isId ? 'Beranda' : 'Home';
  String get navCalendar => isId ? 'Kalender' : 'Calendar';
  String get navRace => isId ? 'Balapan' : 'Race';
  String get navCircuits => isId ? 'Sirkuit' : 'Circuits';
  String get navCommunity => isId ? 'Komunitas' : 'Community';
  String get navStandings => isId ? 'Klasemen' : 'Standings';
  String get navHub => 'Hub';
  String get navNews => isId ? 'Berita' : 'News';
  String get navProfile => isId ? 'Profil' : 'Profile';
  String get raceCenterTitle => isId ? 'PUSAT BALAPAN' : 'RACE CENTER';

  // Status Umum
  String get statusLive => isId ? 'LANGSUNG' : 'LIVE';
  String get statusUpcoming => isId ? 'MENDATANG' : 'UPCOMING';
  String get statusCompleted => isId ? 'SELESAI' : 'COMPLETED';
  String get statusNextRace => isId ? 'BALAPAN BERIKUTNYA' : 'NEXT RACE';

  // Profile Screen
  String get profileTitle => isId ? 'PROFIL' : 'PROFILE';
  String get paddockMember => isId ? 'ANGGOTA PADDOCK' : 'PADDOCK MEMBER';
  String get guestMode => isId ? 'MODE TAMU' : 'GUEST MODE';
  String get guestName => isId ? 'Tamu Paddock' : 'Paddock Guest';
  String get guestSubtitle => isId
      ? 'Masuk untuk menyinkronkan garasi antar perangkat'
      : 'Sign in to sync your garage across devices';
  String get editProfile => isId ? 'Edit Profil' : 'Edit Profile';
  String get passwordLabel => isId ? 'Kata Sandi' : 'Password';
  String get signInJoin => isId ? 'Masuk / Gabung Paddock' : 'Sign In / Join Paddock';

  // My Garage
  String get myGarage => isId ? 'GARASI SAYA' : 'MY GARAGE';
  String get tapSlotToChange => isId ? 'Ketuk untuk ubah' : 'Tap slot to change';
  String get chooseF1Driver =>
      isId ? 'Pilih Pembalap F1 Favorit' : 'Choose Favorite F1 Driver';
  String get chooseMotoRider =>
      isId ? 'Pilih Pembalap MotoGP Favorit' : 'Choose Favorite MotoGP Rider';
  String get chooseF1Team =>
      isId ? 'Pilih Tim F1 Favorit' : 'Choose Favorite F1 Team';
  String get chooseMotoTeam =>
      isId ? 'Pilih Tim MotoGP Favorit' : 'Choose Favorite MotoGP Team';
  String get searchDriverHint =>
      isId ? 'Cari nama atau nomor pembalap...' : 'Search driver name or number...';
  String get searchTeamHint =>
      isId ? 'Cari nama tim...' : 'Search team name...';

  // Preferences
  String get preferences => isId ? 'PENGATURAN' : 'PREFERENCES';
  String get defaultSeries => isId ? 'Seri Utama' : 'Default Series';
  String get timezone => isId ? 'Zona Waktu' : 'Timezone';
  String get speedUnit => isId ? 'Satuan Kecepatan' : 'Speed Unit';
  String get language => isId ? 'Bahasa' : 'Language';
  String get languageDisplay => isId ? 'Indonesia' : 'English';
  String get fontFamilyLabel => isId ? 'Jenis Huruf' : 'Font';
  String get fontPickerTitle =>
      isId ? 'Pilih Jenis Huruf' : 'Choose App Font';
  String get fontLoginRequired => isId
      ? 'Login dulu untuk mengganti font aplikasi'
      : 'Sign in first to change the app font';
  String get appAppearance => isId ? 'Tampilan Aplikasi' : 'App Appearance';
  String get raceReminderTitle =>
      isId ? 'Pengingat Akhir Pekan Balap' : 'Race Weekend Reminder';
  String get raceReminderSubtitle => isId
      ? 'Notifikasi Kualifikasi, Sprint & Balapan Utama'
      : 'Qualifying, Sprint & Main Race alerts';

  // Theme Names (System / Light / Dark)
  String get themeSystemShort => isId ? 'Sistem' : 'System';
  String get themeLightShort => isId ? 'Terang' : 'Light';
  String get themeDarkShort => isId ? 'Gelap' : 'Dark';

  String appearanceLabel(String key) {
    final norm = key.trim().toLowerCase();
    if (norm == 'light' || norm == 'light_paddock') {
      return isId ? 'Terang' : 'Light';
    }
    if (norm == 'dark' || norm == 'midnight_navy' || norm == 'amoled_black') {
      return isId ? 'Gelap' : 'Dark';
    }
    return isId ? 'Sistem (Otomatis)' : 'System (Auto)';
  }

  String appearanceDesc(String key) {
    final norm = key.trim().toLowerCase();
    if (norm == 'light' || norm == 'light_paddock') {
      return isId
          ? 'Mode terang bersih (#F4F6FA), nyaman dibaca di siang hari'
          : 'Clean light mode (#F4F6FA) with crisp daytime contrast';
    }
    if (norm == 'dark' || norm == 'midnight_navy' || norm == 'amoled_black') {
      return isId
          ? 'Tema gelap matte motorsport PitWall'
          : 'Signature PitWall matte motorsport dark theme';
    }
    return isId
        ? 'Otomatis mengikuti mode Terang/Gelap perangkat Anda'
        : 'Automatically matches your device Light/Dark setting';
  }

  // Account & Support
  String get accountAndSupport => isId ? 'AKUN & BANTUAN' : 'ACCOUNT & SUPPORT';
  String get helpAndFaq => isId ? 'Bantuan & FAQ' : 'Help & FAQ';
  String get reportBugFeedback =>
      isId ? 'Laporkan Bug / Masukan' : 'Report a Bug / Feedback';
  String get privacyAndTerms =>
      isId ? 'Privasi & Ketentuan' : 'Privacy & Terms';
  String get deleteAccount => isId ? 'Hapus Akun' : 'Delete Account';
  String get signOut => isId ? 'Keluar' : 'Sign Out';
  String get signIn => isId ? 'Masuk' : 'Sign In';

  // About PitWall
  String get aboutPitwall => isId ? 'TENTANG PITWALL' : 'ABOUT PITWALL';
  String get aboutTitle => isId
      ? 'PitWall Pendamping Motorsport'
      : 'PitWall Motorsport Companion';
  String get aboutSources => isId
      ? 'Sumber Data: OpenF1 Telemetry, Jolpica F1 API, Wikimedia Commons, Official Motorsport RSS & YouTube Highlights.'
      : 'Data Sources: OpenF1 Telemetry, Jolpica F1 API, Wikimedia Commons, Official Motorsport RSS & YouTube Highlights.';

  // Home Favorites Carousel & Replay Opening
  String get recommendedForYou =>
      isId ? 'Disarankan untuk Anda' : 'Suggested for You';
  String get manageInMyGarage =>
      isId ? 'Personalisasikan My Garage →' : 'Personalize My Garage →';
  String get replayOpening =>
      isId ? 'Putar Ulang Opening' : 'Replay Opening';

  // Off-Season Banner
  String get offSeasonBadge =>
      isId ? 'MUSIM 2026 SELESAI • OFF-SEASON' : '2026 SEASON COMPLETE • OFF-SEASON';
  String get seeYouIn2027 => 'SEE YOU IN 2027';
  String get offSeasonSubtitle => isId
      ? 'Musim 2026 telah berakhir. Cek klasemen akhir atau kilas balik hasil balapan di bawah.'
      : '2026 season has concluded. Explore final standings or race recaps below.';
  String get finalStandings2026 =>
      isId ? 'Klasemen Akhir 2026' : 'Final Standings 2026';
  String get calendarSeasonCompletedBanner => isId
      ? 'SEASON COMPLETED • Ketuk seri mana saja untuk melihat hasil & gap sirkuit'
      : 'SEASON COMPLETED • Tap any round to view circuit results & gaps';

  // Auth & Paddock Quotes
  String get signInTab => isId ? 'Masuk' : 'Sign In';
  String get createAccountTab => isId ? 'Buat Akun' : 'Create Account';
  String get welcomeBack => isId ? 'Selamat Datang Kembali' : 'Welcome Back';
  String get joinPaddock => isId ? 'Gabung ke Paddock' : 'Join the Paddock';
  String get authSubtitleSignIn => isId
      ? 'Masuk untuk menyinkronkan My Garage, pengingat balapan, dan pengaturan Anda.'
      : 'Sign in to sync your My Garage picks, race reminders, and preferences.';
  String get authSubtitleSignUp => isId
      ? 'Buat akun PitWall gratis untuk menyimpan pembalap & tim favorit Anda.'
      : 'Create a free PitWall account to save your favorite drivers and teams.';
  String get noAccountPrompt =>
      isId ? 'Belum punya akun?' : "Don't have an account?";
  String get haveAccountPrompt =>
      isId ? 'Sudah punya akun?' : 'Already have an account?';
  String get continueAsGuest =>
      isId ? 'Lanjut sebagai Tamu' : 'Continue as Guest';
  String get paddockQuoteTitle =>
      isId ? 'KUTIPAN PADDOCK' : 'PADDOCK QUOTE';
  String get tapForNextQuote =>
      isId ? 'Ketuk untuk kutipan lain' : 'Tap for another quote';

  // Home Hero Highlight Banner Carousel
  String get bannerRecapBadge =>
      isId ? 'REKAP MUSIM 2026 • OFF-SEASON' : '2026 SEASON RECAP • OFF-SEASON';
  String get bannerArchiveBtn => isId ? 'Arsip 2026' : '2026 Archive';
  String get bannerFinalStandingsBtn =>
      isId ? 'Klasemen Akhir' : 'Final Standings';

  String get bannerRaceTitle => 'Race Center & Track Incidents';
  String get bannerRaceSubtitle => isId
      ? 'Gap akurat, Safety Car, hingga Fastest Lap dalam satu layar'
      : 'Accurate gaps, Safety Car, and Fastest Lap in one view';
  String get bannerRaceCta => isId ? 'Buka Race Center' : 'Open Race Center';

  String get bannerHubTitle =>
      isId ? '22 Tim • 46 Sirkuit • 2 Seri' : '22 Teams • 46 Circuits • 2 Series';
  String get bannerHubSubtitle => isId
      ? 'Jelajahi klasemen, profil pembalap, & Hall of Legends di Series Hub'
      : 'Explore standings, driver profiles, & Hall of Legends in Series Hub';
  String get bannerHubCta => isId ? 'Jelajahi Hub' : 'Explore Hub';

  String get bannerGarageTitle =>
      isId ? 'Atur Garasimu di PitWall' : 'Personalize Your PitWall Garage';
  String get bannerGarageSubtitle => isId
      ? 'Pilih tim favorit, ganti foto profil & bahasa ID/EN'
      : 'Pick favorite teams, update profile photo & ID/EN language';
  String get bannerGarageCta => isId ? 'Buka My Garage' : 'Open My Garage';

  String get bannerFactsBadge =>
      isId ? 'FAKTA CEPAT PITWALL' : 'PITWALL FAST FACTS';
  String get bannerFactsTitle => 'F1 vs MotoGP 2026';
  String get bannerFactsSubtitle => isId
      ? 'Telemetri instan & logo tim offline-first langsung dari genggaman'
      : 'Instant telemetry & offline-first team logos right in your hand';
  String get bannerFactsCta => isId ? 'Lihat Klasemen' : 'View Standings';

  // Circuits Hub & Series Circuits List
  String get circuitsTitle => isId ? 'SIRKUIT' : 'CIRCUITS';
  String get circuitsSubtitle =>
      isId ? '46 Sirkuit Resmi • Musim 2026' : '46 Official Circuits • 2026 Season';
  String get circuitsSelectSeries =>
      isId ? 'PILIH SERI KEJUARAAN' : 'CHOOSE CHAMPIONSHIP SERIES';
  String get f1CircuitsCount => isId ? '24 SIRKUIT' : '24 CIRCUITS';
  String get motoCircuitsCount => isId ? '22 SIRKUIT' : '22 CIRCUITS';
  String get f1CircuitsPreview => isId
      ? 'Albert Park, Suzuka, Monaco, Spa, Monza & lainnya'
      : 'Albert Park, Suzuka, Monaco, Spa, Monza & more';
  String get motoCircuitsPreview => isId
      ? 'Lusail, Mugello, Assen, Mandalika, Sepang & lainnya'
      : 'Lusail, Mugello, Assen, Mandalika, Sepang & more';
  String get circuitsInfoStrip => isId
      ? '46 trek F1 & MotoGP lengkap dengan peta zoomable, spesifikasi tikungan, lap record & hasil balapan 2026.'
      : '46 F1 & MotoGP tracks with zoomable maps, corner specs, lap records & 2026 race results.';
  String get circuitsSearchHint => isId
      ? 'Cari nama sirkuit, kota, atau negara...'
      : 'Search circuit name, city, or country...';
  String get circuitsEmptySearch =>
      isId ? 'Sirkuit tidak ditemukan' : 'No circuits found';
  String get circuitsTurnsLabel => isId ? 'Tikungan' : 'Turns';
  String get circuitsExploreAll =>
      isId ? 'Lihat Semua Sirkuit' : 'Explore All Circuits';

  // Paddock Community
  String get communityTitle => 'PADDOCK COMMUNITY';
  String get communitySubtitle => isId
      ? 'Diskusi & momen fans F1 & MotoGP'
      : 'F1 & MotoGP fan feed & discussions';
  String get communityComposerHint => isId
      ? 'Ada kabar apa di paddock hari ini?'
      : "What's happening in the paddock today?";
  String get communityCreatePost => isId ? 'Buat Postingan' : 'Create Post';
  String get communityPostBtn => isId ? 'Posting' : 'Post';
  String get communityAddPhoto => isId ? 'Lampirkan Foto' : 'Attach Photo';
  String get communityChangePhoto => isId ? 'Ganti Foto' : 'Change Photo';
  String get communityCommentsTitle => isId ? 'Komentar' : 'Comments';
  String get communityCommentHint =>
      isId ? 'Tulis komentar...' : 'Write a comment...';
  String get communityNoComments => isId
      ? 'Belum ada komentar. Jadilah yang pertama!'
      : 'No comments yet. Be the first!';
  String get communityDeletePost => isId ? 'Hapus Postingan' : 'Delete Post';
  String get communityEditPost => isId ? 'Edit Postingan' : 'Edit Post';
  String get communityEditComment => isId ? 'Edit Komentar' : 'Edit Comment';
  String get communityDeleteComment =>
      isId ? 'Hapus Komentar' : 'Delete Comment';
  String get communityEditedLabel => isId ? '(diedit)' : '(edited)';
  String get communityPostUpdated =>
      isId ? 'Postingan berhasil diperbarui!' : 'Post updated!';
  String get communityCommentUpdated =>
      isId ? 'Komentar berhasil diperbarui!' : 'Comment updated!';
  String get communityCommentDeleted =>
      isId ? 'Komentar dihapus.' : 'Comment deleted.';
  String get communitySignInPrompt => isId
      ? 'Masuk atau buat akun PitWall untuk memposting, menyukai, dan berkomentar.'
      : 'Sign in or create a PitWall account to post, like, and comment.';
  String get communityFilterAll => isId ? 'Semua' : 'All';
  String get communityFilterGeneral => isId ? 'Umum' : 'General';
  String get communityNewsAllTitle =>
      isId ? 'Berita Komunitas Paddock' : 'Paddock Community News';
  String get communityNewsF1Title =>
      isId ? 'Berita Komunitas F1' : 'F1 Community News';
  String get communityNewsMotoTitle =>
      isId ? 'Berita Komunitas MotoGP' : 'MotoGP Community News';
  String get communityDiscussNews => isId ? 'Diskusikan' : 'Discuss';
  String get communitySeeAllNews => isId ? 'Lihat Semua ›' : 'See All ›';
  String get communityPostSuccess =>
      isId ? 'Postingan berhasil diterbitkan!' : 'Post published!';
  String get communityPhotoTooLarge => isId
      ? 'Ukuran foto terlalu besar (maks 200KB). Pilih foto lain.'
      : 'Photo is too large (max 200KB). Please pick another photo.';

  // Series Hub 2x2 Grid & Head-to-Head
  String get hubSeasonMeta =>
      isId ? 'Musim 2026 • Hub Aktif' : '2026 Season • Active Hub';
  String get hubF1Description => isId
      ? 'Jelajahi arsip 24 Grand Prix, telemetri OpenF1, klasemen konstruktor, hingga profil lengkap 2026.'
      : 'Explore all 24 Grands Prix, OpenF1 telemetry, constructor standings, and complete 2026 driver profiles.';
  String get hubMotoDescription => isId
      ? 'Pusat lengkap 22 seri MotoGP 2026: klasemen resmi akhir musim, 11 tim, 22 rider, dan panduan sirkuit.'
      : 'Complete hub for all 22 MotoGP 2026 rounds: final championship standings, 11 teams, 22 riders, and track guides.';
  String get hubF1Briefing => isId
      ? 'Era regulasi baru 2026 menghadirkan 11 konstruktor di grid termasuk Audi dan Cadillac, dengan data klasemen & hasil tiap seri terhubung langsung ke Jolpica F1 dan OpenF1.'
      : 'The new 2026 regulation era brings 11 constructors to the grid including Audi and Cadillac, with standings and race results synced directly via Jolpica F1 and OpenF1.';
  String get hubMotoBriefing => isId
      ? 'Musim 2026 menutup era 1000cc secara dramatis: Marc Márquez meraih gelar juara dunia ke-8 bersama Ducati Lenovo, sementara Aprilia Racing mencetak sejarah sebagai Juara Tim & Konstruktor.'
      : 'The 2026 season closes the 1000cc era in dramatic fashion: Marc Márquez clinches his 8th world title with Ducati Lenovo, while Aprilia Racing makes history as Teams & Constructors Champions.';
  String get hubExploreRaceCenter =>
      isId ? 'Jelajahi Race Center 2026' : 'Explore 2026 Race Center';
  String get hubLoginRequired => isId
      ? 'Login dulu untuk mengakses fitur Paddock Hub'
      : 'Sign in first to access Paddock Hub features';
  String get hubRacesTitle => isId ? 'Balapan & Hasil' : 'Races & Results';
  String get hubGridStandingsTitle => 'Grid & Standings';
  String get hubF1GridSubtitle => 'Drivers, Teams & Legends';
  String get hubMotoGridSubtitle => 'Riders, Teams & Legends';
  String get hubCircuitsTitle => isId ? 'Sirkuit' : 'Circuits';
  String get hubF1CircuitsSubtitle =>
      isId ? '24 Sirkuit Resmi' : '24 Official Tracks';
  String get hubMotoCircuitsSubtitle =>
      isId ? '22 Sirkuit Resmi' : '22 Official Tracks';
  String get hubHeadToHeadTitle => isId ? 'Adu Statistik' : 'Head-to-Head';
  String get hubCompareDrivers =>
      isId ? 'Bandingkan 2 Pembalap' : 'Compare 2 Drivers';
  String get hubCompareRiders =>
      isId ? 'Bandingkan 2 Rider' : 'Compare 2 Riders';
  String get h2hScreenTitle => isId ? 'ADU STATISTIK' : 'HEAD-TO-HEAD';
  String get h2hChooseCompetitor =>
      isId ? 'Pilih Pembalap' : 'Select Competitor';
  String get h2hWorldTitles => isId ? 'Gelar Dunia' : 'World Titles';
  String get h2hTeamLabel => isId ? 'Tim' : 'Team';
  String get h2hViewProfile => isId ? 'Lihat Profil' : 'View Profile';
  String get h2hSwitch => isId ? 'Ganti' : 'Switch';
  String get h2hTaleOfTheTape =>
      isId ? 'RINGKASAN DUEL' : 'TALE OF THE TAPE';
  String get h2hTied => isId ? 'IMBANG' : 'TIED';
  String get h2hLeads => isId ? 'UNGGUL' : 'LEADS';
  String get h2hTopTitleFight =>
      isId ? 'Duel Puncak P1 vs P2' : 'Top 2 Title Fight';
  String get h2hTeammateBattle =>
      isId ? 'Duel Rekan Setim' : 'Teammate Battle';
  String get h2hChampionsClash =>
      isId ? 'Duel Juara Dunia' : 'Champions Clash';
  String get h2hChampionshipPos =>
      isId ? 'POSISI KLASEMEN' : 'CHAMPIONSHIP POS';
  String get h2hAvgPtsPerRace =>
      isId ? 'RATA-RATA POIN / SERI' : 'AVG PTS / RACE';

  // Official Social Media
  String get officialSocialMedia =>
      isId ? 'SOSIAL MEDIA RESMI' : 'OFFICIAL SOCIAL MEDIA';

  // Help & FAQ + Privacy & Terms
  String get helpSearchHint => isId
      ? 'Cari pertanyaan atau kata kunci...'
      : 'Search questions or keywords...';
  String get helpCatAll => isId ? 'Semua' : 'All';
  String get helpCatAccount => isId ? 'Akun' : 'Account';
  String get helpCatFeatures => isId ? 'Fitur' : 'Features';
  String get helpCatCommunity => isId ? 'Komunitas' : 'Community';
  String get helpEmptySearch => isId
      ? 'Tidak ada pertanyaan yang cocok.'
      : 'No matching questions found.';
  String get helpStillNeedHelp =>
      isId ? 'Masih butuh bantuan?' : 'Still need help?';
  String get helpContactSubtitle => isId
      ? 'Kirim masukan, laporkan bug, atau tanyakan kendala Anda langsung ke tim PitWall.'
      : 'Send feedback, report a bug, or ask our team anything about PitWall.';
  String get helpEmailFeedback =>
      isId ? 'Kirim Email Masukan' : 'Email Feedback';
  String get helpCopyVersion =>
      isId ? 'Salin Info Versi' : 'Copy Version Info';
  String get helpCopiedSnackbar => isId
      ? 'Info versi PitWall v1.6.5 disalin ke clipboard.'
      : 'PitWall v1.6.5 version info copied to clipboard.';

  String get privacyPolicyTab =>
      isId ? 'Kebijakan Privasi' : 'Privacy Policy';
  String get termsOfUseTab => isId ? 'Ketentuan Layanan' : 'Terms of Use';
  String get legalLastUpdated => isId
      ? 'Terakhir diperbarui: Desember 2026'
      : 'Last updated: December 2026';

  // Onboarding & Default Series (3 options: Formula 1, MotoGP, Both)
  String get bothSeriesLabel =>
      isId ? 'Keduanya (F1 & MotoGP)' : 'Both (F1 & MotoGP)';
  String get bothSeriesCardTitle =>
      isId ? 'Keduanya — F1 & MotoGP' : 'Both — F1 & MotoGP';
  String get bothSeriesSubtitle =>
      isId ? '46 Balapan • Akses Paddock Penuh' : '46 Races • Full Paddock Access';
  String get f1SeriesSubtitle => '24 Grands Prix • OpenF1 Telemetry & Jolpica';
  String get motoSeriesSubtitle => '22 Grands Prix • Official 2026 Grid & Sprint';
  String get onboardingSkip => isId ? 'Lewati' : 'Skip';
  String get onboardingNext => isId ? 'Lanjut' : 'Next';
  String get onboardingGetStarted => isId ? 'Mulai' : 'Get Started';
  String get onboardingPersonalizeTitle =>
      isId ? 'PERSONALISASI PADDOCK-MU' : 'PERSONALIZE YOUR PADDOCK';
  String get onboardingPersonalizeSubtitle => isId
      ? 'Pilih seri utama favorit Anda. Anda dapat mengubah pilihan kapan saja di Pengaturan.'
      : 'Choose your primary series. You can update your preference anytime in Settings.';
  String get onboardingTeamsCaption =>
      isId ? 'KONSTRUKTOR & TIM RESMI 2026' : 'OFFICIAL 2026 CONSTRUCTORS & TEAMS';

  String defaultSeriesLabel(String raw) {
    final norm = raw.trim().toLowerCase();
    if (norm == 'both' || norm == 'all' || norm.contains('both')) {
      return bothSeriesLabel;
    }
    if (norm == 'motogp') return 'MotoGP';
    return 'Formula 1';
  }

  // Report Bug & Feedback (Firestore + Web3Forms)
  String get bugReportHeader =>
      isId ? 'LAPOR BUG & MASUKAN' : 'REPORT BUG & FEEDBACK';
  String get bugReportNewSection =>
      isId ? 'KIRIM LAPORAN BARU' : 'SUBMIT NEW REPORT';
  String get bugReportHistorySection =>
      isId ? 'RIWAYAT LAPORAN SAYA' : 'MY REPORT HISTORY';
  String get bugReportSubtitle => isId
      ? 'Temukan bug, data tidak akurat, atau punya ide fitur? Laporan tersimpan di akun Anda dan diteruskan ke developer.'
      : 'Found a bug, inaccurate data, or have a feature idea? Your report is saved to your account and sent to the developer.';
  String get bugReportFieldTitle => isId ? 'Judul Laporan' : 'Report Title';
  String get bugReportTitleHint => isId
      ? 'Contoh: Grafik gap F1 tidak muncul di halaman balapan'
      : 'e.g. F1 gap chart not loading on race page';
  String get bugReportFieldDesc =>
      isId ? 'Detail Masalah / Saran' : 'Details / Suggestion';
  String get bugReportDescHint => isId
      ? 'Jelaskan langkah kejadian atau saran perbaikan Anda...'
      : 'Describe what happened or share your improvement idea...';
  String get bugReportSubmitBtn => isId ? 'Kirim Laporan' : 'Submit Report';
  String get bugReportValidationEmpty => isId
      ? 'Judul dan deskripsi laporan wajib diisi.'
      : 'Please fill in both title and description.';
  String get bugReportSubmittedWithEmail => isId
      ? 'Laporan tersimpan & salinan berhasil dikirim ke email developer!'
      : 'Report saved & email copy delivered to the developer!';
  String get bugReportSubmittedFirestoreOnly => isId
      ? 'Laporan berhasil disimpan ke riwayat Anda.'
      : 'Report saved to your history.';
  String get bugReportEditTitle =>
      isId ? 'Edit Laporan' : 'Edit Report';
  String get bugReportUpdated =>
      isId ? 'Laporan berhasil diperbarui.' : 'Report updated.';
  String get bugReportDeleteTitle =>
      isId ? 'Hapus Laporan?' : 'Delete Report?';
  String get bugReportDeleteConfirm => isId
      ? 'Laporan ini akan dihapus permanen dari riwayat Anda.'
      : 'This report will be permanently removed from your history.';
  String get bugReportDeleted =>
      isId ? 'Laporan berhasil dihapus.' : 'Report deleted.';
  String get bugReportEmptyHistory => isId
      ? 'Belum ada laporan yang Anda kirim. Masukan Anda membantu PitWall makin baik!'
      : 'No reports submitted yet. Your feedback helps make PitWall better!';
  String get bugReportLoginTitle => isId
      ? 'Login untuk Melaporkan Bug & Masukan'
      : 'Sign In to Report Bugs & Feedback';
  String get bugReportLoginSubtitle => isId
      ? 'Masuk ke akun PitWall Anda agar laporan tersimpan di riwayat dan dapat diedit atau dipantau statusnya.'
      : 'Sign in to your PitWall account so your reports are saved to your history and can be edited or tracked.';

  // Edit Profile
  String get editProfileHeader => isId ? 'EDIT PROFIL' : 'EDIT PROFILE';
  String get saveChanges => isId ? 'Simpan Perubahan' : 'Save Changes';
  String get cancel => isId ? 'Batal' : 'Cancel';
  String get submit => isId ? 'Kirim' : 'Submit';
}
