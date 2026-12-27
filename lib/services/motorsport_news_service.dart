import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/news_article.dart';

class _NewsCacheEntry {
  final List<NewsArticle> articles;
  final DateTime fetchedAt;

  const _NewsCacheEntry({required this.articles, required this.fetchedAt});

  bool isValid(Duration ttl) => DateTime.now().difference(fetchedAt) < ttl;
}

/// Service berita motorsport real dari Motorsport.com RSS (F1 & MotoGP)
/// melalui endpoint JSON `rss2json` agar aman CORS di Flutter Web & Android.
///
/// Dilengkapi in-memory cache (12 menit) dan timeout (10 detik).
/// Bila gagal/timeout/rate-limit, mengembalikan list kosong agar UI otomatis
/// fallback ke Firestore / dummy data.
class MotorsportNewsService {
  MotorsportNewsService._();

  static final MotorsportNewsService instance = MotorsportNewsService._();

  static const String _f1FeedUrl =
      'https://api.rss2json.com/v1/api.json?rss_url=https://www.motorsport.com/rss/f1/news/';
  static const String _motoGpFeedUrl =
      'https://api.rss2json.com/v1/api.json?rss_url=https://www.motorsport.com/rss/motogp/news/';

  static const Duration _timeout = Duration(seconds: 10);
  static const Duration _cacheTtl = Duration(minutes: 12);

  _NewsCacheEntry? _cache;

  Future<List<NewsArticle>> getArticles({
    String? category,
    int? limit,
    bool forceRefresh = false,
  }) async {
    final all = await _getAllArticles(forceRefresh: forceRefresh);
    if (all.isEmpty) return const [];

    Iterable<NewsArticle> result = all;
    if (category != null && category != 'All') {
      final norm = category.trim().toLowerCase();
      result = result.where(
        (a) =>
            a.category.toLowerCase() == norm || a.tag.toLowerCase() == norm,
      );
    }

    final list = result.toList();
    if (limit != null && limit > 0 && list.length > limit) {
      return list.sublist(0, limit);
    }
    return list;
  }

  Future<List<NewsArticle>> _getAllArticles({bool forceRefresh = false}) async {
    if (!forceRefresh && _cache != null && _cache!.isValid(_cacheTtl)) {
      return _cache!.articles;
    }

    final results = await Future.wait([
      _fetchFeed(
        url: _f1FeedUrl,
        tag: 'F1',
        category: 'Formula 1',
        colorValue: 0xFFE10600,
        iconName: 'car',
      ),
      _fetchFeed(
        url: _motoGpFeedUrl,
        tag: 'MOTOGP',
        category: 'MotoGP',
        colorValue: 0xFFFF6B00,
        iconName: 'bike',
      ),
    ]);

    final combined = <NewsArticle>[
      ...results[0],
      ...results[1],
    ];

    if (combined.isEmpty) return const [];

    combined.sort((a, b) {
      final aDate = a.publishedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.publishedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });

    _cache = _NewsCacheEntry(articles: combined, fetchedAt: DateTime.now());
    return combined;
  }

  Future<List<NewsArticle>> _fetchFeed({
    required String url,
    required String tag,
    required String category,
    required int colorValue,
    required String iconName,
  }) async {
    try {
      final response = await http.get(Uri.parse(url)).timeout(_timeout);
      if (response.statusCode != 200) {
        if (kDebugMode) {
          debugPrint(
            '[MotorsportNewsService] HTTP ${response.statusCode} for $tag feed',
          );
        }
        return const [];
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return const [];
      if (decoded['status'] != 'ok') {
        if (kDebugMode) {
          debugPrint(
            '[MotorsportNewsService] Feed status not ok ($tag): ${decoded['message']}',
          );
        }
        return const [];
      }

      final items = decoded['items'] as List<dynamic>?;
      if (items == null || items.isEmpty) return const [];

      final articles = <NewsArticle>[];
      for (var i = 0; i < items.length; i++) {
        final raw = items[i];
        if (raw is! Map<String, dynamic>) continue;

        final title = _cleanHtml((raw['title'] as String?) ?? '');
        if (title.isEmpty) continue;

        final rawDescription = (raw['description'] as String?) ?? '';
        final rawContent = (raw['content'] as String?) ?? '';
        final cleanSummary = _cleanHtml(rawDescription);
        final cleanBody = _cleanHtml(rawContent);

        final effectiveSummary = cleanSummary.isNotEmpty
            ? cleanSummary
            : (cleanBody.isNotEmpty
                ? cleanBody
                : 'Latest $category news update from Motorsport.com.');
        final effectiveBody =
            (cleanBody.isNotEmpty && cleanBody != effectiveSummary)
                ? cleanBody
                : '';

        final pubDate = _parsePubDate((raw['pubDate'] as String?) ?? '');
        final authorRaw = _cleanHtml((raw['author'] as String?) ?? '');
        final author = authorRaw.isNotEmpty ? authorRaw : 'Motorsport.com';
        final sourceUrl = ((raw['link'] as String?) ?? '').trim();
        final imageUrl = _extractImageUrl(raw, rawContent, rawDescription);

        final wordCount = '$effectiveSummary $effectiveBody'
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty)
            .length;
        final readMins = (wordCount / 180).ceil().clamp(2, 8);

        articles.add(
          NewsArticle(
            id: '${tag.toLowerCase()}_rss_${i}_${pubDate?.millisecondsSinceEpoch ?? i}',
            tag: tag,
            category: category,
            timeAgo: _formatRelativeTime(pubDate),
            readTime: '$readMins min read',
            title: title,
            summary: effectiveSummary,
            body: effectiveBody,
            author: author,
            colorValue: colorValue,
            iconName: iconName,
            imageUrl: imageUrl,
            sourceUrl: sourceUrl.isNotEmpty ? sourceUrl : null,
            publishedAt: pubDate,
          ),
        );
      }

      return articles;
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('[MotorsportNewsService] Timeout fetching $tag feed');
      }
      return const [];
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[MotorsportNewsService] Error fetching $tag feed: $e');
      }
      return const [];
    }
  }

  static String? _extractImageUrl(
    Map<String, dynamic> raw,
    String rawContent,
    String rawDescription,
  ) {
    final thumb = ((raw['thumbnail'] as String?) ?? '').trim();
    if (_isValidHttpUrl(thumb)) return thumb;

    final enclosure = raw['enclosure'];
    if (enclosure is Map<String, dynamic>) {
      final encLink = ((enclosure['link'] as String?) ?? '').trim();
      if (_isValidHttpUrl(encLink)) return encLink;
    }

    final imgRegex = RegExp(r'''<img[^>]+src=["']([^"']+)["']''');
    final match =
        imgRegex.firstMatch(rawContent) ?? imgRegex.firstMatch(rawDescription);
    final extracted = match?.group(1)?.trim();
    if (extracted != null && _isValidHttpUrl(extracted)) return extracted;

    return null;
  }

  static bool _isValidHttpUrl(String value) {
    return value.startsWith('https://') || value.startsWith('http://');
  }

  static DateTime? _parsePubDate(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    // rss2json returns "YYYY-MM-DD HH:MM:SS" in UTC
    final normalized = trimmed.contains('T')
        ? trimmed
        : '${trimmed.replaceFirst(' ', 'T')}Z';
    return DateTime.tryParse(normalized)?.toUtc();
  }

  static String _formatRelativeTime(DateTime? publishedUtc) {
    if (publishedUtc == null) return 'Recent';
    final diff = DateTime.now().toUtc().difference(publishedUtc);
    if (diff.isNegative || diff.inMinutes < 2) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }

  static String _cleanHtml(String input) {
    if (input.isEmpty) return '';
    return input
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&rsquo;', "'")
        .replaceAll('&lsquo;', "'")
        .replaceAll('&ldquo;', '"')
        .replaceAll('&rdquo;', '"')
        .replaceAll('&mdash;', '—')
        .replaceAll('&ndash;', '–')
        .replaceAll('&hellip;', '...')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }
}
