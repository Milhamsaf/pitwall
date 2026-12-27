import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import '../core/theme/app_theme.dart';
import '../data/team_catalog.dart';

/// Service pemuat logo tim F1 & MotoGP dengan in-memory cache dan timeout 8 detik.
///
/// Urutan sumber:
/// 1. Wikipedia REST API `thumbnail.source` / `originalimage.source`
/// 2. Fallback MediaWiki `pageimages` API (`origin=*`, aman CORS Web & Android)
class TeamLogoService {
  TeamLogoService._();

  static final TeamLogoService instance = TeamLogoService._();

  static const Duration _timeout = Duration(seconds: 8);
  final Map<String, String?> _cache = {};

  Future<String?> getLogoUrl(String wikiTitle) async {
    final trimmed = wikiTitle.trim();
    if (trimmed.isEmpty) return null;

    if (_cache.containsKey(trimmed)) {
      return _cache[trimmed];
    }

    final encoded = Uri.encodeComponent(trimmed);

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
        'https://en.wikipedia.org/w/api.php?action=query&titles=$encoded&prop=pageimages&format=json&pithumbsize=300&origin=*';
    final fromMw = await _fetchFromMediaWiki(mwUrl);
    _cache[trimmed] = fromMw;
    return fromMw;
  }

  Future<String?> _fetchFromRestSummary(String url) async {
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
        debugPrint('[TeamLogoService] REST timeout: $url');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[TeamLogoService] REST error: $e');
      }
    }
    return null;
  }

  Future<String?> _fetchFromMediaWiki(String url) async {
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
        debugPrint('[TeamLogoService] MediaWiki timeout: $url');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[TeamLogoService] MediaWiki error: $e');
      }
    }
    return null;
  }
}

/// Badge logo tim F1 & MotoGP dengan wadah lembut agar logo gelap/transparan
/// tetap kontras di tema Deep Midnight Navy, dan fallback kode 3 huruf bergradien.
class TeamLogoBadge extends StatefulWidget {
  final String teamName;
  final Color? fallbackColor;
  final double size;
  final double borderRadius;

  const TeamLogoBadge({
    super.key,
    required this.teamName,
    this.fallbackColor,
    this.size = 36,
    this.borderRadius = 10,
  });

  @override
  State<TeamLogoBadge> createState() => _TeamLogoBadgeState();
}

class _TeamLogoBadgeState extends State<TeamLogoBadge> {
  TeamInfo? _team;
  Future<String?>? _logoFuture;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant TeamLogoBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.teamName != widget.teamName) {
      _resolve();
    }
  }

  void _resolve() {
    _team = TeamCatalog.findTeam(widget.teamName);
    if (_team != null) {
      _logoFuture = TeamLogoService.instance.getLogoUrl(_team!.wikiTitle);
    } else {
      _logoFuture = null;
    }
  }

  String _code() {
    if (_team != null) return _team!.code;
    final cleaned =
        widget.teamName.replaceAll(RegExp(r'[^A-Za-z]'), '').toUpperCase();
    if (cleaned.length >= 3) return cleaned.substring(0, 3);
    return cleaned.isEmpty ? 'F1' : cleaned;
  }

  Color _accent() {
    if (_team != null) return Color(_team!.colorValue);
    return widget.fallbackColor ?? AppColors.primary;
  }

  Widget _buildFallback() {
    final accent = _accent();
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.42),
            AppColors.surfaceElevated,
          ],
        ),
        border: Border.all(
          color: accent.withValues(alpha: 0.55),
          width: 1,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        _code(),
        maxLines: 1,
        style: GoogleFonts.rajdhani(
          color: AppColors.textPrimary,
          fontSize: (widget.size * 0.35).clamp(8.5, 16.0),
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          height: 1.0,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final future = _logoFuture;
    if (future == null) return _buildFallback();

    final accent = _accent();
    return FutureBuilder<String?>(
      future: future,
      builder: (context, snapshot) {
        final url = snapshot.data;
        if (url == null || url.isEmpty) {
          return _buildFallback();
        }
        return Container(
          width: widget.size,
          height: widget.size,
          padding: EdgeInsets.all(widget.size >= 32 ? 4 : 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFE6ECF7),
                Color(0xFFD2DCEE),
              ],
            ),
            border: Border.all(
              color: accent.withValues(alpha: 0.55),
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              (widget.borderRadius - 2).clamp(2, 20),
            ),
            child: Image.network(
              url,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => _buildFallback(),
            ),
          ),
        );
      },
    );
  }
}
