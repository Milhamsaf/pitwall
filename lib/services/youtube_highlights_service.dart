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
/// Formula 1 & MotoGP melalui endpoint JSON `rss2json` (aman CORS untuk Web & Android).
class YouTubeHighlightsService {
  YouTubeHighlightsService._();

  static final YouTubeHighlightsService instance = YouTubeHighlightsService._();

  static const String f1ChannelUrl = 'https://www.youtube.com/@Formula1/videos';
  static const String motoGpChannelUrl =
      'https://www.youtube.com/@motogp/videos';

  static const String _f1FeedUrl =
      'https://api.rss2json.com/v1/api.json?rss_url=https://www.youtube.com/feeds/videos.xml?channel_id=UCB_qr75-ydFVKSF9Dmo6izg';
  static const String _motoGpFeedUrl =
      'https://api.rss2json.com/v1/api.json?rss_url=https://www.youtube.com/feeds/videos.xml?channel_id=UC8pYaQzbJSXg9VixlnpgOFw';

  static const Duration _timeout = Duration(seconds: 10);
  static const Duration _cacheTtl = Duration(minutes: 15);

  final Map<String, _HighlightsCacheEntry> _cache = {};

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

    final url = isF1 ? _f1FeedUrl : _motoGpFeedUrl;
    try {
      final response = await http.get(Uri.parse(url)).timeout(_timeout);
      if (response.statusCode != 200) {
        if (kDebugMode) {
          debugPrint(
            '[YouTubeHighlightsService] HTTP ${response.statusCode} for $seriesKey',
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

      if (videos.isNotEmpty) {
        _cache[seriesKey] = _HighlightsCacheEntry(
          videos: videos,
          fetchedAt: DateTime.now(),
        );
      }
      return videos.take(limit).toList();
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('[YouTubeHighlightsService] Timeout for $seriesKey');
      }
      return const [];
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[YouTubeHighlightsService] Error ($seriesKey): $e');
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
