import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';

class PitWallLogo extends StatelessWidget {
  final double iconSize;
  final double fontSize;
  final bool stacked;
  final Color? textColor;

  const PitWallLogo({
    super.key,
    this.iconSize = 24,
    this.fontSize = 19,
    this.stacked = false,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedTextColor = textColor ?? PitWallPalette.of(context).textPrimary;
    final mark = SizedBox(
      width: iconSize,
      height: iconSize * (20 / 24),
      child: CustomPaint(painter: _PitWallMarkPainter()),
    );

    final wordmark = Text(
      'PitWall',
      style: GoogleFonts.inter(
        color: resolvedTextColor,
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        fontStyle: FontStyle.italic,
        letterSpacing: -0.4,
        height: 1.0,
      ),
    );

    if (stacked) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          const SizedBox(height: 12),
          wordmark,
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 8),
        wordmark,
      ],
    );
  }
}

class _PitWallMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 36;
    final sy = size.height / 28;

    final f1Paint = Paint()
      ..color = AppColors.f1Red
      ..style = PaintingStyle.fill;

    final motoPaint = Paint()
      ..color = AppColors.motoGpOrange
      ..style = PaintingStyle.fill;

    // Stitch double-chevron motorsport emblem (>>)
    final leftChevron = Path()
      ..moveTo(9 * sx, 2 * sy)
      ..lineTo(19 * sx, 14 * sy)
      ..lineTo(9 * sx, 26 * sy)
      ..lineTo(3 * sx, 26 * sy)
      ..lineTo(13 * sx, 14 * sy)
      ..lineTo(3 * sx, 2 * sy)
      ..close();

    final rightChevron = Path()
      ..moveTo(21 * sx, 2 * sy)
      ..lineTo(31 * sx, 14 * sy)
      ..lineTo(21 * sx, 26 * sy)
      ..lineTo(15 * sx, 26 * sy)
      ..lineTo(25 * sx, 14 * sy)
      ..lineTo(15 * sx, 2 * sy)
      ..close();

    canvas.drawPath(leftChevron, f1Paint);
    canvas.drawPath(rightChevron, motoPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
