import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/news_article.dart';
import '../models/race_event.dart';
import '../models/standing_entry.dart';
import '../models/user_profile.dart';
import 'firebase_bootstrap.dart';

class FirestoreService {
  FirestoreService._();

  static final FirestoreService instance = FirestoreService._();

  static const String usersCollection = 'users';
  static const String racesCollection = 'races';
  static const String standingsCollection = 'standings';
  static const String articlesCollection = 'articles';

  FirebaseFirestore get _db {
    if (!FirebaseBootstrap.isInitialized) {
      throw StateError(
        'Firebase belum diinisialisasi. Jalankan `flutterfire configure` terlebih dahulu.',
      );
    }
    return FirebaseFirestore.instance;
  }

  // ==================== USER PROFILE ====================

  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _db.collection(usersCollection).doc(uid).get();
    if (!doc.exists) return null;
    return UserProfile.fromFirestore(doc);
  }

  Stream<UserProfile?> watchUserProfile(String uid) {
    return _db
        .collection(usersCollection)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserProfile.fromFirestore(doc) : null);
  }

  Future<void> createUserProfile(UserProfile profile) async {
    await _db
        .collection(usersCollection)
        .doc(profile.uid)
        .set(profile.toMap(includeCreatedAt: true), SetOptions(merge: true));
  }

  Future<void> updateUserProfile({
    required String uid,
    String? name,
    String? favoriteF1Driver,
    String? favoriteMotoRider,
    bool? raceRemindersEnabled,
  }) async {
    final updates = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (name != null) updates['name'] = name.trim();
    if (favoriteF1Driver != null) {
      updates['favoriteF1Driver'] = favoriteF1Driver;
    }
    if (favoriteMotoRider != null) {
      updates['favoriteMotoRider'] = favoriteMotoRider;
    }
    if (raceRemindersEnabled != null) {
      updates['raceRemindersEnabled'] = raceRemindersEnabled;
    }
    await _db
        .collection(usersCollection)
        .doc(uid)
        .set(updates, SetOptions(merge: true));
  }

  // ==================== RACES / CALENDAR ====================

  Stream<List<RaceEvent>> watchRaces(String series) {
    return _db
        .collection(racesCollection)
        .where('series', isEqualTo: series)
        .orderBy('order')
        .snapshots()
        .map(
          (snap) => snap.docs.map(RaceEvent.fromFirestore).toList(),
        );
  }

  // ==================== STANDINGS ====================

  Stream<List<StandingEntry>> watchStandings({
    required String series,
    required String category,
  }) {
    return _db
        .collection(standingsCollection)
        .where('series', isEqualTo: series)
        .where('category', isEqualTo: category)
        .orderBy('order')
        .snapshots()
        .map(
          (snap) => snap.docs.map(StandingEntry.fromFirestore).toList(),
        );
  }

  // ==================== ARTICLES / NEWS ====================

  Stream<List<NewsArticle>> watchArticles({
    String? category,
    int? limit,
  }) {
    Query<Map<String, dynamic>> query = _db.collection(articlesCollection);
    if (category != null && category != 'All') {
      query = query.where('category', isEqualTo: category);
    }
    query = query.orderBy('publishedAt', descending: true);
    if (limit != null) {
      query = query.limit(limit);
    }
    return query.snapshots().map(
          (snap) => snap.docs.map(NewsArticle.fromFirestore).toList(),
        );
  }
}
