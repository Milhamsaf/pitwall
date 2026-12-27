import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'firebase_bootstrap.dart';

/// Menyimpan pilihan My Garage (Favorit F1 & MotoGP) dan pengaturan aplikasi.
///
/// Nilai tersimpan langsung di memori (agar Guest Mode maupun saat offline tetap
/// responsif) sekaligus disinkronkan ke Firestore `users/{uid}` jika user login.
class PitWallPreferences {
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
    this.favoriteF1Driver = 'Max Verstappen',
    this.favoriteF1Team = 'Oracle Red Bull Racing',
    this.favoriteMotoRider = 'Francesco Bagnaia',
    this.favoriteMotoTeam = 'Ducati Lenovo Team',
    this.defaultSeries = 'Formula 1',
    this.timezone = 'WIB',
    this.speedUnit = 'km/h',
    this.language = 'en',
    this.appearance = 'midnight_navy',
    this.raceRemindersEnabled = true,
  });

  PitWallPreferences copyWith({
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

  /// Muat preferensi tersimpan dari dokumen `users/{uid}` bila user sudah login.
  Future<void> syncFromFirestore(String uid) async {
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

      notifier.value = current.copyWith(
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
      _loadedUid = uid;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[UserPreferencesService] Load error: $e');
      }
    }
  }

  void resetLoadedUser() {
    _loadedUid = null;
  }

  /// Simpan satu atau beberapa preferensi ke memori dan (jika login) ke Firestore.
  Future<void> update({
    String? uid,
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
    notifier.value = current.copyWith(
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

    if (!FirebaseBootstrap.isInitialized || uid == null || uid.isEmpty) {
      return;
    }

    final updates = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };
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
