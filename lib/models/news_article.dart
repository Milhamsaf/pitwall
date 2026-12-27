import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NewsArticle {
  final String id;
  final String tag; // 'F1', 'MOTOGP', 'TECH', 'RUMORS'
  final String category; // 'Formula 1', 'MotoGP', 'Tech', 'Rumors'
  final String timeAgo;
  final String readTime;
  final String title;
  final String summary;
  final String body;
  final String author;
  final int colorValue;
  final String iconName;
  final String? imageUrl;
  final String? sourceUrl;
  final DateTime? publishedAt;

  const NewsArticle({
    required this.id,
    required this.tag,
    required this.category,
    required this.timeAgo,
    required this.readTime,
    required this.title,
    required this.summary,
    this.body = '',
    this.author = 'Paddock Desk',
    required this.colorValue,
    this.iconName = 'car',
    this.imageUrl,
    this.sourceUrl,
    this.publishedAt,
  });

  Color get color => Color(colorValue);

  IconData get icon {
    switch (iconName) {
      case 'bike':
        return Icons.two_wheeler_rounded;
      case 'tech':
        return Icons.tune_rounded;
      case 'speed':
        return Icons.speed_rounded;
      default:
        return Icons.directions_car_filled_rounded;
    }
  }

  factory NewsArticle.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final published = data['publishedAt'];
    final rawImage = (data['imageUrl'] as String?)?.trim();
    final rawSource = (data['sourceUrl'] as String?)?.trim();
    return NewsArticle(
      id: doc.id,
      tag: (data['tag'] as String?) ?? 'F1',
      category: (data['category'] as String?) ?? 'Formula 1',
      timeAgo: (data['timeAgo'] as String?) ?? 'Just now',
      readTime: (data['readTime'] as String?) ?? '3 min read',
      title: (data['title'] as String?) ?? '',
      summary: (data['summary'] as String?) ?? '',
      body: (data['body'] as String?) ?? '',
      author: (data['author'] as String?) ?? 'Paddock Desk',
      colorValue: _parseColor(data['colorHex']),
      iconName: (data['iconName'] as String?) ?? 'car',
      imageUrl: (rawImage != null && rawImage.isNotEmpty) ? rawImage : null,
      sourceUrl: (rawSource != null && rawSource.isNotEmpty) ? rawSource : null,
      publishedAt: published is Timestamp ? published.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'tag': tag,
      'category': category,
      'timeAgo': timeAgo,
      'readTime': readTime,
      'title': title,
      'summary': summary,
      'body': body,
      'author': author,
      'colorHex':
          '#${colorValue.toRadixString(16).padLeft(8, '0').toUpperCase()}',
      'iconName': iconName,
      'publishedAt': publishedAt != null
          ? Timestamp.fromDate(publishedAt!)
          : FieldValue.serverTimestamp(),
    };
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      map['imageUrl'] = imageUrl;
    }
    if (sourceUrl != null && sourceUrl!.isNotEmpty) {
      map['sourceUrl'] = sourceUrl;
    }
    return map;
  }

  /// Format map kompatibel dengan `HomeScreen`, `PaddockNewsScreen`, & `ArticleDetailScreen`.
  Map<String, dynamic> toCardMap() {
    return {
      'tag': tag,
      'category': category,
      'timeAgo': timeAgo,
      'readTime': readTime,
      'title': title,
      'summary': summary,
      'body': body,
      'author': author,
      'color': color,
      'icon': icon,
      'imageUrl': imageUrl ?? '',
      'sourceUrl': sourceUrl ?? '',
    };
  }

  static int _parseColor(Object? raw) {
    if (raw is int) return raw;
    if (raw is String) {
      final cleaned = raw.replaceAll('#', '').trim();
      final hex = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
      return int.tryParse(hex, radix: 16) ?? 0xFFE10600;
    }
    return 0xFFE10600;
  }
}
