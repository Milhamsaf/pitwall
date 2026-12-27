import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'firebase_bootstrap.dart';

/// Model postingan komunitas PitWall di Firestore (`community_posts`).
class CommunityPost {
  final String id;
  final String authorUid;
  final String authorName;
  final String authorUsername;
  final String authorAvatar; // base64 | 'preset:<key>' | ''
  final String series; // 'F1' | 'MotoGP' | 'General'
  final String content;
  final String? imageBase64;
  final List<String> likedBy;
  final int commentCount;
  final DateTime createdAt;
  final bool isStarter;

  const CommunityPost({
    required this.id,
    required this.authorUid,
    required this.authorName,
    required this.authorUsername,
    required this.authorAvatar,
    required this.series,
    required this.content,
    this.imageBase64,
    required this.likedBy,
    required this.commentCount,
    required this.createdAt,
    this.isStarter = false,
  });

  factory CommunityPost.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawLikes = data['likedBy'];
    final likes = rawLikes is List
        ? rawLikes.map((e) => e.toString()).toList()
        : const <String>[];
    final ts = data['createdAt'];
    final created = ts is Timestamp ? ts.toDate() : DateTime.now();

    return CommunityPost(
      id: doc.id,
      authorUid: (data['authorUid'] as String?) ?? '',
      authorName: (data['authorName'] as String?) ?? 'Paddock Member',
      authorUsername: (data['authorUsername'] as String?) ?? 'paddock_fan',
      authorAvatar: (data['authorAvatar'] as String?) ?? '',
      series: (data['series'] as String?) ?? 'General',
      content: (data['content'] as String?) ?? '',
      imageBase64: (data['imageBase64'] as String?)?.isNotEmpty == true
          ? data['imageBase64'] as String
          : null,
      likedBy: likes,
      commentCount: (data['commentCount'] as num?)?.toInt() ?? 0,
      createdAt: created,
    );
  }

  CommunityPost copyWith({
    List<String>? likedBy,
    int? commentCount,
  }) {
    return CommunityPost(
      id: id,
      authorUid: authorUid,
      authorName: authorName,
      authorUsername: authorUsername,
      authorAvatar: authorAvatar,
      series: series,
      content: content,
      imageBase64: imageBase64,
      likedBy: likedBy ?? this.likedBy,
      commentCount: commentCount ?? this.commentCount,
      createdAt: createdAt,
      isStarter: isStarter,
    );
  }
}

/// Model komentar di subkoleksi `community_posts/{postId}/comments`.
class CommunityComment {
  final String id;
  final String authorUid;
  final String authorName;
  final String authorUsername;
  final String authorAvatar;
  final String text;
  final DateTime createdAt;

  const CommunityComment({
    required this.id,
    required this.authorUid,
    required this.authorName,
    required this.authorUsername,
    required this.authorAvatar,
    required this.text,
    required this.createdAt,
  });

  factory CommunityComment.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final ts = data['createdAt'];
    final created = ts is Timestamp ? ts.toDate() : DateTime.now();

    return CommunityComment(
      id: doc.id,
      authorUid: (data['authorUid'] as String?) ?? '',
      authorName: (data['authorName'] as String?) ?? 'Paddock Member',
      authorUsername: (data['authorUsername'] as String?) ?? 'paddock_fan',
      authorAvatar: (data['authorAvatar'] as String?) ?? '',
      text: (data['text'] as String?) ?? '',
      createdAt: created,
    );
  }
}

/// Service Firestore untuk Paddock Community (`community_posts` + `comments`)
/// dengan fallback starter posts lokal agar feed tidak pernah kosong.
class CommunityService {
  CommunityService._();

  static final CommunityService instance = CommunityService._();

  static const String _postsCollection = 'community_posts';
  static const String _commentsSubcollection = 'comments';

  // State lokal sementara untuk interaksi like/komentar pada starter posts
  final Map<String, Set<String>> _starterLikes = {};
  final Map<String, List<CommunityComment>> _starterExtraComments = {};
  final StreamController<int> _starterTick = StreamController<int>.broadcast();

  CollectionReference<Map<String, dynamic>> get _postsRef =>
      FirebaseFirestore.instance.collection(_postsCollection);

  List<CommunityPost> starterPosts({String? seriesFilter}) {
    final now = DateTime.now();
    final base = <CommunityPost>[
      CommunityPost(
        id: 'starter_f1_2026',
        authorUid: 'pitwall_official',
        authorName: 'PitWall Telemetry Desk',
        authorUsername: 'pitwall_hq',
        authorAvatar: 'preset:helmet_red',
        series: 'F1',
        content:
            'Musim Formula 1 2026 resmi ditutup! Menurut kalian siapa pembalap dengan performa paling konsisten musim ini, dan tim mana yang bakal mendominasi 2027? 🏎️🔥',
        likedBy: const ['fan_1', 'fan_2', 'fan_3', 'fan_4', 'fan_5'],
        commentCount: 2,
        createdAt: now.subtract(const Duration(hours: 2)),
        isStarter: true,
      ),
      CommunityPost(
        id: 'starter_motogp_2026',
        authorUid: 'paddock_rider_id',
        authorName: 'Raka Pratama',
        authorUsername: 'rakapaddock93',
        authorAvatar: 'preset:helmet_orange',
        series: 'MotoGP',
        content:
            'Marc Márquez + Ducati Lenovo benar-benar unstoppable di 2026 (459 PTS), tapi duel lawan Aprilia (Bezzecchi & Martín) di paruh akhir musim gila banget serunya! 🏍️💨',
        likedBy: const ['fan_1', 'fan_2', 'fan_3', 'fan_4'],
        commentCount: 1,
        createdAt: now.subtract(const Duration(hours: 5)),
        isStarter: true,
      ),
      CommunityPost(
        id: 'starter_general_tracks',
        authorUid: 'track_explorer',
        authorName: 'Nadia Kusuma',
        authorUsername: 'nadiacircuit',
        authorAvatar: 'preset:flag',
        series: 'General',
        content:
            'Kalau cuma boleh nonton langsung 1 sirkuit di 2027: Suzuka, Monaco, Mugello, atau Mandalika? Drop pilihan kalian di komentar! 🏁',
        likedBy: const ['fan_1', 'fan_2', 'fan_3'],
        commentCount: 1,
        createdAt: now.subtract(const Duration(hours: 11)),
        isStarter: true,
      ),
      CommunityPost(
        id: 'starter_f1_strategy',
        authorUid: 'aero_analyst',
        authorName: 'Dimas Aero',
        authorUsername: 'dimas_f1tech',
        authorAvatar: 'preset:helmet_blue',
        series: 'F1',
        content:
            'Undercut + manajemen ban medium di stint kedua masih jadi penentu podium musim ini. Siap-siap tunggu tes pramusim 2027! 📊',
        likedBy: const ['fan_1', 'fan_2'],
        commentCount: 0,
        createdAt: now.subtract(const Duration(days: 1)),
        isStarter: true,
      ),
    ];

    final hydrated = base.map((p) {
      final extraLikes = _starterLikes[p.id];
      final extraComments = _starterExtraComments[p.id];
      List<String> mergedLikes = List<String>.from(p.likedBy);
      if (extraLikes != null) {
        for (final uid in extraLikes) {
          if (mergedLikes.contains(uid)) {
            mergedLikes.remove(uid);
          } else {
            mergedLikes.add(uid);
          }
        }
      }
      return p.copyWith(
        likedBy: mergedLikes,
        commentCount: p.commentCount + (extraComments?.length ?? 0),
      );
    }).toList();

    return _applyFilter(hydrated, seriesFilter);
  }

  List<CommunityComment> _starterCommentsFor(String postId) {
    final now = DateTime.now();
    final defaults = <CommunityComment>[
      if (postId == 'starter_f1_2026') ...[
        CommunityComment(
          id: 'sc_1',
          authorUid: 'fan_a',
          authorName: 'Bima Motorsport',
          authorUsername: 'bima_f1',
          authorAvatar: 'preset:helmet_gold',
          text: 'Antonelli & Verstappen bikin persaingan makin panas menuju 2027!',
          createdAt: now.subtract(const Duration(hours: 1, minutes: 20)),
        ),
        CommunityComment(
          id: 'sc_2',
          authorUid: 'fan_b',
          authorName: 'Tifosi Nusantara',
          authorUsername: 'forza_scuderia',
          authorAvatar: 'preset:helmet_red',
          text: 'Tetap dukung Ferrari bangkit total musim depan 🔴',
          createdAt: now.subtract(const Duration(minutes: 42)),
        ),
      ] else if (postId == 'starter_motogp_2026') ...[
        CommunityComment(
          id: 'sc_3',
          authorUid: 'fan_c',
          authorName: 'Fajar GP',
          authorUsername: 'fajargp',
          authorAvatar: 'preset:helmet_orange',
          text: 'Setuju! Aprilia konsisten banget di sirkuit teknikal tahun ini.',
          createdAt: now.subtract(const Duration(hours: 3)),
        ),
      ] else if (postId == 'starter_general_tracks') ...[
        CommunityComment(
          id: 'sc_4',
          authorUid: 'fan_d',
          authorName: 'Alya Speed',
          authorUsername: 'alyaspeed',
          authorAvatar: 'preset:flag',
          text: 'Mandalika buat MotoGP, Suzuka buat F1! Dua-duanya wajib masuk bucket list.',
          createdAt: now.subtract(const Duration(hours: 6)),
        ),
      ],
    ];
    final extra = _starterExtraComments[postId] ?? const <CommunityComment>[];
    return [...defaults, ...extra];
  }

  List<CommunityPost> _applyFilter(
    List<CommunityPost> posts,
    String? seriesFilter,
  ) {
    if (seriesFilter == null ||
        seriesFilter.isEmpty ||
        seriesFilter.toLowerCase() == 'all') {
      return posts;
    }
    final norm = seriesFilter.toLowerCase();
    return posts.where((p) {
      final s = p.series.toLowerCase();
      if (norm == 'formula 1' || norm == 'f1') return s == 'f1';
      if (norm == 'motogp') return s == 'motogp';
      return s == norm;
    }).toList();
  }

  /// Stream postingan komunitas real-time dari Firestore (dengan fallback starter posts bila koleksi kosong).
  Stream<List<CommunityPost>> streamPosts({String? seriesFilter}) {
    if (!FirebaseBootstrap.isInitialized) {
      return _starterStream(seriesFilter: seriesFilter);
    }

    return _postsRef
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) {
        return starterPosts(seriesFilter: seriesFilter);
      }
      final posts = snap.docs.map(CommunityPost.fromDoc).toList();
      return _applyFilter(posts, seriesFilter);
    });
  }

  Stream<List<CommunityPost>> _starterStream({String? seriesFilter}) async* {
    yield starterPosts(seriesFilter: seriesFilter);
    await for (final _ in _starterTick.stream) {
      yield starterPosts(seriesFilter: seriesFilter);
    }
  }

  /// Buat postingan baru ke Firestore `community_posts`.
  Future<void> createPost({
    required String authorUid,
    required String authorName,
    required String authorUsername,
    required String authorAvatar,
    required String series,
    required String content,
    String? imageBase64,
  }) async {
    if (!FirebaseBootstrap.isInitialized) {
      throw Exception('Firebase belum aktif.');
    }
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      throw Exception('Konten postingan tidak boleh kosong.');
    }

    await _postsRef.add({
      'authorUid': authorUid,
      'authorName': authorName.trim().isNotEmpty ? authorName.trim() : 'Paddock Member',
      'authorUsername': authorUsername.trim().isNotEmpty
          ? authorUsername.trim().toLowerCase()
          : 'paddock_fan',
      'authorAvatar': authorAvatar,
      'series': series,
      'content': trimmed,
      if (imageBase64 != null && imageBase64.isNotEmpty)
        'imageBase64': imageBase64,
      'likedBy': <String>[],
      'commentCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Toggle like/unlike pada postingan.
  Future<void> toggleLike({
    required CommunityPost post,
    required String uid,
  }) async {
    if (post.isStarter) {
      final set = _starterLikes.putIfAbsent(post.id, () => <String>{});
      if (!set.add(uid)) {
        set.remove(uid);
      }
      _starterTick.add(DateTime.now().millisecondsSinceEpoch);
      return;
    }
    if (!FirebaseBootstrap.isInitialized) return;

    final docRef = _postsRef.doc(post.id);
    final isLiked = post.likedBy.contains(uid);
    try {
      await docRef.update({
        'likedBy': isLiked
            ? FieldValue.arrayRemove([uid])
            : FieldValue.arrayUnion([uid]),
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CommunityService.toggleLike] Error: $e');
      }
      rethrow;
    }
  }

  /// Hapus postingan milik sendiri.
  Future<void> deletePost(String postId) async {
    if (!FirebaseBootstrap.isInitialized) return;
    await _postsRef.doc(postId).delete();
  }

  /// Stream komentar real-time untuk sebuah postingan.
  Stream<List<CommunityComment>> streamComments(CommunityPost post) {
    if (post.isStarter || !FirebaseBootstrap.isInitialized) {
      return _starterCommentsStream(post.id);
    }

    return _postsRef
        .doc(post.id)
        .collection(_commentsSubcollection)
        .orderBy('createdAt', descending: false)
        .limit(100)
        .snapshots()
        .map((snap) => snap.docs.map(CommunityComment.fromDoc).toList());
  }

  Stream<List<CommunityComment>> _starterCommentsStream(String postId) async* {
    yield _starterCommentsFor(postId);
    await for (final _ in _starterTick.stream) {
      yield _starterCommentsFor(postId);
    }
  }

  /// Tambah komentar baru ke subkoleksi `comments` + increment `commentCount`.
  Future<void> addComment({
    required CommunityPost post,
    required String authorUid,
    required String authorName,
    required String authorUsername,
    required String authorAvatar,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    if (post.isStarter || !FirebaseBootstrap.isInitialized) {
      final list = _starterExtraComments.putIfAbsent(
        post.id,
        () => <CommunityComment>[],
      );
      list.add(
        CommunityComment(
          id: 'local_${DateTime.now().millisecondsSinceEpoch}',
          authorUid: authorUid,
          authorName: authorName,
          authorUsername: authorUsername,
          authorAvatar: authorAvatar,
          text: trimmed,
          createdAt: DateTime.now(),
        ),
      );
      _starterTick.add(DateTime.now().millisecondsSinceEpoch);
      return;
    }

    final db = FirebaseFirestore.instance;
    final postRef = _postsRef.doc(post.id);
    final commentRef = postRef.collection(_commentsSubcollection).doc();

    final batch = db.batch();
    batch.set(commentRef, {
      'authorUid': authorUid,
      'authorName': authorName.trim().isNotEmpty ? authorName.trim() : 'Paddock Member',
      'authorUsername': authorUsername.trim().isNotEmpty
          ? authorUsername.trim().toLowerCase()
          : 'paddock_fan',
      'authorAvatar': authorAvatar,
      'text': trimmed,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.update(postRef, {
      'commentCount': FieldValue.increment(1),
    });
    await batch.commit();
  }

  /// Format waktu relatif ringkas (`Baru saja`, `5m`, `2j`, `3h`).
  static String formatTimeAgo(DateTime dt, {required bool isId}) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return isId ? 'Baru saja' : 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return isId ? '${diff.inHours}j' : '${diff.inHours}h';
    if (diff.inDays < 7) return isId ? '${diff.inDays}h' : '${diff.inDays}d';
    final weeks = (diff.inDays / 7).floor();
    return isId ? '${weeks}mgg' : '${weeks}w';
  }
}
