import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String name;
  final String email;
  final String favoriteF1Driver;
  final String favoriteMotoRider;
  final bool raceRemindersEnabled;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.favoriteF1Driver = 'Max Verstappen • VER',
    this.favoriteMotoRider = 'Francesco Bagnaia • BAG',
    this.raceRemindersEnabled = true,
    this.createdAt,
    this.updatedAt,
  });

  factory UserProfile.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return UserProfile(
      uid: doc.id,
      name: (data['name'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      favoriteF1Driver:
          (data['favoriteF1Driver'] as String?) ?? 'Max Verstappen • VER',
      favoriteMotoRider:
          (data['favoriteMotoRider'] as String?) ?? 'Francesco Bagnaia • BAG',
      raceRemindersEnabled: (data['raceRemindersEnabled'] as bool?) ?? true,
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
    );
  }

  Map<String, dynamic> toMap({bool includeCreatedAt = false}) {
    final map = <String, dynamic>{
      'name': name,
      'email': email,
      'favoriteF1Driver': favoriteF1Driver,
      'favoriteMotoRider': favoriteMotoRider,
      'raceRemindersEnabled': raceRemindersEnabled,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (includeCreatedAt) {
      map['createdAt'] = FieldValue.serverTimestamp();
    }
    return map;
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? favoriteF1Driver,
    String? favoriteMotoRider,
    bool? raceRemindersEnabled,
  }) {
    return UserProfile(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      favoriteF1Driver: favoriteF1Driver ?? this.favoriteF1Driver,
      favoriteMotoRider: favoriteMotoRider ?? this.favoriteMotoRider,
      raceRemindersEnabled: raceRemindersEnabled ?? this.raceRemindersEnabled,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static DateTime? _parseTimestamp(Object? value) {
    if (value is Timestamp) return value.toDate();
    return null;
  }
}
