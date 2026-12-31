import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/motorsport_profiles.dart';
import '../services/portrait_service.dart';
import '../services/wikimedia_headers.dart';

/// Widget potret pembalap/rider/legenda (`BoxFit.cover`, `Alignment.topCenter`)
/// yang otomatis menyelesaikan profil (`commonsPortraitFile`, `wikiTitle`, `number`)
/// serta menyediakan fallback nomor balap (`#93`, `#89`, dll.) beraksen warna tim
/// yang tajam di Light Mode maupun Dark Mode.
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
  DriverCharacterProfile? _profile;
  late Future<String?> _portraitFuture;

  @override
  void initState() {
    super.initState();
    _profile = MotorsportProfiles.findDriver(widget.name, code: widget.code);
    _portraitFuture = _fetch();
  }

  @override
  void didUpdateWidget(covariant DriverPortrait oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.name != widget.name ||
        oldWidget.wikiTitle != widget.wikiTitle ||
        oldWidget.code != widget.code ||
        oldWidget.isF1 != widget.isF1) {
      _profile = MotorsportProfiles.findDriver(widget.name, code: widget.code);
      _portraitFuture = _fetch();
    }
  }

  Future<String?> _fetch() {
    final effectiveWiki =
        (widget.wikiTitle != null && widget.wikiTitle!.trim().isNotEmpty)
            ? widget.wikiTitle!.trim()
            : _profile?.wikiTitle;
    final effectiveCommons =
        !widget.isF1 ? _profile?.commonsPortraitFile : null;

    return PortraitService.instance.getPortraitUrl(
      name: widget.name,
      code: widget.code ?? _profile?.code,
      wikiTitle: effectiveWiki,
      commonsFile: effectiveCommons,
      isF1: widget.isF1,
    );
  }

  String _fallbackLabel() {
    final explicitNum = widget.number?.trim() ?? '';
    if (explicitNum.isNotEmpty) {
      return explicitNum.startsWith('#') ? explicitNum : '#$explicitNum';
    }
    final profileNum = _profile?.number.trim() ?? '';
    if (profileNum.isNotEmpty) {
      return profileNum.startsWith('#') ? profileNum : '#$profileNum';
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
    // Wadah badge nomor beraksen warna tim dengan latar gelap-tinting
    // sehingga teks nomor (#93, #89, dll.) selalu kontras di Light & Dark Mode.
    final topTone = Color.lerp(
      widget.accentColor,
      const Color(0xFF0F172A),
      0.42,
    )!;
    const bottomTone = Color(0xFF0B1120);

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            topTone,
            const Color(0xFF152036),
            bottomTone,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        _fallbackLabel(),
        maxLines: 1,
        style: GoogleFonts.rajdhani(
          color: Colors.white,
          fontSize: widget.size * 0.34,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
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
                headers: (!kIsWeb && isWikimediaUrl(url))
                    ? kWikimediaHeaders
                    : null,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                filterQuality: FilterQuality.medium,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return _buildFallback();
                },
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
