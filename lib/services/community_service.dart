import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/community_post.dart';
import 'firebase_bootstrap.dart';

export '../models/community_post.dart';

/// Service Cloud Firestore real-time untuk Paddock Community
/// (`community_posts` & subkoleksi `community_posts/{postId}/comments`).
///
/// Seluruh operasi CRUD langsung terhubung ke Cloud Firestore tanpa fallback
/// diam-diam ke data lokal/dummy.
class CommunityService {
  CommunityService._();

  static final CommunityService instance = CommunityService._();

  static const String _postsCollection = 'community_posts';
  static const String _commentsSubcollection = 'comments';

  FirebaseFirestore get _db {
    if (!FirebaseBootstrap.isInitialized) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'firebase-not-initialized',
        message: 'Firebase belum diinisialisasi. Periksa konfigurasi Firebase.',
      );
    }
    return FirebaseFirestore.instance;
  }

  CollectionReference<Map<String, dynamic>> get _postsRef =>
      _db.collection(_postsCollection);

  User _requireAuthUser() {
    if (!FirebaseBootstrap.isInitialized) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'firebase-not-initialized',
        message: 'Firebase belum diinisialisasi. Periksa konfigurasi Firebase.',
      );
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unauthenticated',
        message: 'Silakan login terlebih dahulu untuk melakukan aksi ini.',
      );
    }
    return user;
  }

  static String _normalizeUsername(String raw) {
    final cleaned =
        raw.trim().replaceFirst(RegExp(r'^@+'), '').trim().toLowerCase();
    return cleaned.isNotEmpty ? cleaned : 'paddock_fan';
  }

  /// Normalisasi nilai field `series` ke huruf kecil (`'f1'` | `'motogp'` | `'general'`).
  static String _normalizeSeriesField(String raw) {
    final lower = raw.trim().toLowerCase();
    if (lower == 'f1' || lower == 'formula 1' || lower == 'formula1') {
      return 'f1';
    }
    if (lower == 'motogp' || lower == 'moto gp') {
      return 'motogp';
    }
    return 'general';
  }

  /// Filter daftar postingan berdasarkan kategori/seri (`All`, `F1`, `MotoGP`, `General`).
  /// Menangani postingan lama yang belum memiliki field `series` secara aman
  /// (fallback deteksi `category` atau tag `#f1` / `#motogp` di konten).
  static List<CommunityPost> filterPosts(
    List<CommunityPost> posts,
    String? seriesFilter,
  ) {
    if (seriesFilter == null ||
        seriesFilter.isEmpty ||
        seriesFilter.toLowerCase() == 'all') {
      return posts;
    }
    final norm = _normalizeSeriesField(seriesFilter);
    return posts.where((p) {
      final postSeries = _normalizeSeriesField(p.category);
      if (postSeries == norm) return true;
      // Fallback deteksi tag pada postingan lama bertipe General
      if (postSeries == 'general') {
        final lowerContent = p.content.toLowerCase();
        if (norm == 'f1') {
          return lowerContent.contains('#f1') ||
              lowerContent.contains('formula 1');
        }
        if (norm == 'motogp') {
          return lowerContent.contains('#motogp') ||
              lowerContent.contains('motogp');
        }
      }
      return false;
    }).toList();
  }

  /// Stream postingan komunitas real-time langsung dari Firestore `community_posts`.
  /// Guest maupun akun yang login membaca stream koleksi yang sama.
  Stream<List<CommunityPost>> streamPosts({String? seriesFilter}) {
    if (!FirebaseBootstrap.isInitialized) {
      return Stream<List<CommunityPost>>.error(
        FirebaseException(
          plugin: 'cloud_firestore',
          code: 'firebase-not-initialized',
          message: 'Firebase belum diinisialisasi.',
        ),
      );
    }

    return _postsRef
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) {
      final posts = snap.docs.map(CommunityPost.fromDoc).toList();
      return filterPosts(posts, seriesFilter);
    });
  }

  /// Stream komentar terbaru (1 item) untuk preview real-time di kartu postingan.
  Stream<CommunityComment?> streamLatestComment(String postId) {
    if (!FirebaseBootstrap.isInitialized) {
      return const Stream<CommunityComment?>.empty();
    }

    return _postsRef
        .doc(postId)
        .collection(_commentsSubcollection)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return null;
      return CommunityComment.fromDoc(snap.docs.first);
    });
  }

  /// Stream daftar komentar real-time dari `community_posts/{postId}/comments`.
  Stream<List<CommunityComment>> streamComments(String postId) {
    if (!FirebaseBootstrap.isInitialized) {
      return Stream<List<CommunityComment>>.error(
        FirebaseException(
          plugin: 'cloud_firestore',
          code: 'firebase-not-initialized',
          message: 'Firebase belum diinisialisasi.',
        ),
      );
    }

    return _postsRef
        .doc(postId)
        .collection(_commentsSubcollection)
        .orderBy('createdAt', descending: false)
        .limit(100)
        .snapshots()
        .map((snap) => snap.docs.map(CommunityComment.fromDoc).toList());
  }

  /// Buat postingan baru ke koleksi `community_posts` di Cloud Firestore.
  Future<void> createPost({
    required String authorName,
    required String authorUsername,
    required String authorAvatar,
    required String category,
    required String content,
    String? imageBase64,
  }) async {
    final user = _requireAuthUser();
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      throw Exception('Konten postingan tidak boleh kosong.');
    }
    final resolvedCategory =
        category.trim().isNotEmpty ? category.trim() : 'F1';
    final normalizedSeries = _normalizeSeriesField(resolvedCategory);

    try {
      await _postsRef.add({
        'authorUid': user.uid,
        'authorName':
            authorName.trim().isNotEmpty ? authorName.trim() : 'Paddock Member',
        'authorUsername': _normalizeUsername(authorUsername),
        'authorAvatar': authorAvatar,
        'content': trimmed,
        'category': resolvedCategory,
        'series': normalizedSeries,
        if (imageBase64 != null && imageBase64.isNotEmpty)
          'imageBase64': imageBase64,
        'likedBy': <String>[],
        'commentCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isEdited': false,
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CommunityService.createPost] Error: $e');
      }
      rethrow;
    }
  }

  /// Perbarui isi & kategori postingan milik sendiri di `community_posts`.
  Future<void> updatePost({
    required String postId,
    required String content,
    required String category,
  }) async {
    _requireAuthUser();
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      throw Exception('Konten postingan tidak boleh kosong.');
    }
    final resolvedCategory =
        category.trim().isNotEmpty ? category.trim() : 'F1';
    final normalizedSeries = _normalizeSeriesField(resolvedCategory);

    try {
      await _postsRef.doc(postId).update({
        'content': trimmed,
        'category': resolvedCategory,
        'series': normalizedSeries,
        'isEdited': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CommunityService.updatePost] Error: $e');
      }
      rethrow;
    }
  }

  /// Hapus postingan milik sendiri dari `community_posts`.
  Future<void> deletePost(String postId) async {
    _requireAuthUser();
    try {
      await _postsRef.doc(postId).delete();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CommunityService.deletePost] Error: $e');
      }
      rethrow;
    }
  }

  /// Toggle like/unlike pada postingan.
  /// HANYA mengubah field `likedBy` agar lolos Firestore Security Rules
  /// saat akun lain menyukai postingan orang lain.
  Future<void> toggleLike({
    required CommunityPost post,
  }) async {
    final user = _requireAuthUser();
    final uid = user.uid;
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

  /// Tambah komentar baru ke subkoleksi `community_posts/{postId}/comments`
  /// dan increment `commentCount` secara atomik (HANYA mengubah `commentCount`
  /// pada dokumen postingan agar lolos Firestore Security Rules lintas akun).
  Future<void> addComment({
    required String postId,
    required String authorName,
    required String authorUsername,
    required String authorAvatar,
    required String content,
  }) async {
    final user = _requireAuthUser();
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      throw Exception('Komentar tidak boleh kosong.');
    }

    final postRef = _postsRef.doc(postId);
    final commentRef = postRef.collection(_commentsSubcollection).doc();

    try {
      final batch = _db.batch();
      batch.set(commentRef, {
        'authorUid': user.uid,
        'authorName':
            authorName.trim().isNotEmpty ? authorName.trim() : 'Paddock Member',
        'authorUsername': _normalizeUsername(authorUsername),
        'authorAvatar': authorAvatar,
        'content': trimmed,
        'text': trimmed,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isEdited': false,
      });
      batch.update(postRef, {
        'commentCount': FieldValue.increment(1),
      });
      await batch.commit();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CommunityService.addComment] Error: $e');
      }
      rethrow;
    }
  }

  /// Perbarui komentar milik sendiri di subkoleksi `comments`.
  Future<void> updateComment({
    required String postId,
    required String commentId,
    required String content,
  }) async {
    _requireAuthUser();
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      throw Exception('Komentar tidak boleh kosong.');
    }

    try {
      await _postsRef
          .doc(postId)
          .collection(_commentsSubcollection)
          .doc(commentId)
          .update({
        'content': trimmed,
        'text': trimmed,
        'isEdited': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CommunityService.updateComment] Error: $e');
      }
      rethrow;
    }
  }

  /// Hapus komentar milik sendiri + decrement `commentCount` secara atomik
  /// (HANYA mengubah `commentCount` pada dokumen postingan).
  Future<void> deleteComment({
    required String postId,
    required String commentId,
  }) async {
    _requireAuthUser();
    final postRef = _postsRef.doc(postId);
    final commentRef = postRef.collection(_commentsSubcollection).doc(commentId);

    try {
      final batch = _db.batch();
      batch.delete(commentRef);
      batch.update(postRef, {
        'commentCount': FieldValue.increment(-1),
      });
      await batch.commit();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CommunityService.deleteComment] Error: $e');
      }
      rethrow;
    }
  }

  /// Format pesan error Firestore asli agar ditampilkan jelas ke user di SnackBar.
  static String formatError(Object error) {
    if (error is FirebaseException) {
      final msg = (error.message ?? '').trim();
      if (msg.isNotEmpty) {
        return '[${error.code}] $msg';
      }
      return '[${error.code}] Terjadi kesalahan Firestore.';
    }
    return error.toString();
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
