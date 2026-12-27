import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Service pemuat gambar peta/foto sirkuit asli dari Wikipedia REST API
/// (`https://en.wikipedia.org/api/rest_v1/page/summary/<wikiTitle>`, aman CORS).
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

    final url = 'https://en.wikipedia.org/api/rest_v1/page/summary/$trimmed';
    try {
      final response = await http.get(Uri.parse(url)).timeout(_timeout);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final thumb = decoded['thumbnail'];
          if (thumb is Map<String, dynamic>) {
            final src = ((thumb['source'] as String?) ?? '').trim();
            if (src.startsWith('http')) {
              _cache[trimmed] = src;
              return src;
            }
          }
          final original = decoded['originalimage'];
          if (original is Map<String, dynamic>) {
            final src = ((original['source'] as String?) ?? '').trim();
            if (src.startsWith('http')) {
              _cache[trimmed] = src;
              return src;
            }
          }
        }
      }
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('[CircuitMediaService] Timeout fetching image for $trimmed');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CircuitMediaService] Error fetching image ($trimmed): $e');
      }
    }

    _cache[trimmed] = null;
    return null;
  }
}
