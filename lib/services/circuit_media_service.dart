import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'wikimedia_headers.dart';

/// Service pemuat gambar peta/foto sirkuit asli dari Wikipedia (aman CORS Web & Android).
///
/// Urutan sumber:
/// 1. Wikipedia REST API `thumbnail.source` / `originalimage.source`
/// 2. Fallback MediaWiki `pageimages` API (`pithumbsize=600&origin=*`)
///
/// Dilengkapi in-memory cache dan timeout 8 detik. Mengembalikan `null` jika
/// gagal/timeout agar UI otomatis fallback ke `CircuitLayoutPainter`.
class CircuitMediaService {
  CircuitMediaService._();

  static final CircuitMediaService instance = CircuitMediaService._();

  static const Duration _timeout = Duration(seconds: 8);
  final Map<String, String?> _cache = {};

  Future<String?> getCircuitImageUrl(String wikiTitle) async {
    final trimmed = wikiTitle.trim();
    if (trimmed.isEmpty) return null;

    if (_cache.containsKey(trimmed)) {
      return _cache[trimmed];
    }

    // Normalisasi bila wikiTitle sempat ter-percent-encode, lalu encode ulang dengan aman.
    String decodedTitle = trimmed;
    try {
      decodedTitle = Uri.decodeComponent(trimmed);
    } catch (_) {
      decodedTitle = trimmed;
    }
    final encoded = Uri.encodeComponent(decodedTitle);

    // 1. Wikipedia REST API summary
    final restUrl =
        'https://en.wikipedia.org/api/rest_v1/page/summary/$encoded';
    final fromRest = await _fetchFromRestSummary(restUrl);
    if (fromRest != null) {
      _cache[trimmed] = fromRest;
      return fromRest;
    }

    // 2. Fallback MediaWiki pageimages API (CORS-safe dengan origin=*)
    final mwUrl =
        'https://en.wikipedia.org/w/api.php?action=query&titles=$encoded&prop=pageimages&format=json&pithumbsize=600&origin=*';
    final fromMw = await _fetchFromMediaWiki(mwUrl);
    _cache[trimmed] = fromMw;
    return fromMw;
  }

  Future<String?> _fetchFromRestSummary(String url) async {
    try {
      final response = await http
          .get(Uri.parse(url), headers: kWikimediaHeaders)
          .timeout(_timeout);
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;

      final thumb = decoded['thumbnail'];
      if (thumb is Map<String, dynamic>) {
        final src = ((thumb['source'] as String?) ?? '').trim();
        if (isBitmapImageUrl(src)) return src;
      }
      final original = decoded['originalimage'];
      if (original is Map<String, dynamic>) {
        final src = ((original['source'] as String?) ?? '').trim();
        if (isBitmapImageUrl(src)) return src;
      }
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('[CircuitMediaService] REST timeout: $url');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CircuitMediaService] REST error: $e');
      }
    }
    return null;
  }

  Future<String?> _fetchFromMediaWiki(String url) async {
    try {
      final response = await http
          .get(Uri.parse(url), headers: kWikimediaHeaders)
          .timeout(_timeout);
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      final query = decoded['query'];
      if (query is! Map<String, dynamic>) return null;
      final pages = query['pages'];
      if (pages is! Map<String, dynamic>) return null;
      for (final value in pages.values) {
        if (value is Map<String, dynamic>) {
          final thumb = value['thumbnail'];
          if (thumb is Map<String, dynamic>) {
            final src = ((thumb['source'] as String?) ?? '').trim();
            if (isBitmapImageUrl(src)) return src;
          }
        }
      }
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('[CircuitMediaService] MediaWiki timeout: $url');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CircuitMediaService] MediaWiki error: $e');
      }
    }
    return null;
  }
}
