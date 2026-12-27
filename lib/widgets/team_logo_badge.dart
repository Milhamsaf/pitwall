import 'dart:async';
import 'dart:collection';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import '../core/theme/app_theme.dart';
import '../data/team_catalog.dart';
import '../services/wikimedia_headers.dart';

/// Service pemuat byte logo tim dengan concurrency limit (maks 3 paralel) &
/// cache hanya untuk hasil sukses (kegagalan jaringan/429 TIDAK di-cache permanen
/// sehingga otomatis retry saat widget dibuka ulang).
class TeamLogoService {
  TeamLogoService._();

  static final TeamLogoService instance = TeamLogoService._();

  static const int _maxConcurrent = 3;
  static const Duration _timeout = Duration(seconds: 8);

  final Map<String, Uint8List> _bytesCache = {};
  final Map<String, Future<Uint8List?>> _inFlight = {};
  int _activeCount = 0;
  final Queue<Completer<void>> _waitQueue = Queue<Completer<void>>();

  Future<void> _acquireSlot() async {
    if (_activeCount < _maxConcurrent) {
      _activeCount++;
      return;
    }
    final completer = Completer<void>();
    _waitQueue.add(completer);
    await completer.future;
  }

  void _releaseSlot() {
    if (_waitQueue.isNotEmpty) {
      _waitQueue.removeFirst().complete();
    } else if (_activeCount > 0) {
      _activeCount--;
    }
  }

  /// Mengambil byte PNG logo dari URL terverifikasi (`Special:FilePath/...?width=240`).
  Future<Uint8List?> getLogoBytes(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return Future.value(null);

    final cached = _bytesCache[trimmed];
    if (cached != null) return Future.value(cached);

    final existing = _inFlight[trimmed];
    if (existing != null) return existing;

    final future = _fetchBytes(trimmed);
    _inFlight[trimmed] = future;
    future.whenComplete(() => _inFlight.remove(trimmed));
    return future;
  }

  Future<Uint8List?> _fetchBytes(String url) async {
    await _acquireSlot();
    try {
      final response = await http
          .get(Uri.parse(url), headers: kWikimediaHeaders)
          .timeout(_timeout);
      if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
        final contentType = (response.headers['content-type'] ?? '').toLowerCase();
        // Pastikan bukan respons HTML error atau SVG mentah
        if (contentType.contains('image/') && !contentType.contains('svg')) {
          _bytesCache[url] = response.bodyBytes;
          return response.bodyBytes;
        }
      }
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('[TeamLogoService] Timeout: $url');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[TeamLogoService] Error: $e');
      }
    } finally {
      _releaseSlot();
    }
    // Sengaja TIDAK menyimpan kegagalan sementara agar bisa retry otomatis nanti
    return null;
  }
}

/// Badge logo tim F1 & MotoGP dengan pencocokan seri ketat (`isMotoGP`),
/// wadah kontras adaptif, dan fallback monogram 3 huruf bergradien.
class TeamLogoBadge extends StatefulWidget {
  final String teamName;
  final bool? isMotoGP;
  final Color? fallbackColor;
  final double size;
  final double borderRadius;

  const TeamLogoBadge({
    super.key,
    required this.teamName,
    this.isMotoGP,
    this.fallbackColor,
    this.size = 36,
    this.borderRadius = 10,
  });

  @override
  State<TeamLogoBadge> createState() => _TeamLogoBadgeState();
}

class _TeamLogoBadgeState extends State<TeamLogoBadge> {
  TeamInfo? _team;
  Future<Uint8List?>? _logoFuture;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant TeamLogoBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.teamName != widget.teamName ||
        oldWidget.isMotoGP != widget.isMotoGP) {
      _resolve();
    }
  }

  void _resolve() {
    _team = TeamCatalog.findTeam(widget.teamName, isMotoGP: widget.isMotoGP);
    final hasLocalAsset =
        _team?.assetPath != null && _team!.assetPath!.trim().isNotEmpty;
    if (hasLocalAsset) {
      // Tidak perlu memanggil jaringan jika aset PNG lokal sudah tersedia
      _logoFuture = null;
      return;
    }
    final url = _team?.logoUrl ?? '';
    if (url.isNotEmpty) {
      _logoFuture = TeamLogoService.instance.getLogoBytes(url);
    } else {
      _logoFuture = null;
    }
  }

  String _code() {
    if (_team != null) return _team!.code;
    final cleaned =
        widget.teamName.replaceAll(RegExp(r'[^A-Za-z]'), '').toUpperCase();
    if (cleaned.length >= 3) return cleaned.substring(0, 3);
    return cleaned.isEmpty ? (widget.isMotoGP == true ? 'MGP' : 'F1') : cleaned;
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
            accent.withValues(alpha: 0.48),
            AppColors.surfaceElevated,
          ],
        ),
        border: Border.all(
          color: accent.withValues(alpha: 0.65),
          width: 1.1,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        _code(),
        maxLines: 1,
        style: GoogleFonts.rajdhani(
          color: AppColors.textPrimary,
          fontSize: (widget.size * 0.36).clamp(8.5, 22.0),
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
          height: 1.0,
        ),
      ),
    );
  }

  Widget _buildFramedLogo(Widget child) {
    final accent = _accent();
    final preferDark = _team?.preferDarkBg ?? false;
    final pad = widget.size >= 36 ? 5.0 : (widget.size >= 24 ? 3.5 : 2.0);

    return Container(
      width: widget.size,
      height: widget.size,
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        gradient: preferDark
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF141E33), Color(0xFF0A101E)],
              )
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF3F6FB), Color(0xFFE2E8F4)],
              ),
        border: Border.all(
          color: accent.withValues(alpha: 0.6),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          (widget.borderRadius - 2).clamp(2, 20),
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 1. Prioritaskan aset logo lokal PNG (instan, tajam, anti rate-limit & offline-ready)
    final assetPath = _team?.assetPath?.trim();
    if (assetPath != null && assetPath.isNotEmpty) {
      return _buildFramedLogo(
        Image.asset(
          assetPath,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => _buildFallback(),
        ),
      );
    }

    // 2. Fallback network jika tim belum punya aset lokal
    final future = _logoFuture;
    if (future == null) return _buildFallback();

    return FutureBuilder<Uint8List?>(
      future: future,
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null || bytes.isEmpty) {
          return _buildFallback();
        }
        return _buildFramedLogo(
          Image.memory(
            bytes,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => _buildFallback(),
          ),
        );
      },
    );
  }
}
