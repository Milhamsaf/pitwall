import 'dart:convert';
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class MotorsportCoverPreset {
  final String id;
  final String label;
  final Color primaryColor;
  final Color secondaryColor;
  final bool hasCheckered;

  const MotorsportCoverPreset({
    required this.id,
    required this.label,
    required this.primaryColor,
    required this.secondaryColor,
    this.hasCheckered = false,
  });
}

const List<MotorsportCoverPreset> kMotorsportCoverPresets = [
  MotorsportCoverPreset(
    id: 'dual_grid',
    label: 'PitWall Dual Grid',
    primaryColor: AppColors.f1Red,
    secondaryColor: AppColors.motoGpOrange,
    hasCheckered: true,
  ),
  MotorsportCoverPreset(
    id: 'night_carbon',
    label: 'Night Carbon',
    primaryColor: Color(0xFF1E293B),
    secondaryColor: Color(0xFF38BDF8),
  ),
  MotorsportCoverPreset(
    id: 'f1_crimson',
    label: 'F1 Crimson Speed',
    primaryColor: AppColors.f1Red,
    secondaryColor: Color(0xFF7F1D1D),
    hasCheckered: true,
  ),
  MotorsportCoverPreset(
    id: 'motogp_sunset',
    label: 'MotoGP Sunset',
    primaryColor: AppColors.motoGpOrange,
    secondaryColor: Color(0xFF9A3412),
  ),
  MotorsportCoverPreset(
    id: 'checkered_paddock',
    label: 'Checkered Gold',
    primaryColor: AppColors.metallicGold,
    secondaryColor: Color(0xFF1E293B),
    hasCheckered: true,
  ),
];

/// Widget latar belakang (Cover Banner) motorsport untuk kartu Profil & Edit Profil.
/// Mendukung foto upload galeri (`coverBase64`) maupun 5 preset motorsport bawaan
/// dengan overlay gradien gelap halus agar avatar & teks selalu kontras.
class ProfileCoverBanner extends StatelessWidget {
  final String coverBase64;
  final String coverPreset;
  final double borderRadius;

  const ProfileCoverBanner({
    super.key,
    required this.coverBase64,
    required this.coverPreset,
    this.borderRadius = 20,
  });

  MotorsportCoverPreset _resolvePreset() {
    final key = coverPreset.trim().isEmpty ? 'dual_grid' : coverPreset.trim();
    return kMotorsportCoverPresets.firstWhere(
      (p) => p.id == key,
      orElse: () => kMotorsportCoverPresets.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final preset = _resolvePreset();

    Widget? customPhoto;
    if (coverBase64.isNotEmpty) {
      try {
        final bytes = base64Decode(coverBase64);
        customPhoto = Image.memory(
          bytes,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          gaplessPlayback: true,
        );
      } catch (_) {}
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (customPhoto != null)
            customPhoto
          else ...[
            // Base motorsport gradient
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    preset.primaryColor.withValues(alpha: 0.42),
                    const Color(0xFF0A1429),
                    preset.secondaryColor.withValues(alpha: 0.34),
                  ],
                ),
              ),
            ),
            // Radial spotlight accent
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.0, -0.55),
                  radius: 0.95,
                  colors: [
                    preset.primaryColor.withValues(alpha: 0.28),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            // Racing stripes & optional checkered pattern
            CustomPaint(
              painter: _CoverRacingPainter(
                accent: preset.primaryColor,
                secondary: preset.secondaryColor,
                hasCheckered: preset.hasCheckered,
              ),
            ),
          ],

          // Smooth dark scrim overlay so avatar, display name, and buttons stay super legible
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.48, 1.0],
                colors: [
                  const Color(0xFF050B18).withValues(
                    alpha: customPhoto != null ? 0.34 : 0.14,
                  ),
                  const Color(0xFF050B18).withValues(
                    alpha: customPhoto != null ? 0.64 : 0.42,
                  ),
                  const Color(0xFF050B18).withValues(
                    alpha: customPhoto != null ? 0.88 : 0.82,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoverRacingPainter extends CustomPainter {
  final Color accent;
  final Color secondary;
  final bool hasCheckered;

  const _CoverRacingPainter({
    required this.accent,
    required this.secondary,
    required this.hasCheckered,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Diagonal racing bands
    final bandPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..style = PaintingStyle.fill;

    final band = Path()
      ..moveTo(size.width * 0.18, 0)
      ..lineTo(size.width * 0.36, 0)
      ..lineTo(size.width * 0.16, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(band, bandPaint);

    final speedPaint = Paint()
      ..color = accent.withValues(alpha: 0.22)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 3; i++) {
      final dx = size.width * (0.24 + i * 0.045);
      canvas.drawLine(
        Offset(dx, 0),
        Offset(dx - size.height * 0.55, size.height),
        speedPaint,
      );
    }

    if (hasCheckered) {
      canvas.save();
      canvas.translate(size.width - 74, -4);
      canvas.rotate(0.18);
      const cell = 11.0;
      for (int r = 0; r < 5; r++) {
        for (int c = 0; c < 7; c++) {
          if ((r + c).isEven) {
            final fade = (1.0 - r / 5) * 0.10;
            final paint = Paint()
              ..color = Colors.white.withValues(alpha: fade.clamp(0.02, 0.10));
            canvas.drawRect(
              Rect.fromLTWH(c * cell, r * cell, cell, cell),
              paint,
            );
          }
        }
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CoverRacingPainter oldDelegate) {
    return oldDelegate.accent != accent ||
        oldDelegate.secondary != secondary ||
        oldDelegate.hasCheckered != hasCheckered;
  }
}
