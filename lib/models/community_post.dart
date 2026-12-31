import 'package:cloud_firestore/cloud_firestore.dart';

/// Model postingan komunitas PitWall di Cloud Firestore (`community_posts`).
class CommunityPost {
  final String id;
  final String authorUid;
  final String authorName;
  final String authorUsername;
  final String authorAvatar; // base64 | 'preset:<key>' | ''
  final String category; // 'F1' | 'MotoGP' | 'General'
  final String content;
  final String? imageBase64;
  final List<String> likedBy;
  final int commentCount;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isEdited;

  const CommunityPost({
    required this.id,
    required this.authorUid,
    required this.authorName,
    required this.authorUsername,
    required this.authorAvatar,
    required this.category,
    required this.content,
    this.imageBase64,
    required this.likedBy,
    required this.commentCount,
    required this.createdAt,
    this.updatedAt,
    this.isEdited = false,
  });

  /// Alias kompatibel untuk kategori seri (`F1` | `MotoGP` | `General`).
  String get series => category;

  factory CommunityPost.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawLikes = data['likedBy'];
    final likes = rawLikes is List
        ? rawLikes.map((e) => e.toString()).toList()
        : const <String>[];
    final ts = data['createdAt'];
    final created = ts is Timestamp ? ts.toDate() : DateTime.now();
    final updatedTs = data['updatedAt'];
    final updated = updatedTs is Timestamp ? updatedTs.toDate() : null;
    final rawCategory = (data['category'] as String?)?.trim();
    final rawSeries = (data['series'] as String?)?.trim();
    final resolvedCategory = (rawCategory != null && rawCategory.isNotEmpty)
        ? rawCategory
        : ((rawSeries != null && rawSeries.isNotEmpty) ? rawSeries : 'General');
    final rawCount = (data['commentCount'] as num?)?.toInt() ?? 0;

    return CommunityPost(
      id: doc.id,
      authorUid: (data['authorUid'] as String?) ?? '',
      authorName: (data['authorName'] as String?)?.trim().isNotEmpty == true
          ? (data['authorName'] as String).trim()
          : 'Paddock Member',
      authorUsername:
          (data['authorUsername'] as String?)?.trim().isNotEmpty == true
              ? (data['authorUsername'] as String)
                  .trim()
                  .replaceFirst(RegExp(r'^@+'), '')
                  .toLowerCase()
              : 'paddock_fan',
      authorAvatar: (data['authorAvatar'] as String?) ?? '',
      category: resolvedCategory,
      content: (data['content'] as String?) ?? '',
      imageBase64: (data['imageBase64'] as String?)?.isNotEmpty == true
          ? data['imageBase64'] as String
          : null,
      likedBy: likes,
      commentCount: rawCount < 0 ? 0 : rawCount,
      createdAt: created,
      updatedAt: updated,
      isEdited: data['isEdited'] == true,
    );
  }

  CommunityPost copyWith({
    List<String>? likedBy,
    int? commentCount,
    String? content,
    String? category,
    bool? isEdited,
    DateTime? updatedAt,
  }) {
    return CommunityPost(
      id: id,
      authorUid: authorUid,
      authorName: authorName,
      authorUsername: authorUsername,
      authorAvatar: authorAvatar,
      category: category ?? this.category,
      content: content ?? this.content,
      imageBase64: imageBase64,
      likedBy: likedBy ?? this.likedBy,
      commentCount: commentCount ?? this.commentCount,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isEdited: isEdited ?? this.isEdited,
    );
  }
}

/// Model komentar pada subkoleksi `community_posts/{postId}/comments`.
class CommunityComment {
  final String id;
  final String authorUid;
  final String authorName;
  final String authorUsername;
  final String authorAvatar;
  final String content;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isEdited;

  const CommunityComment({
    required this.id,
    required this.authorUid,
    required this.authorName,
    required this.authorUsername,
    required this.authorAvatar,
    required this.content,
    required this.createdAt,
    this.updatedAt,
    this.isEdited = false,
  });

  /// Alias kompatibel untuk isi komentar.
  String get text => content;

  factory CommunityComment.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final ts = data['createdAt'];
    final created = ts is Timestamp ? ts.toDate() : DateTime.now();
    final updatedTs = data['updatedAt'];
    final updated = updatedTs is Timestamp ? updatedTs.toDate() : null;
    final rawContent = (data['content'] as String?)?.trim().isNotEmpty == true
        ? (data['content'] as String)
        : ((data['text'] as String?) ?? '');

    return CommunityComment(
      id: doc.id,
      authorUid: (data['authorUid'] as String?) ?? '',
      authorName: (data['authorName'] as String?)?.trim().isNotEmpty == true
          ? (data['authorName'] as String).trim()
          : 'Paddock Member',
      authorUsername:
          (data['authorUsername'] as String?)?.trim().isNotEmpty == true
              ? (data['authorUsername'] as String)
                  .trim()
                  .replaceFirst(RegExp(r'^@+'), '')
                  .toLowerCase()
              : 'paddock_fan',
      authorAvatar: (data['authorAvatar'] as String?) ?? '',
      content: rawContent,
      createdAt: created,
      updatedAt: updated,
      isEdited: data['isEdited'] == true,
    );
  }

  CommunityComment copyWith({
    String? content,
    bool? isEdited,
    DateTime? updatedAt,
  }) {
    return CommunityComment(
      id: id,
      authorUid: authorUid,
      authorName: authorName,
      authorUsername: authorUsername,
      authorAvatar: authorAvatar,
      content: content ?? this.content,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isEdited: isEdited ?? this.isEdited,
    );
  }
}
