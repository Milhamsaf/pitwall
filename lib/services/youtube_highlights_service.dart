import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class HighlightVideo {
  final String id;
  final String series; // 'f1' or 'motogp'
  final String title;
  final String thumbnailUrl;
  final String videoUrl;
  final DateTime? publishedAt;
  final String timeAgo;

  const HighlightVideo({
    required this.id,
    required this.series,
    required this.title,
    required this.thumbnailUrl,
    required this.videoUrl,
    this.publishedAt,
    required this.timeAgo,
  });
}

class _HighlightsCacheEntry {
  final List<HighlightVideo> videos;
  final DateTime fetchedAt;

  const _HighlightsCacheEntry({required this.videos, required this.fetchedAt});

  bool isValid(Duration ttl) => DateTime.now().difference(fetchedAt) < ttl;
}

/// Service untuk mengambil video highlight terbaru dari channel resmi YouTube
/// Formula 1 & MotoGP melalui:
/// 1. `rss2json` (aman CORS untuk Web & Android)
/// 2. Direct YouTube Atom XML feed (khusus mobile Android bila rss2json rate-limit)
/// 3. Fallback kurasi highlight resmi 2026 agar kartu horizontal tidak pernah kosong.
class YouTubeHighlightsService {
  YouTubeHighlightsService._();

  static final YouTubeHighlightsService instance = YouTubeHighlightsService._();

  static const String f1ChannelUrl = 'https://www.youtube.com/@Formula1/videos';
  static const String motoGpChannelUrl =
      'https://www.youtube.com/@motogp/videos';

  static const String _f1ChannelId = 'UCB_qr75-ydFVKSF9Dmo6izg';
  static const String _motoGpChannelId = 'UC8pYaQzbJSXg9VixlnpgOFw';

  static const String _f1RssJsonUrl =
      'https://api.rss2json.com/v1/api.json?rss_url=https://www.youtube.com/feeds/videos.xml?channel_id=$_f1ChannelId';
  static const String _motoGpRssJsonUrl =
      'https://api.rss2json.com/v1/api.json?rss_url=https://www.youtube.com/feeds/videos.xml?channel_id=$_motoGpChannelId';

  static const Duration _timeout = Duration(seconds: 10);
  static const Duration _cacheTtl = Duration(minutes: 15);

  final Map<String, _HighlightsCacheEntry> _cache = {};

  static const List<HighlightVideo> _fallbackF1Highlights = [
    HighlightVideo(
      id: 'f1_2026_finale',
      series: 'f1',
      title: 'Race Highlights | 2026 Abu Dhabi Grand Prix Season Finale',
      thumbnailUrl: '',
      videoUrl: 'https://www.youtube.com/@Formula1/videos',
      timeAgo: '2026 Recap',
    ),
    HighlightVideo(
      id: 'f1_2026_suzuka',
      series: 'f1',
      title: 'Qualifying & Race Highlights | 2026 Japanese Grand Prix',
      thumbnailUrl: '',
      videoUrl: 'https://www.youtube.com/@Formula1/videos',
      timeAgo: '2026 Season',
    ),
    HighlightVideo(
      id: 'f1_2026_monaco',
      series: 'f1',
      title: 'Top 10 Overtakes & Moments | 2026 Formula 1 Championship',
      thumbnailUrl: '',
      videoUrl: 'https://www.youtube.com/@Formula1/videos',
      timeAgo: '2026 Season',
    ),
  ];

  static const List<HighlightVideo> _fallbackMotoGpHighlights = [
    HighlightVideo(
      id: 'motogp_2026_valencia',
      series: 'motogp',
      title: 'Race Highlights | 2026 Valencia GP Season Finale',
      thumbnailUrl: '',
      videoUrl: 'https://www.youtube.com/@motogp/videos',
      timeAgo: '2026 Recap',
    ),
    HighlightVideo(
      id: 'motogp_2026_mandalika',
      series: 'motogp',
      title: 'Full Sprint & Main Race Highlights | 2026 Indonesian GP Mandalika',
      thumbnailUrl: '',
      videoUrl: 'https://www.youtube.com/@motogp/videos',
      timeAgo: '2026 Season',
    ),
    HighlightVideo(
      id: 'motogp_2026_mugello',
      series: 'motogp',
      title: 'Marc Márquez vs Aprilia | Best Battles of MotoGP 2026',
      thumbnailUrl: '',
      videoUrl: 'https://www.youtube.com/@motogp/videos',
      timeAgo: '2026 Season',
    ),
    HighlightVideo(
      id: 'motogp_2026_sepang',
      series: 'motogp',
      title: 'Last Lap Thriller | 2026 Malaysian GP Sepang Highlights',
      thumbnailUrl: '',
      videoUrl: 'https://www.youtube.com/@motogp/videos',
      timeAgo: '2026 Season',
    ),
  ];

  Future<List<HighlightVideo>> getHighlights({
    required bool isF1,
    int limit = 6,
    bool forceRefresh = false,
  }) async {
    final seriesKey = isF1 ? 'f1' : 'motogp';
    final cached = _cache[seriesKey];
    if (!forceRefresh && cached != null && cached.isValid(_cacheTtl)) {
      return cached.videos.take(limit).toList();
    }

    // 1. Coba via rss2json (aman CORS Web & Android)
    List<HighlightVideo> videos = await _fetchFromRss2Json(isF1: isF1);

    // 2. Jika gagal / rate-limit di Android/Desktop, coba langsung YouTube Atom XML
    if (videos.isEmpty && !kIsWeb) {
      videos = await _fetchFromDirectAtomFeed(isF1: isF1);
    }

    // 3. Jika tetap kosong (offline / timeout), gunakan kurasi resmi 2026
    if (videos.isEmpty) {
      return (isF1 ? _fallbackF1Highlights : _fallbackMotoGpHighlights)
          .take(limit)
          .toList();
    }

    _cache[seriesKey] = _HighlightsCacheEntry(
      videos: videos,
      fetchedAt: DateTime.now(),
    );
    return videos.take(limit).toList();
  }

  Future<List<HighlightVideo>> _fetchFromRss2Json({required bool isF1}) async {
    final seriesKey = isF1 ? 'f1' : 'motogp';
    final url = isF1 ? _f1RssJsonUrl : _motoGpRssJsonUrl;
    try {
      final response = await http.get(Uri.parse(url)).timeout(_timeout);
      if (response.statusCode != 200) {
        if (kDebugMode) {
          debugPrint(
            '[YouTubeHighlightsService] rss2json HTTP ${response.statusCode} for $seriesKey',
          );
        }
        return const [];
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['status'] != 'ok') {
        return const [];
      }

      final items = decoded['items'] as List<dynamic>?;
      if (items == null || items.isEmpty) return const [];

      final videos = <HighlightVideo>[];
      for (var i = 0; i < items.length; i++) {
        final raw = items[i];
        if (raw is! Map<String, dynamic>) continue;

        final title = _decodeEntities((raw['title'] as String?) ?? '').trim();
        final link = ((raw['link'] as String?) ?? '').trim();
        if (title.isEmpty || link.isEmpty) continue;

        final pubDate = _parseDate((raw['pubDate'] as String?) ?? '');
        final videoId = _extractVideoId(
          link: link,
          guid: ((raw['guid'] as String?) ?? '').trim(),
        );
        final rawThumb = ((raw['thumbnail'] as String?) ?? '').trim();
        final thumbUrl = rawThumb.startsWith('http')
            ? rawThumb
            : (videoId != null
                ? 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg'
                : '');

        videos.add(
          HighlightVideo(
            id: videoId ?? '${seriesKey}_vid_$i',
            series: seriesKey,
            title: title,
            thumbnailUrl: thumbUrl,
            videoUrl: link,
            publishedAt: pubDate,
            timeAgo: _formatRelativeTime(pubDate),
          ),
        );
      }
      return videos;
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('[YouTubeHighlightsService] rss2json timeout ($seriesKey)');
      }
      return const [];
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[YouTubeHighlightsService] rss2json error ($seriesKey): $e');
      }
      return const [];
    }
  }

  /// Fallback langsung ke YouTube Atom XML resmi di Android agar tidak tergantung limit rss2json.
  Future<List<HighlightVideo>> _fetchFromDirectAtomFeed({
    required bool isF1,
  }) async {
    final seriesKey = isF1 ? 'f1' : 'motogp';
    final channelId = isF1 ? _f1ChannelId : _motoGpChannelId;
    final feedUrl = 'https://www.youtube.com/feeds/videos.xml?channel_id=$channelId';

    try {
      final response = await http
          .get(
            Uri.parse(feedUrl),
            headers: const {'User-Agent': 'PitWallApp/1.2 (Flutter)'},
          )
          .timeout(_timeout);
      if (response.statusCode != 200) return const [];

      final xml = response.body;
      final entryRegex = RegExp(r'<entry>([\s\S]*?)</entry>');
      final idRegex = RegExp(r'<yt:videoId>([^<]+)</yt:videoId>');
      final titleRegex = RegExp(r'<title>([^<]+)</title>');
      final pubRegex = RegExp(r'<published>([^<]+)</published>');

      final videos = <HighlightVideo>[];
      for (final match in entryRegex.allMatches(xml)) {
        final block = match.group(1) ?? '';
        final videoId = idRegex.firstMatch(block)?.group(1)?.trim();
        final rawTitle = titleRegex.firstMatch(block)?.group(1)?.trim();
        if (videoId == null || videoId.isEmpty || rawTitle == null || rawTitle.isEmpty) {
          continue;
        }
        final pubStr = pubRegex.firstMatch(block)?.group(1)?.trim() ?? '';
        final pubDate = _parseDate(pubStr);
        videos.add(
          HighlightVideo(
            id: videoId,
            series: seriesKey,
            title: _decodeEntities(rawTitle),
            thumbnailUrl: 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg',
            videoUrl: 'https://www.youtube.com/watch?v=$videoId',
            publishedAt: pubDate,
            timeAgo: _formatRelativeTime(pubDate),
          ),
        );
      }
      return videos;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[YouTubeHighlightsService] Atom feed error ($seriesKey): $e');
      }
      return const [];
    }
  }

  static String? _extractVideoId({required String link, required String guid}) {
    if (guid.startsWith('yt:video:')) {
      final id = guid.replaceFirst('yt:video:', '').trim();
      if (id.isNotEmpty) return id;
    }
    final uri = Uri.tryParse(link);
    final vParam = uri?.queryParameters['v'];
    if (vParam != null && vParam.isNotEmpty) return vParam;
    return null;
  }

  static DateTime? _parseDate(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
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

  static String _decodeEntities(String input) {
    return input
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');
  }
}
