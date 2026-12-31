import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_bootstrap.dart';

/// Daftar 5 pilihan jenis huruf (font) resmi PitWall.
const List<({String key, String label, String sample})> kPitWallFontOptions = [
  (
    key: 'inter',
    label: 'Inter',
    sample: 'Clean & modern UI telemetry (Default)',
  ),
  (
    key: 'plus_jakarta_sans',
    label: 'Plus Jakarta Sans',
    sample: 'Geometric & crisp contemporary display',
  ),
  (
    key: 'barlow',
    label: 'Barlow',
    sample: 'Motorsport-inspired condensed clarity',
  ),
  (
    key: 'dm_sans',
    label: 'DM Sans',
    sample: 'Minimalist & balanced readability',
  ),
  (
    key: 'space_grotesk',
    label: 'Space Grotesk',
    sample: 'Technical paddock & futuristic edge',
  ),
];

/// Exception jelas untuk kegagalan sinkronisasi profil ke/dari Cloud Firestore.
class ProfileSyncException implements Exception {
  final String message;
  final String? code;

  const ProfileSyncException(this.message, {this.code});

  @override
  String toString() => message;
}

/// Menyimpan pilihan My Garage, profil lokal (displayName, username, bio, foto profil base64/preset,
/// cover banner), dan pengaturan aplikasi secara persisten di SharedPreferences + Firestore `users/{uid}`.
class PitWallPreferences {
  final String displayName;
  final String username;
  final String bio;
  final String avatarBase64; // Foto profil terkompresi (maks lebar 300px, quality ~65)
  final String avatarPreset; // '' | 'helmet_red' | 'helmet_orange' | 'helmet_gold' | 'helmet_blue' | 'flag'
  final String coverBase64; // Foto latar belakang profil terkompresi (maks lebar 720px, quality ~60)
  final String coverPreset; // 'dual_grid' | 'night_carbon' | 'f1_crimson' | 'motogp_sunset' | 'checkered_paddock'
  final String favoriteF1Driver;
  final String favoriteF1Team;
  final String favoriteMotoRider;
  final String favoriteMotoTeam;
  final String defaultSeries; // 'Formula 1' | 'MotoGP'
  final String timezone; // 'WIB' | 'WITA' | 'WIT'
  final String speedUnit; // 'km/h' | 'mph'
  final String language; // 'en' | 'id'
  final String appearance; // 'midnight_navy' | 'amoled_black' | 'light_paddock'
  final String fontFamily; // 'inter' | 'plus_jakarta_sans' | 'barlow' | 'dm_sans' | 'space_grotesk'
  final bool raceRemindersEnabled;

  const PitWallPreferences({
    this.displayName = '',
    this.username = '',
    this.bio = '',
    this.avatarBase64 = '',
    this.avatarPreset = '',
    this.coverBase64 = '',
    this.coverPreset = 'dual_grid',
    this.favoriteF1Driver = 'Max Verstappen',
    this.favoriteF1Team = 'Oracle Red Bull Racing',
    this.favoriteMotoRider = 'Marc Márquez',
    this.favoriteMotoTeam = 'Ducati Lenovo Team',
    this.defaultSeries = 'Formula 1',
    this.timezone = 'WIB',
    this.speedUnit = 'km/h',
    this.language = 'en',
    this.appearance = 'midnight_navy',
    this.fontFamily = 'inter',
    this.raceRemindersEnabled = true,
  });

  PitWallPreferences copyWith({
    String? displayName,
    String? username,
    String? bio,
    String? avatarBase64,
    String? avatarPreset,
    String? coverBase64,
    String? coverPreset,
    String? favoriteF1Driver,
    String? favoriteF1Team,
    String? favoriteMotoRider,
    String? favoriteMotoTeam,
    String? defaultSeries,
    String? timezone,
    String? speedUnit,
    String? language,
    String? appearance,
    String? fontFamily,
    bool? raceRemindersEnabled,
  }) {
    return PitWallPreferences(
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      avatarBase64: avatarBase64 ?? this.avatarBase64,
      avatarPreset: avatarPreset ?? this.avatarPreset,
      coverBase64: coverBase64 ?? this.coverBase64,
      coverPreset: coverPreset ?? this.coverPreset,
      favoriteF1Driver: favoriteF1Driver ?? this.favoriteF1Driver,
      favoriteF1Team: favoriteF1Team ?? this.favoriteF1Team,
      favoriteMotoRider: favoriteMotoRider ?? this.favoriteMotoRider,
      favoriteMotoTeam: favoriteMotoTeam ?? this.favoriteMotoTeam,
      defaultSeries: defaultSeries ?? this.defaultSeries,
      timezone: timezone ?? this.timezone,
      speedUnit: speedUnit ?? this.speedUnit,
      language: language ?? this.language,
      appearance: appearance ?? this.appearance,
      fontFamily: fontFamily ?? this.fontFamily,
      raceRemindersEnabled: raceRemindersEnabled ?? this.raceRemindersEnabled,
    );
  }
}

class UserPreferencesService extends ChangeNotifier {
  UserPreferencesService._();

  static final UserPreferencesService instance = UserPreferencesService._();

  /// Batas aman payload dokumen Firestore (limit keras Firestore adalah 1 MB = 1.048.576 byte).
  static const int maxAvatarBase64Chars = 220000; // ~165 KB binary (300px, quality ~65)
  static const int maxCoverBase64Chars = 420000; // ~315 KB binary (720px, quality ~60)
  static const int maxDocumentPayloadBytes = 880000;

  final ValueNotifier<PitWallPreferences> notifier =
      ValueNotifier<PitWallPreferences>(const PitWallPreferences());

  PitWallPreferences get current => notifier.value;

  String? _loadedUid;
  bool _localLoaded = false;
  String? lastSyncError;

  void _emit(PitWallPreferences next) {
    notifier.value = next;
    notifyListeners();
  }

  /// Muat foto profil, My Garage & preferensi lokal dari SharedPreferences (aman Web & Android).
  Future<void> loadLocal() async {
    if (_localLoaded) return;
    _localLoaded = true;
    try {
      final sp = await SharedPreferences.getInstance();
      _emit(
        current.copyWith(
          displayName: sp.getString('pw_display_name') ?? current.displayName,
          username: sp.getString('pw_username') ?? current.username,
          bio: sp.getString('pw_bio') ?? current.bio,
          avatarBase64: sp.getString('pw_avatar_b64') ?? current.avatarBase64,
          avatarPreset:
              sp.getString('pw_avatar_preset') ?? current.avatarPreset,
          coverBase64: sp.getString('pw_cover_b64') ?? current.coverBase64,
          coverPreset: sp.getString('pw_cover_preset') ?? current.coverPreset,
          favoriteF1Driver:
              sp.getString('pw_fav_f1_driver') ?? current.favoriteF1Driver,
          favoriteF1Team:
              sp.getString('pw_fav_f1_team') ?? current.favoriteF1Team,
          favoriteMotoRider:
              sp.getString('pw_fav_moto_rider') ?? current.favoriteMotoRider,
          favoriteMotoTeam:
              sp.getString('pw_fav_moto_team') ?? current.favoriteMotoTeam,
          defaultSeries:
              sp.getString('pw_default_series') ?? current.defaultSeries,
          timezone: sp.getString('pw_timezone') ?? current.timezone,
          speedUnit: sp.getString('pw_speed_unit') ?? current.speedUnit,
          language: sp.getString('pw_language') ?? current.language,
          appearance: sp.getString('pw_appearance') ?? current.appearance,
          fontFamily: sp.getString('pw_font_family') ?? current.fontFamily,
          raceRemindersEnabled:
              sp.getBool('pw_race_reminders') ?? current.raceRemindersEnabled,
        ),
      );
    } catch (_) {}
  }

  /// Kirim seluruh field aktif profil & preferensi ke Firestore `users/{uid}`
  /// menggunakan `SetOptions(merge: true)` dengan pengaman batas 1 MB dokumen.
  Future<void> syncProfileToFirestore(String uid) async {
    if (!FirebaseBootstrap.isInitialized || uid.isEmpty) return;

    final p = current;
    final authName = (FirebaseAuth.instance.currentUser?.displayName ?? '').trim();
    final resolvedDisplayName =
        p.displayName.trim().isNotEmpty ? p.displayName.trim() : authName;

    if (p.avatarBase64.length > maxAvatarBase64Chars) {
      throw const ProfileSyncException(
        'Ukuran foto profil terlalu besar untuk Firestore (maks ~160KB). Pilih foto lain.',
        code: 'avatar-too-large',
      );
    }
    if (p.coverBase64.length > maxCoverBase64Chars) {
      throw const ProfileSyncException(
        'Ukuran foto latar terlalu besar untuk Firestore (maks ~300KB). Pilih foto lain.',
        code: 'cover-too-large',
      );
    }

    final estimatedBytes = p.avatarBase64.length +
        p.coverBase64.length +
        resolvedDisplayName.length +
        p.username.length +
        p.bio.length +
        2048;
    if (estimatedBytes > maxDocumentPayloadBytes) {
      throw const ProfileSyncException(
        'Total ukuran data profil mendekati batas 1 MB Firestore. Perkecil foto profil atau latar.',
        code: 'payload-too-large',
      );
    }

    final payload = <String, dynamic>{
      'displayName': resolvedDisplayName,
      'name': resolvedDisplayName,
      'username': p.username.trim().toLowerCase(),
      'bio': p.bio.trim(),
      'avatarBase64': p.avatarBase64,
      'avatarPreset': p.avatarPreset,
      'coverBase64': p.coverBase64,
      'coverPreset': p.coverPreset,
      'favoriteF1': <String, dynamic>{
        'driver': p.favoriteF1Driver,
        'team': p.favoriteF1Team,
      },
      'favoriteMotoGP': <String, dynamic>{
        'rider': p.favoriteMotoRider,
        'team': p.favoriteMotoTeam,
      },
      'favoriteF1Driver': p.favoriteF1Driver,
      'favoriteF1Team': p.favoriteF1Team,
      'favoriteMotoRider': p.favoriteMotoRider,
      'favoriteMotoTeam': p.favoriteMotoTeam,
      'languageCode': p.language,
      'language': p.language,
      'defaultSeries': p.defaultSeries,
      'timezone': p.timezone,
      'speedUnit': p.speedUnit,
      'appearance': p.appearance,
      'fontFamily': p.fontFamily,
      'raceRemindersEnabled': p.raceRemindersEnabled,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set(payload, SetOptions(merge: true));
      _loadedUid = uid;
      lastSyncError = null;
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('[UserPreferencesService] Sync error: ${e.code} - ${e.message}');
      }
      final msg = _mapFirestoreError(e);
      lastSyncError = msg;
      throw ProfileSyncException(msg, code: e.code);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[UserPreferencesService] Sync error: $e');
      }
      final msg = 'Gagal menyinkronkan profil ke Firestore: $e';
      lastSyncError = msg;
      throw ProfileSyncException(
        msg,
        code: 'unknown',
      );
    }
  }

  /// Muat seluruh profil & preferensi dari Firestore `users/{uid}`.
  /// Jika dokumen ada, timpa cache lokal (`SharedPreferences`) lalu panggil `notifyListeners()`.
  Future<void> loadProfileFromFirestore(
    String uid, {
    bool force = false,
    bool throwOnError = false,
  }) async {
    await loadLocal();
    if (!FirebaseBootstrap.isInitialized || uid.isEmpty) return;
    if (!force && _loadedUid == uid) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (!doc.exists) {
        _loadedUid = uid;
        return;
      }
      final data = doc.data() ?? const <String, dynamic>{};

      final favF1Map = data['favoriteF1'] is Map
          ? Map<String, dynamic>.from(data['favoriteF1'] as Map)
          : null;
      final favMotoMap = data['favoriteMotoGP'] is Map
          ? Map<String, dynamic>.from(data['favoriteMotoGP'] as Map)
          : null;

      final rawF1Driver = (favF1Map?['driver'] as String?) ??
          (data['favoriteF1'] is String ? data['favoriteF1'] as String : null) ??
          (data['favoriteF1Driver'] as String?) ??
          '';
      final rawF1Team = (favF1Map?['team'] as String?) ??
          (data['favoriteF1Team'] as String?) ??
          '';
      final rawMotoRider = (favMotoMap?['rider'] as String?) ??
          (favMotoMap?['driver'] as String?) ??
          (data['favoriteMotoGP'] is String
              ? data['favoriteMotoGP'] as String
              : null) ??
          (data['favoriteMotoRider'] as String?) ??
          '';
      final rawMotoTeam = (favMotoMap?['team'] as String?) ??
          (data['favoriteMotoTeam'] as String?) ??
          '';

      final rawDisplayName = (data['displayName'] as String?)?.trim().isNotEmpty == true
          ? (data['displayName'] as String).trim()
          : ((data['name'] as String?) ?? '').trim();

      final rawLanguage =
          (data['languageCode'] as String?)?.trim().isNotEmpty == true
              ? (data['languageCode'] as String).trim()
              : ((data['language'] as String?) ?? '').trim();

      final hasUsername = data.containsKey('username');
      final hasBio = data.containsKey('bio');
      final hasAvatarB64 = data.containsKey('avatarBase64');
      final hasAvatarPreset = data.containsKey('avatarPreset');
      final hasCoverB64 = data.containsKey('coverBase64');
      final hasCoverPreset = data.containsKey('coverPreset');

      final merged = current.copyWith(
        displayName: rawDisplayName.isNotEmpty ? rawDisplayName : null,
        username: hasUsername
            ? ((data['username'] as String?) ?? '').trim().toLowerCase()
            : null,
        bio: hasBio ? ((data['bio'] as String?) ?? '').trim() : null,
        avatarBase64: hasAvatarB64
            ? ((data['avatarBase64'] as String?) ?? '').trim()
            : null,
        avatarPreset: hasAvatarPreset
            ? ((data['avatarPreset'] as String?) ?? '').trim()
            : null,
        coverBase64: hasCoverB64
            ? ((data['coverBase64'] as String?) ?? '').trim()
            : null,
        coverPreset: hasCoverPreset &&
                ((data['coverPreset'] as String?) ?? '').trim().isNotEmpty
            ? (data['coverPreset'] as String).trim()
            : null,
        favoriteF1Driver: rawF1Driver.trim().isNotEmpty
            ? rawF1Driver.split('•').first.trim()
            : null,
        favoriteF1Team: rawF1Team.trim().isNotEmpty ? rawF1Team.trim() : null,
        favoriteMotoRider: rawMotoRider.trim().isNotEmpty
            ? rawMotoRider.split('•').first.trim()
            : null,
        favoriteMotoTeam:
            rawMotoTeam.trim().isNotEmpty ? rawMotoTeam.trim() : null,
        defaultSeries:
            (data['defaultSeries'] as String?)?.trim().isNotEmpty == true
                ? (data['defaultSeries'] as String).trim()
                : null,
        timezone: (data['timezone'] as String?)?.trim().isNotEmpty == true
            ? (data['timezone'] as String).trim()
            : null,
        speedUnit: (data['speedUnit'] as String?)?.trim().isNotEmpty == true
            ? (data['speedUnit'] as String).trim()
            : null,
        language: rawLanguage.isNotEmpty ? rawLanguage : null,
        appearance: (data['appearance'] as String?)?.trim().isNotEmpty == true
            ? (data['appearance'] as String).trim()
            : null,
        fontFamily: (data['fontFamily'] as String?)?.trim().isNotEmpty == true
            ? (data['fontFamily'] as String).trim()
            : null,
        raceRemindersEnabled: data['raceRemindersEnabled'] is bool
            ? data['raceRemindersEnabled'] as bool
            : null,
      );

      await _persistLocal(merged);
      _emit(merged);
      _loadedUid = uid;
      lastSyncError = null;
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('[UserPreferencesService] Load error: ${e.code} - ${e.message}');
      }
      final msg = _mapFirestoreError(e);
      lastSyncError = msg;
      if (throwOnError) {
        throw ProfileSyncException(msg, code: e.code);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[UserPreferencesService] Load error: $e');
      }
      final msg = 'Gagal memuat profil dari Firestore: $e';
      lastSyncError = msg;
      if (throwOnError) {
        throw ProfileSyncException(
          msg,
          code: 'unknown',
        );
      }
    }
  }

  /// Alias kompatibel ke [loadProfileFromFirestore].
  Future<void> syncFromFirestore(String uid, {bool force = false}) =>
      loadProfileFromFirestore(uid, force: force);

  Future<void> _persistLocal(PitWallPreferences p) async {
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setString('pw_display_name', p.displayName);
      await sp.setString('pw_username', p.username);
      await sp.setString('pw_bio', p.bio);
      await sp.setString('pw_avatar_b64', p.avatarBase64);
      await sp.setString('pw_avatar_preset', p.avatarPreset);
      await sp.setString('pw_cover_b64', p.coverBase64);
      await sp.setString('pw_cover_preset', p.coverPreset);
      await sp.setString('pw_fav_f1_driver', p.favoriteF1Driver);
      await sp.setString('pw_fav_f1_team', p.favoriteF1Team);
      await sp.setString('pw_fav_moto_rider', p.favoriteMotoRider);
      await sp.setString('pw_fav_moto_team', p.favoriteMotoTeam);
      await sp.setString('pw_default_series', p.defaultSeries);
      await sp.setString('pw_timezone', p.timezone);
      await sp.setString('pw_speed_unit', p.speedUnit);
      await sp.setString('pw_language', p.language);
      await sp.setString('pw_appearance', p.appearance);
      await sp.setString('pw_font_family', p.fontFamily);
      await sp.setBool('pw_race_reminders', p.raceRemindersEnabled);
    } catch (_) {}
  }

  /// Helper mengembalikan nama tampilan font untuk UI.
  static String fontDisplayName(String fontKey) {
    for (final opt in kPitWallFontOptions) {
      if (opt.key == fontKey) return opt.label;
    }
    return 'Inter';
  }

  /// Helper mengembalikan `TextTheme` Flutter dengan `fontFamily` GoogleFonts sesuai pilihan aktif.
  static TextTheme textThemeFor(String fontKey, [TextTheme? base]) {
    final resolvedBase = base ?? const TextTheme();
    final family = textStyleFor(fontKey).fontFamily;
    return resolvedBase.apply(fontFamily: family);
  }

  /// Helper mengembalikan `TextStyle` GoogleFonts sesuai pilihan `fontFamily`.
  static TextStyle textStyleFor(
    String fontKey, {
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    double? letterSpacing,
    double? height,
  }) {
    switch (fontKey) {
      case 'plus_jakarta_sans':
        return GoogleFonts.plusJakartaSans(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          letterSpacing: letterSpacing,
          height: height,
        );
      case 'barlow':
        return GoogleFonts.barlow(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          letterSpacing: letterSpacing,
          height: height,
        );
      case 'dm_sans':
        return GoogleFonts.dmSans(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          letterSpacing: letterSpacing,
          height: height,
        );
      case 'space_grotesk':
        return GoogleFonts.spaceGrotesk(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          letterSpacing: letterSpacing,
          height: height,
        );
      default:
        return GoogleFonts.inter(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          letterSpacing: letterSpacing,
          height: height,
        );
    }
  }

  void resetLoadedUser() {
    _loadedUid = null;
    final cleared = current.copyWith(
      displayName: '',
      username: '',
      bio: '',
      avatarBase64: '',
      avatarPreset: '',
      coverBase64: '',
      coverPreset: 'dual_grid',
    );
    _emit(cleared);
    _persistLocal(cleared);
  }

  /// Simpan satu atau beberapa preferensi ke memori + SharedPreferences,
  /// lalu sinkronkan penuh ke Cloud Firestore jika [uid] tersedia dan [syncToCloud] aktif.
  ///
  /// Melempar [ProfileSyncException] bila sinkronisasi ke Firestore gagal.
  Future<void> update({
    String? uid,
    String? displayName,
    String? username,
    String? bio,
    String? avatarBase64,
    String? avatarPreset,
    String? coverBase64,
    String? coverPreset,
    String? favoriteF1Driver,
    String? favoriteF1Team,
    String? favoriteMotoRider,
    String? favoriteMotoTeam,
    String? defaultSeries,
    String? timezone,
    String? speedUnit,
    String? language,
    String? appearance,
    String? fontFamily,
    bool? raceRemindersEnabled,
    bool syncToCloud = true,
  }) async {
    final updated = current.copyWith(
      displayName: displayName,
      username: username,
      bio: bio,
      avatarBase64: avatarBase64,
      avatarPreset: avatarPreset,
      coverBase64: coverBase64,
      coverPreset: coverPreset,
      favoriteF1Driver: favoriteF1Driver,
      favoriteF1Team: favoriteF1Team,
      favoriteMotoRider: favoriteMotoRider,
      favoriteMotoTeam: favoriteMotoTeam,
      defaultSeries: defaultSeries,
      timezone: timezone,
      speedUnit: speedUnit,
      language: language,
      appearance: appearance,
      fontFamily: fontFamily,
      raceRemindersEnabled: raceRemindersEnabled,
    );
    _emit(updated);
    await _persistLocal(updated);

    if (!syncToCloud ||
        !FirebaseBootstrap.isInitialized ||
        uid == null ||
        uid.isEmpty) {
      return;
    }

    await syncProfileToFirestore(uid);
  }

  String _mapFirestoreError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Gagal sinkronisasi: akses Firestore ditolak (permission-denied). Periksa Firestore Security Rules.';
      case 'unavailable':
      case 'network-request-failed':
        return 'Perangkat sedang offline atau Firestore tidak terjangkau. Data baru tersimpan lokal.';
      case 'unauthenticated':
        return 'Sesi login tidak valid. Silakan masuk ulang untuk sinkronisasi ke cloud.';
      case 'invalid-argument':
        return 'Data profil melebihi batas dokumen Firestore (1 MB). Perkecil ukuran foto.';
      default:
        final detail = (e.message != null && e.message!.trim().isNotEmpty)
            ? e.message!.trim()
            : 'Terjadi kesalahan saat menyinkronkan data.';
        return 'Gagal sinkronisasi ke Firestore: $detail [${e.code}]';
    }
  }
}
