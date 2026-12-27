import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'openf1_service.dart';

/// Service pemuat foto potret pembalap & legenda dengan in-memory cache (timeout 8 detik).
///
/// Prioritas:
/// 1. `headshot_url` dari OpenF1Service untuk pembalap F1 aktif jika tersedia.
/// 2. Wikipedia REST API (`page/summary/<wikiTitle>`, field `thumbnail.source` atau `originalimage.source`).
/// 3. Mengembalikan `null` jika gagal/offline agar `DriverPortrait` menampilkan avatar gradien PitWall.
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

    // 1. Cek headshot OpenF1 terlebih dahulu untuk pembalap F1 aktif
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

    // 2. Wikipedia REST API summary thumbnail / originalimage
    final resolvedTitle = (wikiTitle != null && wikiTitle.trim().isNotEmpty)
        ? wikiTitle.trim()
        : name.trim().replaceAll(' ', '_');
    if (resolvedTitle.isEmpty) {
      _cache[cacheKey] = null;
      return null;
    }

    final url =
        'https://en.wikipedia.org/api/rest_v1/page/summary/$resolvedTitle';
    try {
      final response = await http.get(Uri.parse(url)).timeout(_timeout);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final thumb = decoded['thumbnail'];
          if (thumb is Map<String, dynamic>) {
            final src = ((thumb['source'] as String?) ?? '').trim();
            if (src.startsWith('http')) {
              _cache[cacheKey] = src;
              return src;
            }
          }
          final original = decoded['originalimage'];
          if (original is Map<String, dynamic>) {
            final src = ((original['source'] as String?) ?? '').trim();
            if (src.startsWith('http')) {
              _cache[cacheKey] = src;
              return src;
            }
          }
        }
      }
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('[PortraitService] Timeout fetching portrait for $name');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[PortraitService] Error fetching portrait ($name): $e');
      }
    }

    _cache[cacheKey] = null;
    return null;
  }
}
