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
  String get appAppearance => isId ? 'Tampilan Aplikasi' : 'App Appearance';
  String get raceReminderTitle =>
      isId ? 'Pengingat Akhir Pekan Balap' : 'Race Weekend Reminder';
  String get raceReminderSubtitle => isId
      ? 'Notifikasi Kualifikasi, Sprint & Balapan Utama'
      : 'Qualifying, Sprint & Main Race alerts';

  // Theme Names
  String appearanceLabel(String key) {
    switch (key) {
      case 'amoled_black':
        return 'AMOLED Black';
      case 'light_paddock':
        return 'Light Paddock';
      default:
        return 'Midnight Navy';
    }
  }

  String appearanceDesc(String key) {
    switch (key) {
      case 'amoled_black':
        return isId
            ? 'Hitam pekat #000000, hemat baterai layar OLED'
            : 'True #000000 black for OLED battery savings';
      case 'light_paddock':
        return isId
            ? 'Mode terang bersih, nyaman dibaca di siang hari'
            : 'Clean light mode with crisp daytime contrast';
      default:
        return isId
            ? 'Tema gelap khas PitWall (Default)'
            : 'Signature PitWall dark theme (Default)';
    }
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
      isId ? 'DISARANKAN UNTUK ANDA' : 'FOLLOW FAVORITES';
  String get manageInMyGarage =>
      isId ? 'Atur di My Garage →' : 'Manage in My Garage →';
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

  // Edit Profile
  String get editProfileHeader => isId ? 'EDIT PROFIL' : 'EDIT PROFILE';
  String get saveChanges => isId ? 'Simpan Perubahan' : 'Save Changes';
  String get cancel => isId ? 'Batal' : 'Cancel';
  String get submit => isId ? 'Kirim' : 'Submit';
}
