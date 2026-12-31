# PitWall — F1 & MotoGP Motorsport Companion (`v1.6.5`)

**PitWall** adalah aplikasi lintas platform (Android & Web) berbasis **Flutter** dan **Firebase** untuk penggemar **Formula 1** dan **MotoGP** musim 2026. Aplikasi ini menggabungkan telemetri balapan, ensiklopedia 46 sirkuit & 44 pembalap/rider beserta Hall of Legends, klasemen real-time, berita paddock, komunitas sosial, sistem Fan Polls interaktif, hingga manajemen laporan bug & masukan.

---

## Fitur Utama

### 1. Autentikasi Lengkap (Firebase Authentication + Email OTP)
- **Register + Verifikasi 6-Digit Email OTP (EmailJS REST API):** Pembuatan akun baru dengan nama lengkap, username unik (`usernames/{username}`), email, dan password beserta indikator kekuatan kata sandi. Sebelum akun Firebase dibuat, sistem mengirim **kode OTP 6 digit acak (`Random.secure()`, berlaku 5 menit)** ke email pengguna melalui **EmailJS REST API** (dengan layar verifikasi 6 kotak angka, dukungan paste, dan tombol kirim ulang ber-countdown 60 detik).
- **Login (Email atau Username):** Mendukung masuk menggunakan alamat Email maupun Username + Password, serta sinkronisasi otomatis profil & preferensi dari Cloud Firestore (`users/{uid}`).
- **Forgot Password & Change Password:** Reset kata sandi melalui email Firebase Auth serta pembaruan kata sandi langsung dari halaman Profil.
- **Logout & Delete Account:** Keluar akun dengan pembersihan state sesi lokal, serta penghapusan akun dengan konfirmasi ganda.
- **Mode Tamu (Guest Mode) & Login Guard:** Pengunjung dapat meninjau pratinjau aplikasi secara aman, sementara fitur interaktif (Paddock Hub, My Garage, Community posting/like/comment, Fan Polls voting, Report Bug) dilindungi oleh *login guard*.

### 2. Dashboard & Ensiklopedia Motorsport
- **Animated Splash & 3-Slide Onboarding:** Animasi *Starting Lights (Lights Out)* 60fps serta personalisasi seri favorit (`Formula 1`, `MotoGP`, atau `Both — F1 & MotoGP`).
- **Home Dashboard:** Auto-sliding highlight banner 5 slide, klasemen ringkas F1 & MotoGP, kartu *Suggested for You* (4 slide tim & pembalap 2026), serta berita Paddock terbaru.
- **Series Hub & Head-to-Head:** Akses cepat ke *Races & Results*, *Grid & Standings* (Drivers/Riders, Teams, Legends), daftar 24 sirkuit F1 & 22 sirkuit MotoGP, serta fitur **Head-to-Head** bergaya grafis siaran TV untuk membandingkan 2 pembalap secara visual.
- **Race Center & Calendar:** Data klasemen & hasil seri Formula 1 dari **Jolpica F1 API** & telemetri **OpenF1 API**, jadwal lengkap MotoGP 2026, insiden balapan (*Safety Car*, *Fastest Lap*, *DNF*), serta tayangan resmi YouTube.
- **Ensiklopedia Sirkuit & Profil Pembalap:** Deskripsi mendalam 2–3 paragraf, filosofi sirkuit, daftar tikungan ikonik, tautan *Circuit Replay & Onboard*, julukan (*nickname*), filosofi balap, biodata lengkap, dan tautan media sosial resmi pembalap/rider (termasuk lineup terbaru 2026 seperti **Franco Colapinto `#43`** di BWT Alpine Formula One Team).

### 3. Operasi CRUD Multi-Modul (Cloud Firestore Real-Time)
Seluruh modul interaktif terhubung secara real-time ke Cloud Firestore:
1. **Paddock Community (`community_posts` & `comments`):**
   - **Create:** Membuat postingan teks + tag seri (`Formula 1` / `MotoGP`) + lampiran foto opsional, serta menambahkan komentar.
   - **Read:** Feed real-time dengan filter seri (`All` | `Formula 1` | `MotoGP`), strip *Community News* per seri + modal *See All*, dan daftar komentar langsung.
   - **Update:** Mengedit isi/kategori postingan maupun komentar milik sendiri (menampilkan label `(diedit)` / `(edited)`), serta toggle *Like* atomik.
   - **Delete:** Menghapus postingan dan komentar milik sendiri dengan dialog konfirmasi.
2. **Fan Polls & Rider Voting (`rider_votes`):**
   - **Create & Update:** Memberikan atau mengganti suara di 3 kategori: **Season Favorite** (`f1` / `motogp`), **Race Poll DOTD/ROTD** per seri balapan 2026 (`f1_race_r01`–`r24`, `motogp_race_r01`–`r22`), dan **Best Team** (`f1_team` / `motogp_team`).
   - **Read:** Klasemen suara & persentase langsung secara real-time (terbuka juga untuk pratinjau Guest).
   - **Delete:** Membatalkan suara aktif kapan saja.
3. **Report Bug & Feedback (`bug_reports` + Web3Forms API):**
   - **Create:** Mengirim laporan bug/data salah/UI-UX/saran fitur ke Firestore (`bug_reports`) lengkap dengan info platform & versi otomatis, sekaligus meneruskan salinan ke email developer melalui **Web3Forms API**.
   - **Read:** Memantau riwayat laporan pribadi beserta status (`OPEN` / `IN REVIEW` / `RESOLVED`) dan indikator pengiriman email secara real-time.
   - **Update:** Mengedit kategori, judul, dan deskripsi laporan milik sendiri.
   - **Delete:** Menghapus laporan dari riwayat pribadi dengan konfirmasi.
4. **Profil & My Garage (`users/{uid}`):**
   - Pengelolaan profil (`displayName`, `username`, `bio`, foto profil, cover banner), pilihan pembalap/tim favorit, bahasa real-time (**Indonesia / English**), tema aplikasi (**Midnight Navy**, **AMOLED Black**, **Light Paddock**), dan 5 pilihan font (**Google Fonts**).

### 4. Validasi Form & Keamanan Data
- **Validasi Form Jelas:** Setiap form (Login, Register, Edit Profile, Community Post/Comment, Report Bug & Feedback) menampilkan pesan kesalahan yang spesifik saat input kosong, format email/username salah, panjang karakter kurang, atau konfirmasi password tidak cocok.
- **Keamanan Data & Firestore Security Rules:**
  - Operasi tulis pada `users`, `community_posts`, `comments`, `rider_votes`, dan `bug_reports` memverifikasi kepemilikan `request.auth.uid` sehingga pengguna hanya dapat mengedit atau menghapus data miliknya sendiri.
  - Tidak ada API key sensitif yang disimpan di dalam kode sumber (Access Key Web3Forms dan kredensial EmailJS `EMAILJS_SERVICE_ID`, `EMAILJS_TEMPLATE_ID`, `EMAILJS_PUBLIC_KEY` dibaca melalui `--dart-define`).

---

## Teknologi yang Digunakan

- **Framework & Bahasa:** Flutter & Dart SDK (`^3.13.5`)
- **Backend & Database:** Firebase Authentication, Cloud Firestore
- **Public Motorsport APIs:** Jolpica F1 API (Ergast-compatible), OpenF1 API, Motorsport RSS (`rss2json`), Wikimedia REST API, YouTube Official Highlights
- **Integrasi Email & OTP:** EmailJS REST API (verifikasi 6-digit Email OTP saat Register) & Web3Forms API (salinan Report Bug & Feedback via `http`, kompatibel Android & Web tanpa `dart:io`)
- **UI & Utilitas:** `google_fonts`, `shared_preferences`, `image_picker`, `url_launcher`, `youtube_player_iframe`

---

## Struktur Folder Utama (`lib/`)

```text
lib/
├── main.dart                     # Entry point aplikasi & tema dinamis global
├── firebase_options.dart         # Konfigurasi Firebase (dihasilkan FlutterFire CLI)
├── core/
│   └── theme/                    # AppColors, PitWallPalette, AppTheme, AppTextStyles
├── data/                         # Katalog 46 sirkuit, 22 tim, 44 pembalap, legenda, jadwal MotoGP, video sirkuit
├── l10n/                         # Lokalisasi real-time Bahasa Indonesia & English (app_strings.dart)
├── models/                       # Model data Firestore & API (NewsArticle, CommunityPost, StandingEntry, dll.)
├── services/                     # AuthService, OtpService, FirestoreService, CommunityService, VotingService,
│                                 # BugReportService, JolpicaF1Service, OpenF1Service, MotorsportNewsService, dll.
├── widgets/                      # Komponen reusable (SeriesToggle, TeamLogoBadge, DriverPortrait, CountryFlag, dll.)
└── screens/
    ├── splash/                   # AnimatedSplashScreen (Starting Lights 60fps)
    ├── onboarding/               # OnboardingScreen (3 slide + Personalize Your Paddock)
    ├── auth/                     # LoginScreen, RegisterScreen, OtpVerificationScreen, ForgotPasswordScreen
    ├── main_shell.dart           # Navigasi utama aplikasi
    ├── home/                     # HomeScreen (Dashboard utama)
    ├── hub/                      # SeriesHubScreen & HeadToHeadScreen
    ├── calendar/                 # CalendarScreen & CircuitDetailScreen
    ├── circuits/                 # CircuitsHubScreen & SeriesCircuitsListScreen
    ├── race/                     # RaceScreen (Live Race Center)
    ├── standings/                # StandingsScreen, DriverDetailScreen, TeamDetailScreen, LegendDetailScreen
    ├── news/                     # PaddockNewsScreen & ArticleDetailScreen
    ├── community/                # CommunityScreen (Feed + News + CRUD) & RiderVotingView (Fan Polls)
    └── profile/                  # ProfileScreen, EditProfileScreen, ChangePasswordScreen,
                                  # ReportBugScreen, HelpFaqScreen, PrivacyTermsScreen
```

---

## Panduan Instalasi & Menjalankan Proyek

### 1. Prasyarat
- Flutter SDK terbaru (Dart `^3.13.5`)
- Akun & proyek Firebase (aktifkan **Email/Password Authentication** dan **Cloud Firestore**)
- Opsional: Access Key gratis dari [Web3Forms](https://web3forms.com/) untuk pengiriman email otomatis dari fitur *Report Bug & Feedback*

### 2. Clone Repository & Instal Dependensi
```bash
git clone <url-repository-anda>
cd pitwall
flutter pub get
```

### 3. Setup Environment & Firebase
1. Salin `.env.example` menjadi `.env` (file `.env` otomatis diabaikan oleh `.gitignore`):
   ```bash
   cp .env.example .env
   ```
2. Jika menggunakan proyek Firebase sendiri, jalankan FlutterFire CLI untuk menghasilkan `lib/firebase_options.dart` dan `android/app/google-services.json`:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
3. Pastikan Firestore Security Rules pada Firebase Console mengizinkan operasi CRUD terautentikasi untuk koleksi `users`, `usernames`, `community_posts` (termasuk subkoleksi `comments`), `rider_votes`, dan `bug_reports`.

### 4. Menjalankan Aplikasi
- **Flutter Web (Chrome):**
  ```bash
  flutter run -d chrome --dart-define=WEB3FORMS_KEY=your_web3forms_access_key_here --dart-define=EMAILJS_SERVICE_ID=your_emailjs_service_id --dart-define=EMAILJS_TEMPLATE_ID=your_emailjs_template_id --dart-define=EMAILJS_PUBLIC_KEY=your_emailjs_public_key
  ```
- **Android Emulator / Perangkat Fisik:**
  ```bash
  flutter run --dart-define=WEB3FORMS_KEY=your_web3forms_access_key_here --dart-define=EMAILJS_SERVICE_ID=your_emailjs_service_id --dart-define=EMAILJS_TEMPLATE_ID=your_emailjs_template_id --dart-define=EMAILJS_PUBLIC_KEY=your_emailjs_public_key
  ```
  > Jika dijalankan tanpa `--dart-define=WEB3FORMS_KEY=...`, laporan *Report Bug & Feedback* tetap tersimpan ke Cloud Firestore (`bug_reports`) tanpa error. Jika kredensial `EMAILJS_*` belum disetel, alur Register menampilkan pesan konfigurasi yang jelas tanpa crash.

### 5. Build Android Release APK
```bash
flutter build apk --release --dart-define=WEB3FORMS_KEY=your_web3forms_access_key_here --dart-define=EMAILJS_SERVICE_ID=your_emailjs_service_id --dart-define=EMAILJS_TEMPLATE_ID=your_emailjs_template_id --dart-define=EMAILJS_PUBLIC_KEY=your_emailjs_public_key
```
File APK hasil build akan tersedia di `build/app/outputs/flutter-apk/app-release.apk`.

---

## Lisensi & Disclaimer

**PitWall** adalah aplikasi pendamping penggemar independen (*unofficial fan app*) yang dibuat untuk tujuan pembelajaran/proyek akademis dan tidak berafiliasi dengan Formula One Group, FIA, MotoGP, maupun Dorna Sports. Seluruh merek dagang, logo tim, dan nama sirkuit adalah milik masing-masing pemegang hak cipta.
