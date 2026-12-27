import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_bootstrap.dart';

/// Menyimpan pilihan My Garage, profil lokal (username, bio, foto profil base64/preset),
/// dan pengaturan aplikasi secara persisten di SharedPreferences + Firestore `users/{uid}`.
class PitWallPreferences {
  final String username;
  final String bio;
  final String avatarBase64; // Foto profil terkompresi (tanpa perlu Firebase Storage)
  final String avatarPreset; // '' | 'helmet_red' | 'helmet_orange' | 'helmet_gold' | 'helmet_blue' | 'flag'
  final String favoriteF1Driver;
  final String favoriteF1Team;
  final String favoriteMotoRider;
  final String favoriteMotoTeam;
  final String defaultSeries; // 'Formula 1' | 'MotoGP'
  final String timezone; // 'WIB' | 'WITA' | 'WIT'
  final String speedUnit; // 'km/h' | 'mph'
  final String language; // 'en' | 'id'
  final String appearance; // 'midnight_navy' | 'amoled_black' | 'light_paddock'
  final bool raceRemindersEnabled;

  const PitWallPreferences({
    this.username = '',
    this.bio = '',
    this.avatarBase64 = '',
    this.avatarPreset = '',
    this.favoriteF1Driver = 'Max Verstappen',
    this.favoriteF1Team = 'Oracle Red Bull Racing',
    this.favoriteMotoRider = 'Marc Márquez',
    this.favoriteMotoTeam = 'Ducati Lenovo Team',
    this.defaultSeries = 'Formula 1',
    this.timezone = 'WIB',
    this.speedUnit = 'km/h',
    this.language = 'en',
    this.appearance = 'midnight_navy',
    this.raceRemindersEnabled = true,
  });

  PitWallPreferences copyWith({
    String? username,
    String? bio,
    String? avatarBase64,
    String? avatarPreset,
    String? favoriteF1Driver,
    String? favoriteF1Team,
    String? favoriteMotoRider,
    String? favoriteMotoTeam,
    String? defaultSeries,
    String? timezone,
    String? speedUnit,
    String? language,
    String? appearance,
    bool? raceRemindersEnabled,
  }) {
    return PitWallPreferences(
      username: username ?? this.username,
      bio: bio ?? this.bio,
      avatarBase64: avatarBase64 ?? this.avatarBase64,
      avatarPreset: avatarPreset ?? this.avatarPreset,
      favoriteF1Driver: favoriteF1Driver ?? this.favoriteF1Driver,
      favoriteF1Team: favoriteF1Team ?? this.favoriteF1Team,
      favoriteMotoRider: favoriteMotoRider ?? this.favoriteMotoRider,
      favoriteMotoTeam: favoriteMotoTeam ?? this.favoriteMotoTeam,
      defaultSeries: defaultSeries ?? this.defaultSeries,
      timezone: timezone ?? this.timezone,
      speedUnit: speedUnit ?? this.speedUnit,
      language: language ?? this.language,
      appearance: appearance ?? this.appearance,
      raceRemindersEnabled: raceRemindersEnabled ?? this.raceRemindersEnabled,
    );
  }
}

class UserPreferencesService {
  UserPreferencesService._();

  static final UserPreferencesService instance = UserPreferencesService._();

  final ValueNotifier<PitWallPreferences> notifier =
      ValueNotifier<PitWallPreferences>(const PitWallPreferences());

  PitWallPreferences get current => notifier.value;

  String? _loadedUid;
  bool _localLoaded = false;

  /// Muat foto profil & preferensi lokal dari SharedPreferences (aman Web & Android).
  Future<void> loadLocal() async {
    if (_localLoaded) return;
    _localLoaded = true;
    try {
      final sp = await SharedPreferences.getInstance();
      notifier.value = current.copyWith(
        username: sp.getString('pw_username') ?? current.username,
        bio: sp.getString('pw_bio') ?? current.bio,
        avatarBase64: sp.getString('pw_avatar_b64') ?? current.avatarBase64,
        avatarPreset: sp.getString('pw_avatar_preset') ?? current.avatarPreset,
        defaultSeries: sp.getString('pw_default_series') ?? current.defaultSeries,
        language: sp.getString('pw_language') ?? current.language,
        appearance: sp.getString('pw_appearance') ?? current.appearance,
      );
    } catch (_) {}
  }

  /// Muat preferensi tersimpan dari dokumen `users/{uid}` bila user sudah login.
  Future<void> syncFromFirestore(String uid) async {
    await loadLocal();
    if (!FirebaseBootstrap.isInitialized || uid.isEmpty) return;
    if (_loadedUid == uid) return;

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
      final rawF1Driver = (data['favoriteF1Driver'] as String?) ?? '';
      final rawMotoRider = (data['favoriteMotoRider'] as String?) ?? '';

      final merged = current.copyWith(
        username: (data['username'] as String?)?.trim().isNotEmpty == true
            ? (data['username'] as String).trim()
            : null,
        bio: (data['bio'] as String?)?.trim().isNotEmpty == true
            ? (data['bio'] as String).trim()
            : null,
        avatarBase64:
            (data['avatarBase64'] as String?)?.trim().isNotEmpty == true
                ? (data['avatarBase64'] as String).trim()
                : null,
        avatarPreset:
            (data['avatarPreset'] as String?)?.trim().isNotEmpty == true
                ? (data['avatarPreset'] as String).trim()
                : null,
        favoriteF1Driver: rawF1Driver.isNotEmpty
            ? rawF1Driver.split('•').first.trim()
            : null,
        favoriteF1Team: (data['favoriteF1Team'] as String?)?.trim().isNotEmpty ==
                true
            ? (data['favoriteF1Team'] as String).trim()
            : null,
        favoriteMotoRider: rawMotoRider.isNotEmpty
            ? rawMotoRider.split('•').first.trim()
            : null,
        favoriteMotoTeam:
            (data['favoriteMotoTeam'] as String?)?.trim().isNotEmpty == true
                ? (data['favoriteMotoTeam'] as String).trim()
                : null,
        defaultSeries: (data['defaultSeries'] as String?)?.trim().isNotEmpty ==
                true
            ? (data['defaultSeries'] as String).trim()
            : null,
        timezone: (data['timezone'] as String?)?.trim().isNotEmpty == true
            ? (data['timezone'] as String).trim()
            : null,
        speedUnit: (data['speedUnit'] as String?)?.trim().isNotEmpty == true
            ? (data['speedUnit'] as String).trim()
            : null,
        language: (data['language'] as String?)?.trim().isNotEmpty == true
            ? (data['language'] as String).trim()
            : null,
        appearance: (data['appearance'] as String?)?.trim().isNotEmpty == true
            ? (data['appearance'] as String).trim()
            : null,
        raceRemindersEnabled: data['raceRemindersEnabled'] is bool
            ? data['raceRemindersEnabled'] as bool
            : null,
      );
      notifier.value = merged;
      await _persistLocal(merged);
      _loadedUid = uid;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[UserPreferencesService] Load error: $e');
      }
    }
  }

  Future<void> _persistLocal(PitWallPreferences p) async {
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setString('pw_username', p.username);
      await sp.setString('pw_bio', p.bio);
      await sp.setString('pw_avatar_b64', p.avatarBase64);
      await sp.setString('pw_avatar_preset', p.avatarPreset);
      await sp.setString('pw_default_series', p.defaultSeries);
      await sp.setString('pw_language', p.language);
      await sp.setString('pw_appearance', p.appearance);
    } catch (_) {}
  }

  void resetLoadedUser() {
    _loadedUid = null;
  }

  /// Simpan satu atau beberapa preferensi ke memori, SharedPreferences, dan Firestore.
  Future<void> update({
    String? uid,
    String? username,
    String? bio,
    String? avatarBase64,
    String? avatarPreset,
    String? favoriteF1Driver,
    String? favoriteF1Team,
    String? favoriteMotoRider,
    String? favoriteMotoTeam,
    String? defaultSeries,
    String? timezone,
    String? speedUnit,
    String? language,
    String? appearance,
    bool? raceRemindersEnabled,
  }) async {
    final updated = current.copyWith(
      username: username,
      bio: bio,
      avatarBase64: avatarBase64,
      avatarPreset: avatarPreset,
      favoriteF1Driver: favoriteF1Driver,
      favoriteF1Team: favoriteF1Team,
      favoriteMotoRider: favoriteMotoRider,
      favoriteMotoTeam: favoriteMotoTeam,
      defaultSeries: defaultSeries,
      timezone: timezone,
      speedUnit: speedUnit,
      language: language,
      appearance: appearance,
      raceRemindersEnabled: raceRemindersEnabled,
    );
    notifier.value = updated;
    await _persistLocal(updated);

    if (!FirebaseBootstrap.isInitialized || uid == null || uid.isEmpty) {
      return;
    }

    final updates = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (username != null) updates['username'] = username.trim().toLowerCase();
    if (bio != null) updates['bio'] = bio.trim();
    if (avatarBase64 != null) updates['avatarBase64'] = avatarBase64;
    if (avatarPreset != null) updates['avatarPreset'] = avatarPreset;
    if (favoriteF1Driver != null) {
      updates['favoriteF1Driver'] = favoriteF1Driver;
    }
    if (favoriteF1Team != null) {
      updates['favoriteF1Team'] = favoriteF1Team;
    }
    if (favoriteMotoRider != null) {
      updates['favoriteMotoRider'] = favoriteMotoRider;
    }
    if (favoriteMotoTeam != null) {
      updates['favoriteMotoTeam'] = favoriteMotoTeam;
    }
    if (defaultSeries != null) updates['defaultSeries'] = defaultSeries;
    if (timezone != null) updates['timezone'] = timezone;
    if (speedUnit != null) updates['speedUnit'] = speedUnit;
    if (language != null) updates['language'] = language;
    if (appearance != null) updates['appearance'] = appearance;
    if (raceRemindersEnabled != null) {
      updates['raceRemindersEnabled'] = raceRemindersEnabled;
    }

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set(updates, SetOptions(merge: true));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[UserPreferencesService] Save error: $e');
      }
    }
  }
}
