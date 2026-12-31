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

  static const String _f1RawRssUrl = 'https://www.motorsport.com/rss/f1/news/';
  static const String _motoGpRawRssUrl =
      'https://www.motorsport.com/rss/motogp/news/';
  static const String _f1FeedUrl =
      'https://api.rss2json.com/v1/api.json?rss_url=$_f1RawRssUrl';
  static const String _motoGpFeedUrl =
      'https://api.rss2json.com/v1/api.json?rss_url=$_motoGpRawRssUrl';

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
      _fetchFeedWithFallback(
        rss2JsonUrl: _f1FeedUrl,
        rawRssUrl: _f1RawRssUrl,
        tag: 'F1',
        category: 'Formula 1',
        colorValue: 0xFFE10600,
        iconName: 'car',
      ),
      _fetchFeedWithFallback(
        rss2JsonUrl: _motoGpFeedUrl,
        rawRssUrl: _motoGpRawRssUrl,
        tag: 'MOTOGP',
        category: 'MotoGP',
        colorValue: 0xFFFF6B00,
        iconName: 'bike',
      ),
    ]);

    final f1List = List<NewsArticle>.from(results[0])
      ..sort((a, b) {
        final aDate = a.publishedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.publishedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    final motoList = List<NewsArticle>.from(results[1])
      ..sort((a, b) {
        final aDate = a.publishedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.publishedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });

    final combined = _interleaveSeries(f1List, motoList);
    if (combined.isEmpty) return const [];

    _cache = _NewsCacheEntry(articles: combined, fetchedAt: DateTime.now());
    return combined;
  }

  /// Selang-seling berita F1 & MotoGP (tetap terurut terbaru di masing-masing seri),
  /// dimulai dari seri yang memiliki artikel teratas paling baru.
  static List<NewsArticle> _interleaveSeries(
    List<NewsArticle> f1List,
    List<NewsArticle> motoList,
  ) {
    if (f1List.isEmpty) return motoList;
    if (motoList.isEmpty) return f1List;

    final f1Top = f1List.first.publishedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final motoTop =
        motoList.first.publishedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final bool f1First = !motoTop.isAfter(f1Top);

    final primary = f1First ? f1List : motoList;
    final secondary = f1First ? motoList : f1List;

    final merged = <NewsArticle>[];
    final maxLen =
        primary.length > secondary.length ? primary.length : secondary.length;
    for (int i = 0; i < maxLen; i++) {
      if (i < primary.length) merged.add(primary[i]);
      if (i < secondary.length) merged.add(secondary[i]);
    }
    return merged;
  }

  Future<List<NewsArticle>> _fetchFeedWithFallback({
    required String rss2JsonUrl,
    required String rawRssUrl,
    required String tag,
    required String category,
    required int colorValue,
    required String iconName,
  }) async {
    final fromJson = await _fetchFeed(
      url: rss2JsonUrl,
      tag: tag,
      category: category,
      colorValue: colorValue,
      iconName: iconName,
    );
    if (fromJson.isNotEmpty || kIsWeb) return fromJson;

    return _fetchDirectXmlFeed(
      url: rawRssUrl,
      tag: tag,
      category: category,
      colorValue: colorValue,
      iconName: iconName,
    );
  }

  /// Fallback langsung ke RSS XML Motorsport.com di Android jika rss2json rate-limit/kosong.
  Future<List<NewsArticle>> _fetchDirectXmlFeed({
    required String url,
    required String tag,
    required String category,
    required int colorValue,
    required String iconName,
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse(url),
            headers: const {'User-Agent': 'PitWallApp/1.2 (Flutter)'},
          )
          .timeout(_timeout);
      if (response.statusCode != 200) return const [];

      final xml = response.body;
      final itemRegex = RegExp(r'<item>([\s\S]*?)</item>');
      final titleRegex = RegExp(r'<title>(?:<!\[CDATA\[)?([\s\S]*?)(?:\]\]>)?</title>');
      final linkRegex = RegExp(r'<link>([\s\S]*?)</link>');
      final descRegex =
          RegExp(r'<description>(?:<!\[CDATA\[)?([\s\S]*?)(?:\]\]>)?</description>');
      final pubRegex = RegExp(r'<pubDate>([\s\S]*?)</pubDate>');
      final encRegex = RegExp(r'''<enclosure[^>]+url=["']([^"']+)["']''');

      final articles = <NewsArticle>[];
      var i = 0;
      for (final match in itemRegex.allMatches(xml)) {
        final block = match.group(1) ?? '';
        final title = _cleanHtml(titleRegex.firstMatch(block)?.group(1) ?? '');
        if (title.isEmpty) continue;

        final link = (linkRegex.firstMatch(block)?.group(1) ?? '').trim();
        final summary = _cleanHtml(descRegex.firstMatch(block)?.group(1) ?? '');
        final pubRaw = (pubRegex.firstMatch(block)?.group(1) ?? '').trim();
        final pubDate = _parseRfc822OrIso(pubRaw);
        final imgUrl = encRegex.firstMatch(block)?.group(1)?.trim();

        final effectiveSummary = summary.isNotEmpty
            ? summary
            : 'Latest $category news update from Motorsport.com.';
        final wordCount = effectiveSummary
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty)
            .length;
        final readMins = (wordCount / 180).ceil().clamp(2, 6);

        articles.add(
          NewsArticle(
            id: '${tag.toLowerCase()}_xml_${i}_${pubDate?.millisecondsSinceEpoch ?? i}',
            tag: tag,
            category: category,
            timeAgo: _formatRelativeTime(pubDate),
            readTime: '$readMins min read',
            title: title,
            summary: effectiveSummary,
            body: '',
            author: 'Motorsport.com',
            colorValue: colorValue,
            iconName: iconName,
            imageUrl: (imgUrl != null && _isValidHttpUrl(imgUrl)) ? imgUrl : null,
            sourceUrl: link.isNotEmpty ? link : null,
            publishedAt: pubDate,
          ),
        );
        i++;
        if (i >= 15) break;
      }
      return articles;
    } catch (_) {
      return const [];
    }
  }

  static DateTime? _parseRfc822OrIso(String raw) {
    final iso = _parsePubDate(raw);
    if (iso != null) return iso;
    // RFC-822 contoh: "Mon, 30 Dec 2026 10:15:00 +0000"
    final match = RegExp(
      r'(\d{1,2})\s+([A-Za-z]{3})\s+(\d{4})\s+(\d{2}):(\d{2}):(\d{2})',
    ).firstMatch(raw);
    if (match == null) return null;
    const months = {
      'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
      'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
    };
    final day = int.tryParse(match.group(1)!) ?? 1;
    final mon = months[match.group(2)!.toLowerCase()] ?? 1;
    final year = int.tryParse(match.group(3)!) ?? 2026;
    final hour = int.tryParse(match.group(4)!) ?? 0;
    final min = int.tryParse(match.group(5)!) ?? 0;
    final sec = int.tryParse(match.group(6)!) ?? 0;
    return DateTime.utc(year, mon, day, hour, min, sec);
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
