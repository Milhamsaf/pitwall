import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'openf1_service.dart';

/// Service pemuat foto potret pembalap & legenda dengan in-memory cache (timeout 8 detik).
///
/// Urutan fallback:
/// 1. `headshot_url` dari OpenF1Service (khusus pembalap F1 aktif)
/// 2. Wikipedia REST API `thumbnail.source`
/// 3. Wikipedia REST API `originalimage.source`
/// 4. MediaWiki API `pageimages` (`pithumbsize=500&origin=*`, aman CORS)
class PortraitService {
  PortraitService._();

  static final PortraitService instance = PortraitService._();

  static const Duration _timeout = Duration(seconds: 8);
  final Map<String, String?> _cache = {};

  Future<String?> getPortraitUrl({
    required String name,
    String? code,
    String? wikiTitle,
    bool isF1 = false,
  }) async {
    final cacheKey = '${isF1 ? 'f1' : 'gen'}:${wikiTitle ?? name.toLowerCase()}';
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey];
    }

    // 1. Prioritaskan headshot OpenF1 untuk pembalap F1 aktif
    if (isF1) {
      final openF1Url = OpenF1Service.instance.getCachedHeadshotUrl(
        name,
        code: code,
      );
      if (openF1Url != null && openF1Url.isNotEmpty) {
        _cache[cacheKey] = openF1Url;
        return openF1Url;
      }
    }

    final resolvedTitle = (wikiTitle != null && wikiTitle.trim().isNotEmpty)
        ? wikiTitle.trim()
        : name.trim().replaceAll(' ', '_');
    if (resolvedTitle.isEmpty) {
      _cache[cacheKey] = null;
      return null;
    }

    // Encode dengan aman termasuk karakter beraksen (mis. Marc_Márquez, Maverick_Viñales)
    final decodedOnce = Uri.decodeComponent(resolvedTitle);
    final encoded = Uri.encodeComponent(decodedOnce);

    // 2 & 3. Wikipedia REST API (thumbnail.source -> originalimage.source)
    final restUrl =
        'https://en.wikipedia.org/api/rest_v1/page/summary/$encoded';
    final fromRest = await _fetchFromRestSummary(restUrl, name);
    if (fromRest != null) {
      _cache[cacheKey] = fromRest;
      return fromRest;
    }

    // 4. Fallback MediaWiki pageimages API (aman CORS dengan origin=*)
    final mwUrl =
        'https://en.wikipedia.org/w/api.php?action=query&titles=$encoded&prop=pageimages&format=json&pithumbsize=500&origin=*';
    final fromMw = await _fetchFromMediaWiki(mwUrl, name);
    _cache[cacheKey] = fromMw;
    return fromMw;
  }

  Future<String?> _fetchFromRestSummary(String url, String name) async {
    try {
      final response = await http.get(Uri.parse(url)).timeout(_timeout);
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;

      final thumb = decoded['thumbnail'];
      if (thumb is Map<String, dynamic>) {
        final src = ((thumb['source'] as String?) ?? '').trim();
        if (src.startsWith('http')) return src;
      }
      final original = decoded['originalimage'];
      if (original is Map<String, dynamic>) {
        final src = ((original['source'] as String?) ?? '').trim();
        if (src.startsWith('http')) return src;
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
      final response = await http.get(Uri.parse(url)).timeout(_timeout);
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
            if (src.startsWith('http')) return src;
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
