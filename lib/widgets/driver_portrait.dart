import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import '../services/portrait_service.dart';
import '../services/wikimedia_headers.dart';

/// Widget potret pembalap/legenda (`BoxFit.cover`, `Alignment.topCenter`)
/// dengan fallback otomatis ke avatar gradien PitWall (nomor balap / inisial)
/// sehingga tidak pernah menampilkan ikon broken image.
class DriverPortrait extends StatefulWidget {
  final String name;
  final String? code;
  final String? number;
  final String? wikiTitle;
  final bool isF1;
  final Color accentColor;
  final double size;

  const DriverPortrait({
    super.key,
    required this.name,
    this.code,
    this.number,
    this.wikiTitle,
    this.isF1 = false,
    required this.accentColor,
    this.size = 64,
  });

  @override
  State<DriverPortrait> createState() => _DriverPortraitState();
}

class _DriverPortraitState extends State<DriverPortrait> {
  late Future<String?> _portraitFuture;

  @override
  void initState() {
    super.initState();
    _portraitFuture = _fetch();
  }

  @override
  void didUpdateWidget(covariant DriverPortrait oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.name != widget.name ||
        oldWidget.wikiTitle != widget.wikiTitle ||
        oldWidget.code != widget.code) {
      _portraitFuture = _fetch();
    }
  }

  Future<String?> _fetch() {
    return PortraitService.instance.getPortraitUrl(
      name: widget.name,
      code: widget.code,
      wikiTitle: widget.wikiTitle,
      isF1: widget.isF1,
    );
  }

  String _fallbackLabel() {
    if (widget.number != null && widget.number!.isNotEmpty) {
      return '#${widget.number}';
    }
    final parts = widget.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    if (parts.isNotEmpty) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return 'PW';
  }

  Widget _buildFallback() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            widget.accentColor.withValues(alpha: 0.45),
            AppColors.surfaceElevated,
            AppColors.surfaceLow,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        _fallbackLabel(),
        style: GoogleFonts.rajdhani(
          color: AppColors.textPrimary,
          fontSize: widget.size * 0.34,
          fontWeight: FontWeight.w700,
          height: 1.0,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.size,
      height: widget.size,
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            widget.accentColor,
            widget.accentColor.withValues(alpha: 0.35),
          ],
        ),
      ),
      child: ClipOval(
        child: FutureBuilder<String?>(
          future: _portraitFuture,
          builder: (context, snapshot) {
            final url = snapshot.data;
            if (url != null && url.isNotEmpty) {
              return Image.network(
                url,
                headers: isWikimediaUrl(url) ? kWikimediaHeaders : null,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (_, _, _) => _buildFallback(),
              );
            }
            return _buildFallback();
          },
        ),
      ),
    );
  }
}
