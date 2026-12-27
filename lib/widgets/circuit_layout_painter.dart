import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Widget pembungkus praktis untuk menampilkan peta lintasan sirkuit.
class CircuitTrackView extends StatelessWidget {
  final String circuitId;
  final Color accentColor;
  final double height;
  final double strokeWidth;
  final bool showGlow;
  final bool showDirectionArrow;

  const CircuitTrackView({
    super.key,
    required this.circuitId,
    required this.accentColor,
    this.height = 56,
    this.strokeWidth = 2.2,
    this.showGlow = true,
    this.showDirectionArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: CircuitLayoutPainter(
          circuitId: circuitId,
          accentColor: accentColor,
          strokeWidth: strokeWidth,
          showGlow: showGlow,
          showDirectionArrow: showDirectionArrow,
        ),
      ),
    );
  }
}

/// CustomPainter peta vektor sirkuit khas (bergaris tegas, glow aksen seri,
/// titik start/finish, dan panah arah balapan) untuk 24 sirkuit F1 & 15 sirkuit MotoGP.
class CircuitLayoutPainter extends CustomPainter {
  final String circuitId;
  final Color accentColor;
  final double strokeWidth;
  final bool showGlow;
  final bool showDirectionArrow;

  const CircuitLayoutPainter({
    required this.circuitId,
    required this.accentColor,
    this.strokeWidth = 2.2,
    this.showGlow = true,
    this.showDirectionArrow = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const vw = 160.0;
    const vh = 90.0;
    final scale = (size.width / vw).clamp(0.0, size.height / vh);
    final dx = (size.width - vw * scale) / 2;
    final dy = (size.height - vh * scale) / 2;

    Offset toCanvas(Offset p) => Offset(dx + p.dx * scale, dy + p.dy * scale);

    final spec = _trackSpec(circuitId);
    final pts = spec.points.map(toCanvas).toList();
    final path = _buildRoundedCornerPath(pts, cornerFraction: spec.cornerRoundness);

    if (showGlow) {
      final glowPaint = Paint()
        ..color = accentColor.withValues(alpha: 0.34)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 2.9
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5);
      canvas.drawPath(path, glowPaint);
    }

    final trackPaint = Paint()
      ..color = AppColors.textPrimary.withValues(alpha: 0.94)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, trackPaint);

    // Titik start/finish pada segmen indeks startSegment (default 0 -> 1)
    final i0 = spec.startSegment % pts.length;
    final i1 = (i0 + 1) % pts.length;
    final p0 = pts[i0];
    final p1 = pts[i1];
    final startPos = Offset.lerp(p0, p1, 0.46)!;
    final dir = p1 - p0;
    final angle = math.atan2(dir.dy, dir.dx);

    // Halo & titik start/finish
    final haloPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.36)
      ..style = PaintingStyle.fill;
    final dotPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    canvas.drawCircle(startPos, strokeWidth * 2.4, haloPaint);
    canvas.drawCircle(startPos, strokeWidth * 1.35, dotPaint);

    // Arah panah kecil tepat di depan titik start/finish
    if (showDirectionArrow && dir.distance > 1) {
      final arrowPos = Offset.lerp(p0, p1, 0.72)!;
      final arrowSize = (strokeWidth * 2.1).clamp(3.6, 7.5);
      canvas.save();
      canvas.translate(arrowPos.dx, arrowPos.dy);
      canvas.rotate(angle);
      final arrowPath = Path()
        ..moveTo(arrowSize, 0)
        ..lineTo(-arrowSize * 0.65, -arrowSize * 0.65)
        ..lineTo(-arrowSize * 0.25, 0)
        ..lineTo(-arrowSize * 0.65, arrowSize * 0.65)
        ..close();
      canvas.drawPath(arrowPath, dotPaint);
      canvas.restore();
    }
  }

  /// Membangun lintasan tertutup dengan sudut membulat presisi sehingga
  /// lurus tetap lurus dan tikungan tajam/hairpin tetap khas & berbeda tiap sirkuit.
  Path _buildRoundedCornerPath(
    List<Offset> pts, {
    double cornerFraction = 0.28,
  }) {
    final path = Path();
    final n = pts.length;
    if (n < 3) return path;

    for (var i = 0; i < n; i++) {
      final prev = pts[(i - 1 + n) % n];
      final curr = pts[i];
      final next = pts[(i + 1) % n];

      final vIn = curr - prev;
      final vOut = next - curr;
      final lenIn = vIn.distance;
      final lenOut = vOut.distance;
      final r = math.min(lenIn, lenOut) * cornerFraction;

      final pBefore = lenIn > 0 ? curr - (vIn / lenIn) * r : curr;
      final pAfter = lenOut > 0 ? curr + (vOut / lenOut) * r : curr;

      if (i == 0) {
        path.moveTo(pBefore.dx, pBefore.dy);
      } else {
        path.lineTo(pBefore.dx, pBefore.dy);
      }
      path.quadraticBezierTo(curr.dx, curr.dy, pAfter.dx, pAfter.dy);
    }
    path.close();
    return path;
  }

  _TrackSpec _trackSpec(String id) {
    switch (id) {
      // ==================== FORMULA 1 (24) ====================
      case 'albert_park':
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(18, 66),
            Offset(56, 66),
            Offset(68, 56),
            Offset(92, 54),
            Offset(118, 44),
            Offset(142, 28),
            Offset(132, 16),
            Offset(102, 24),
            Offset(84, 34),
            Offset(60, 20),
            Offset(30, 26),
            Offset(14, 48),
          ],
        );
      case 'bahrain':
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(24, 74),
            Offset(118, 74),
            Offset(132, 56),
            Offset(96, 52),
            Offset(116, 32),
            Offset(88, 16),
            Offset(74, 38),
            Offset(56, 22),
            Offset(42, 46),
            Offset(20, 42),
          ],
        );
      case 'jeddah':
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(16, 74),
            Offset(48, 64),
            Offset(76, 54),
            Offset(106, 42),
            Offset(136, 28),
            Offset(148, 18),
            Offset(136, 14),
            Offset(110, 28),
            Offset(88, 34),
            Offset(64, 48),
            Offset(36, 56),
            Offset(12, 66),
          ],
        );
      case 'suzuka':
        // True crossing Figure-Eight layout!
        return const _TrackSpec(
          startSegment: 0,
          cornerRoundness: 0.34,
          points: [
            Offset(22, 68),
            Offset(66, 68),
            Offset(82, 46),
            Offset(110, 20),
            Offset(144, 18),
            Offset(146, 38),
            Offset(118, 56),
            Offset(88, 44),
            Offset(64, 24),
            Offset(30, 20),
            Offset(14, 36),
            Offset(34, 52),
          ],
        );
      case 'shanghai':
        // Iconic snail Turn 1-2 + ultra-long back straight
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(26, 72),
            Offset(92, 72),
            Offset(98, 56),
            Offset(80, 52),
            Offset(84, 62),
            Offset(118, 44),
            Offset(144, 24),
            Offset(130, 16),
            Offset(54, 18),
            Offset(44, 36),
            Offset(64, 44),
            Offset(30, 48),
            Offset(18, 60),
          ],
        );
      case 'miami':
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(18, 68),
            Offset(78, 68),
            Offset(104, 56),
            Offset(144, 50),
            Offset(140, 26),
            Offset(112, 22),
            Offset(94, 34),
            Offset(76, 18),
            Offset(52, 28),
            Offset(38, 18),
            Offset(20, 38),
          ],
        );
      case 'imola':
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(142, 56),
            Offset(96, 62),
            Offset(62, 72),
            Offset(26, 70),
            Offset(16, 48),
            Offset(36, 30),
            Offset(62, 34),
            Offset(84, 20),
            Offset(112, 28),
            Offset(134, 24),
            Offset(146, 40),
          ],
        );
      case 'monaco':
        return const _TrackSpec(
          startSegment: 0,
          cornerRoundness: 0.24,
          points: [
            Offset(26, 74),
            Offset(54, 68),
            Offset(52, 54),
            Offset(76, 48),
            Offset(108, 46),
            Offset(142, 32),
            Offset(132, 16),
            Offset(114, 26),
            Offset(102, 16),
            Offset(82, 24),
            Offset(58, 22),
            Offset(38, 36),
            Offset(20, 52),
          ],
        );
      case 'montreal':
        // Long island ribbon with Wall of Champions chicane & hairpin
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(20, 54),
            Offset(58, 64),
            Offset(98, 60),
            Offset(142, 54),
            Offset(146, 38),
            Offset(112, 32),
            Offset(80, 36),
            Offset(46, 26),
            Offset(16, 32),
          ],
        );
      case 'barcelona':
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(24, 72),
            Offset(118, 72),
            Offset(136, 54),
            Offset(124, 24),
            Offset(94, 18),
            Offset(78, 38),
            Offset(58, 22),
            Offset(34, 30),
            Offset(44, 48),
            Offset(20, 54),
          ],
        );
      case 'red_bull_ring':
        return const _TrackSpec(
          startSegment: 0,
          cornerRoundness: 0.22,
          points: [
            Offset(24, 72),
            Offset(112, 70),
            Offset(140, 52),
            Offset(114, 18),
            Offset(82, 34),
            Offset(60, 18),
            Offset(28, 36),
            Offset(18, 56),
          ],
        );
      case 'silverstone':
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(34, 72),
            Offset(82, 74),
            Offset(102, 56),
            Offset(138, 58),
            Offset(142, 32),
            Offset(110, 16),
            Offset(88, 36),
            Offset(68, 16),
            Offset(42, 24),
            Offset(20, 46),
          ],
        );
      case 'spa':
        // Iconic La Source -> Eau Rouge -> Kemmel Straight -> Pouhon -> Blanchimont
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(22, 62),
            Offset(40, 44),
            Offset(68, 18),
            Offset(116, 16),
            Offset(144, 28),
            Offset(128, 48),
            Offset(98, 42),
            Offset(104, 62),
            Offset(72, 74),
            Offset(38, 74),
          ],
        );
      case 'hungaroring':
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(24, 72),
            Offset(106, 72),
            Offset(136, 56),
            Offset(118, 38),
            Offset(134, 22),
            Offset(98, 16),
            Offset(74, 30),
            Offset(56, 18),
            Offset(36, 36),
            Offset(58, 50),
            Offset(20, 54),
          ],
        );
      case 'zandvoort':
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(22, 72),
            Offset(98, 72),
            Offset(134, 54),
            Offset(130, 26),
            Offset(104, 16),
            Offset(92, 42),
            Offset(66, 22),
            Offset(44, 38),
            Offset(22, 30),
            Offset(16, 54),
          ],
        );
      case 'monza':
        // Temple of Speed: massive straight, chicanes, Lesmos, Ascari, Parabolica
        return const _TrackSpec(
          startSegment: 0,
          cornerRoundness: 0.22,
          points: [
            Offset(22, 74),
            Offset(126, 74),
            Offset(144, 56),
            Offset(134, 34),
            Offset(116, 20),
            Offset(78, 30),
            Offset(46, 22),
            Offset(22, 32),
            Offset(26, 56),
          ],
        );
      case 'baku':
        // Crisp 90-degree street grid + 2.2 km waterfront straight
        return const _TrackSpec(
          startSegment: 0,
          cornerRoundness: 0.16,
          points: [
            Offset(18, 74),
            Offset(138, 74),
            Offset(142, 48),
            Offset(114, 48),
            Offset(114, 22),
            Offset(78, 22),
            Offset(68, 40),
            Offset(46, 22),
            Offset(22, 28),
            Offset(22, 54),
          ],
        );
      case 'singapore':
        return const _TrackSpec(
          startSegment: 0,
          cornerRoundness: 0.18,
          points: [
            Offset(22, 72),
            Offset(108, 72),
            Offset(140, 62),
            Offset(140, 32),
            Offset(112, 20),
            Offset(96, 40),
            Offset(74, 20),
            Offset(46, 24),
            Offset(20, 42),
          ],
        );
      case 'cota':
        // Sharp uphill Turn 1 + sweeping Esses + long back straight
        return const _TrackSpec(
          startSegment: 0,
          cornerRoundness: 0.22,
          points: [
            Offset(20, 74),
            Offset(86, 74),
            Offset(144, 34),
            Offset(130, 16),
            Offset(96, 34),
            Offset(80, 22),
            Offset(66, 38),
            Offset(50, 26),
            Offset(32, 44),
            Offset(18, 56),
          ],
        );
      case 'mexico':
        return const _TrackSpec(
          startSegment: 0,
          cornerRoundness: 0.2,
          points: [
            Offset(20, 74),
            Offset(124, 74),
            Offset(140, 56),
            Offset(114, 46),
            Offset(132, 24),
            Offset(92, 18),
            Offset(66, 36),
            Offset(42, 22),
            Offset(22, 44),
          ],
        );
      case 'interlagos':
        // Anti-clockwise classic with infield switchbacks
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(132, 24),
            Offset(56, 18),
            Offset(20, 32),
            Offset(26, 62),
            Offset(68, 74),
            Offset(104, 68),
            Offset(80, 48),
            Offset(116, 46),
            Offset(142, 56),
          ],
        );
      case 'las_vegas':
        // Long Strip straight + iconic inverted loop
        return const _TrackSpec(
          startSegment: 0,
          cornerRoundness: 0.2,
          points: [
            Offset(20, 72),
            Offset(136, 72),
            Offset(144, 48),
            Offset(112, 44),
            Offset(102, 20),
            Offset(62, 18),
            Offset(52, 40),
            Offset(24, 36),
          ],
        );
      case 'lusail':
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(20, 74),
            Offset(128, 74),
            Offset(144, 48),
            Offset(122, 18),
            Offset(96, 34),
            Offset(74, 18),
            Offset(50, 38),
            Offset(30, 24),
            Offset(16, 52),
          ],
        );
      case 'yas_marina':
        // Twin long straights + hairpin + hotel marina section
        return const _TrackSpec(
          startSegment: 0,
          cornerRoundness: 0.2,
          points: [
            Offset(22, 74),
            Offset(114, 74),
            Offset(142, 58),
            Offset(126, 36),
            Offset(142, 22),
            Offset(96, 18),
            Offset(46, 26),
            Offset(20, 40),
            Offset(42, 54),
          ],
        );

      // ==================== MOTOGP (13 UNIQUE + 2 SHARED) ====================
      case 'buriram':
        // Distinct double-straight + tight Turn 3 & final hairpin
        return const _TrackSpec(
          startSegment: 0,
          cornerRoundness: 0.22,
          points: [
            Offset(22, 72),
            Offset(126, 72),
            Offset(142, 46),
            Offset(118, 20),
            Offset(86, 40),
            Offset(60, 20),
            Offset(24, 28),
            Offset(16, 54),
          ],
        );
      case 'termas':
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(22, 70),
            Offset(96, 72),
            Offset(142, 52),
            Offset(132, 24),
            Offset(86, 18),
            Offset(68, 40),
            Offset(44, 22),
            Offset(18, 42),
          ],
        );
      case 'jerez':
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(24, 72),
            Offset(112, 72),
            Offset(140, 52),
            Offset(124, 22),
            Offset(90, 34),
            Offset(66, 18),
            Offset(34, 30),
            Offset(18, 52),
          ],
        );
      case 'le_mans':
        return const _TrackSpec(
          startSegment: 0,
          cornerRoundness: 0.22,
          points: [
            Offset(22, 68),
            Offset(88, 72),
            Offset(124, 62),
            Offset(140, 36),
            Offset(112, 20),
            Offset(88, 38),
            Offset(64, 24),
            Offset(36, 22),
            Offset(20, 44),
          ],
        );
      case 'mugello':
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(20, 74),
            Offset(132, 74),
            Offset(144, 50),
            Offset(116, 26),
            Offset(88, 42),
            Offset(68, 18),
            Offset(38, 34),
            Offset(18, 48),
          ],
        );
      case 'assen':
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(26, 70),
            Offset(94, 74),
            Offset(134, 58),
            Offset(140, 28),
            Offset(108, 18),
            Offset(88, 40),
            Offset(60, 34),
            Offset(42, 18),
            Offset(18, 42),
          ],
        );
      case 'sachsenring':
        // Compact anti-clockwise technical loop + Waterfall plunge
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(124, 22),
            Offset(62, 18),
            Offset(24, 34),
            Offset(18, 62),
            Offset(54, 74),
            Offset(98, 70),
            Offset(138, 52),
            Offset(108, 42),
            Offset(136, 30),
          ],
        );
      case 'misano':
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(22, 72),
            Offset(98, 72),
            Offset(138, 60),
            Offset(140, 30),
            Offset(108, 24),
            Offset(88, 44),
            Offset(62, 20),
            Offset(30, 32),
            Offset(18, 54),
          ],
        );
      case 'mandalika':
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(24, 70),
            Offset(102, 72),
            Offset(140, 56),
            Offset(136, 28),
            Offset(104, 18),
            Offset(78, 34),
            Offset(54, 20),
            Offset(26, 32),
            Offset(18, 52),
          ],
        );
      case 'motegi':
        // Stop-and-go twin straights + 90-degree corner
        return const _TrackSpec(
          startSegment: 0,
          cornerRoundness: 0.18,
          points: [
            Offset(24, 74),
            Offset(118, 74),
            Offset(138, 56),
            Offset(108, 44),
            Offset(132, 22),
            Offset(76, 18),
            Offset(56, 38),
            Offset(28, 28),
            Offset(18, 54),
          ],
        );
      case 'phillip_island':
        // Long sweeping oceanic oval-plus-Southern-Loop
        return const _TrackSpec(
          startSegment: 0,
          cornerRoundness: 0.36,
          points: [
            Offset(20, 70),
            Offset(122, 72),
            Offset(144, 46),
            Offset(118, 20),
            Offset(84, 34),
            Offset(52, 20),
            Offset(20, 36),
          ],
        );
      case 'sepang':
        // Iconic parallel back-to-back straights + wide hairpins
        return const _TrackSpec(
          startSegment: 0,
          cornerRoundness: 0.22,
          points: [
            Offset(22, 74),
            Offset(122, 74),
            Offset(138, 58),
            Offset(78, 52),
            Offset(136, 28),
            Offset(102, 16),
            Offset(64, 36),
            Offset(36, 22),
            Offset(18, 50),
          ],
        );
      case 'valencia':
        // Compact anti-clockwise stadium track
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(134, 24),
            Offset(34, 24),
            Offset(18, 46),
            Offset(42, 70),
            Offset(84, 72),
            Offset(108, 54),
            Offset(74, 46),
            Offset(126, 48),
            Offset(142, 36),
          ],
        );
      default:
        return const _TrackSpec(
          startSegment: 0,
          points: [
            Offset(24, 72),
            Offset(112, 72),
            Offset(140, 50),
            Offset(124, 24),
            Offset(88, 32),
            Offset(58, 20),
            Offset(24, 34),
            Offset(18, 54),
          ],
        );
    }
  }

  @override
  bool shouldRepaint(covariant CircuitLayoutPainter oldDelegate) =>
      oldDelegate.circuitId != circuitId ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.showGlow != showGlow ||
      oldDelegate.showDirectionArrow != showDirectionArrow;
}

class _TrackSpec {
  final List<Offset> points;
  final int startSegment;
  final double cornerRoundness;

  const _TrackSpec({
    required this.points,
    this.startSegment = 0,
    this.cornerRoundness = 0.28,
  });
}
