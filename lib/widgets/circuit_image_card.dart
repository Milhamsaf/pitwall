import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../data/circuit_catalog.dart';
import '../services/circuit_media_service.dart';
import '../services/wikimedia_headers.dart';
import 'circuit_layout_painter.dart';

/// Widget visual sirkuit yang memuat peta/foto sirkuit asli dari Wikipedia REST API
/// dengan framing lembut agar kontras di tema Deep Midnight Navy, serta fallback
/// otomatis ke `CircuitLayoutPainter` saat offline atau gambar gagal dimuat.
class CircuitVisual extends StatefulWidget {
  final CircuitInfo circuit;
  final Color accentColor;
  final double height;
  final double borderRadius;
  final bool interactive;
  final bool showBottomGradient;

  const CircuitVisual({
    super.key,
    required this.circuit,
    required this.accentColor,
    this.height = 68,
    this.borderRadius = 14,
    this.interactive = false,
    this.showBottomGradient = false,
  });

  @override
  State<CircuitVisual> createState() => _CircuitVisualState();
}

class _CircuitVisualState extends State<CircuitVisual> {
  late Future<String?> _imageFuture;

  @override
  void initState() {
    super.initState();
    _imageFuture = _fetch();
  }

  @override
  void didUpdateWidget(covariant CircuitVisual oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.circuit.id != widget.circuit.id ||
        oldWidget.circuit.wikiTitle != widget.circuit.wikiTitle) {
      _imageFuture = _fetch();
    }
  }

  Future<String?> _fetch() {
    return CircuitMediaService.instance.getCircuitImageUrl(
      widget.circuit.wikiTitle,
    );
  }

  Widget _buildVectorFallback() {
    return Container(
      height: widget.height,
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: widget.accentColor.withValues(alpha: 0.28),
        ),
      ),
      child: CircuitTrackView(
        circuitId: widget.circuit.id,
        accentColor: widget.accentColor,
        height: widget.height - 16,
        strokeWidth: widget.height > 120 ? 3.0 : 2.0,
        showGlow: true,
        showDirectionArrow: true,
      ),
    );
  }

  Widget _buildNetworkImage(String url) {
    final isCompact = widget.height < 90;
    final img = Image.network(
      url,
      headers: isWikimediaUrl(url) ? kWikimediaHeaders : null,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return AnimatedOpacity(
            opacity: 1.0,
            duration: const Duration(milliseconds: 220),
            child: child,
          );
        }
        return Center(
          child: SizedBox(
            width: isCompact ? 16 : 22,
            height: isCompact ? 16 : 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: widget.accentColor,
            ),
          ),
        );
      },
      errorBuilder: (_, _, _) => _buildVectorFallback(),
    );

    final framedPlate = Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        // Latar biru-perak lembut agar peta lintasan bertinta gelap & nomor
        // tikungan tetap tajam tanpa terlihat seperti kotak putih kasar.
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFDCE4F2),
            Color(0xFFC8D4E8),
          ],
        ),
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: widget.accentColor.withValues(alpha: 0.38),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius - 1),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: EdgeInsets.all(isCompact ? 5 : 10),
              child: widget.interactive
                  ? InteractiveViewer(
                      minScale: 1.0,
                      maxScale: 3.5,
                      child: img,
                    )
                  : img,
            ),
            if (widget.showBottomGradient)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: widget.height * 0.36,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.surface.withValues(alpha: 0.82),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    return framedPlate;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.circuit.wikiTitle.trim().isEmpty) {
      return _buildVectorFallback();
    }

    return FutureBuilder<String?>(
      future: _imageFuture,
      builder: (context, snapshot) {
        final url = snapshot.data;
        if (url != null && url.isNotEmpty) {
          return _buildNetworkImage(url);
        }
        return _buildVectorFallback();
      },
    );
  }
}
