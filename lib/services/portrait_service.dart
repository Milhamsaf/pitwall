import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'openf1_service.dart';
import 'wikimedia_headers.dart';

/// Service pemuat foto potret pembalap & legenda dengan in-memory cache persisten.
///
/// Urutan fallback:
/// 1. `headshot_url` dari OpenF1Service (khusus pembalap F1 aktif)
/// 2. Foto potret terkurasi (2025/2026) di Wikimedia Commons via `imageinfo` API
///    (mengembalikan `thumburl` 400px langsung, aman CORS di Web & Android)
/// 3. Wikipedia REST API `thumbnail.source` (format bitmap PNG/JPG, hindari SVG)
/// 4. MediaWiki API `pageimages` (`pithumbsize=400&origin=*`)
/// 5. Auto-search fallback MediaWiki Search API (`<nama> racing driver` / `motorcycle racer`)
class PortraitService {
  PortraitService._();

  static final PortraitService instance = PortraitService._();

  static const Duration _timeout = Duration(seconds: 8);
  final Map<String, String?> _cache = {};

  /// Di Web (Chrome), jangan kirim header `User-Agent` kustom karena memicu
  /// preflight/blokir CORS; di Android/Mobile wajib sertakan `kWikimediaHeaders`.
  Map<String, String>? get _requestHeaders => kIsWeb ? null : kWikimediaHeaders;

  Future<String?> getPortraitUrl({
    required String name,
    String? code,
    String? wikiTitle,
    String? commonsFile,
    bool isF1 = false,
  }) async {
    final normalizedName = name.trim();
    final trimmedCommons = commonsFile?.trim() ?? '';
    final trimmedWiki = wikiTitle?.trim() ?? '';
    final cacheKey =
        '${isF1 ? 'f1' : 'gen'}:$trimmedCommons:${trimmedWiki.isNotEmpty ? trimmedWiki : normalizedName.toLowerCase()}';
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey];
    }

    // 1. Prioritaskan headshot OpenF1 untuk pembalap F1 aktif
    if (isF1) {
      final openF1Url = OpenF1Service.instance.getCachedHeadshotUrl(
        normalizedName,
        code: code,
      );
      if (openF1Url != null && isBitmapImageUrl(openF1Url)) {
        _cache[cacheKey] = openF1Url;
        return openF1Url;
      }
    }

    // 2. Prioritaskan potret terkurasi (2025/2026) di Wikimedia Commons via imageinfo API
    if (trimmedCommons.isNotEmpty) {
      final fromCommons = await _fetchCommonsThumbUrl(
        trimmedCommons,
        normalizedName,
      );
      if (fromCommons != null) {
        _cache[cacheKey] = fromCommons;
        return fromCommons;
      }
    }

    // 3 & 4. Coba wikiTitle langsung (jika disediakan) atau nama terformat
    final candidateTitle = trimmedWiki.isNotEmpty
        ? trimmedWiki
        : _toTitleCaseUnderscore(normalizedName);

    if (candidateTitle.isNotEmpty) {
      final fromTitle = await _fetchBitmapForTitle(candidateTitle, normalizedName);
      if (fromTitle != null) {
        _cache[cacheKey] = fromTitle;
        return fromTitle;
      }
    }

    // 5. Auto-search fallback lewat MediaWiki Search API untuk rookie / reserve
    if (normalizedName.isNotEmpty) {
      final fromSearch = await _searchAndFetchPortrait(
        normalizedName,
        isF1: isF1,
      );
      if (fromSearch != null) {
        _cache[cacheKey] = fromSearch;
        return fromSearch;
      }
    }

    _cache[cacheKey] = null;
    return null;
  }

  Future<String?> _fetchCommonsThumbUrl(
    String fileName,
    String debugName,
  ) async {
    final normalizedFile =
        fileName.startsWith('File:') ? fileName : 'File:$fileName';
    final encoded = Uri.encodeQueryComponent(normalizedFile);
    final url =
        'https://commons.wikimedia.org/w/api.php?action=query&titles=$encoded&prop=imageinfo&iiprop=url&iiurlwidth=400&format=json&origin=*';
    try {
      final response = await http
          .get(Uri.parse(url), headers: _requestHeaders)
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
          if (value.containsKey('missing')) continue;
          final imageinfo = value['imageinfo'];
          if (imageinfo is List && imageinfo.isNotEmpty) {
            final first = imageinfo.first;
            if (first is Map<String, dynamic>) {
              final thumb = ((first['thumburl'] as String?) ?? '').trim();
              if (isBitmapImageUrl(thumb)) return thumb;
              final raw = ((first['url'] as String?) ?? '').trim();
              if (isBitmapImageUrl(raw)) return raw;
            }
          }
        }
      }
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('[PortraitService] Commons timeout for $debugName');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[PortraitService] Commons error ($debugName): $e');
      }
    }
    return null;
  }

  String _toTitleCaseUnderscore(String input) {
    final parts = input
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .map(
          (w) => w.length > 1
              ? '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}'
              : w.toUpperCase(),
        )
        .toList();
    return parts.join('_');
  }

  Future<String?> _fetchBitmapForTitle(String rawTitle, String debugName) async {
    String decodedOnce = rawTitle;
    try {
      decodedOnce = Uri.decodeComponent(rawTitle);
    } catch (_) {
      decodedOnce = rawTitle;
    }
    final encoded = Uri.encodeComponent(decodedOnce);

    // Wikipedia REST summary (utamakan thumbnail bitmap, hindari SVG)
    final restUrl =
        'https://en.wikipedia.org/api/rest_v1/page/summary/$encoded';
    final fromRest = await _fetchFromRestSummary(restUrl, debugName);
    if (fromRest != null) return fromRest;

    // MediaWiki pageimages (pithumbsize=400 selalu mengembalikan bitmap PNG/JPG)
    final mwUrl =
        'https://en.wikipedia.org/w/api.php?action=query&titles=$encoded&prop=pageimages&format=json&pithumbsize=400&origin=*';
    return _fetchFromMediaWiki(mwUrl, debugName);
  }

  Future<String?> _searchAndFetchPortrait(
    String name, {
    required bool isF1,
  }) async {
    final suffix = isF1 ? 'racing driver' : 'motorcycle racer';
    final query = Uri.encodeComponent('$name $suffix');
    final searchUrl =
        'https://en.wikipedia.org/w/api.php?action=query&list=search&srsearch=$query&srlimit=3&format=json&origin=*';
    try {
      final response = await http
          .get(Uri.parse(searchUrl), headers: _requestHeaders)
          .timeout(_timeout);
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      final queryObj = decoded['query'];
      if (queryObj is! Map<String, dynamic>) return null;
      final results = queryObj['search'];
      if (results is! List || results.isEmpty) return null;

      for (final item in results) {
        if (item is Map<String, dynamic>) {
          final title = ((item['title'] as String?) ?? '').trim();
          if (title.isEmpty) continue;
          final img = await _fetchBitmapForTitle(
            title.replaceAll(' ', '_'),
            name,
          );
          if (img != null) return img;
        }
      }
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('[PortraitService] Search timeout for $name');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[PortraitService] Search error ($name): $e');
      }
    }
    return null;
  }

  Future<String?> _fetchFromRestSummary(String url, String name) async {
    try {
      final response = await http
          .get(Uri.parse(url), headers: _requestHeaders)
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
        debugPrint('[PortraitService] REST timeout for $name');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[PortraitService] REST error ($name): $e');
      }
    }
    return null;
  }

  Future<String?> _fetchFromMediaWiki(String url, String name) async {
    try {
      final response = await http
          .get(Uri.parse(url), headers: _requestHeaders)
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
        debugPrint('[PortraitService] MediaWiki timeout for $name');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[PortraitService] MediaWiki error ($name): $e');
      }
    }
    return null;
  }
}
