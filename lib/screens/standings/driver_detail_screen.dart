import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/motorsport_profiles.dart';
import '../../widgets/driver_portrait.dart';
import '../../widgets/team_logo_badge.dart';

class DriverDetailScreen extends StatelessWidget {
  final Map<String, dynamic> entry;

  const DriverDetailScreen({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final name = (entry['name'] as String?) ?? 'CHARLES LECLERC';
    final code = (entry['code'] as String?) ?? '';
    final subtitle = (entry['subtitle'] as String?) ?? 'Scuderia Ferrari HP';
    final pos = (entry['pos'] as String?) ?? '01';
    final pts = (entry['pts'] as String?) ?? '151';
    final gap = (entry['gap'] as String?) ?? 'LEADER';
    final accentColor = (entry['color'] as Color?) ?? AppColors.f1Red;
    final isLeader = pos == '01' || pos == '1' || gap.toUpperCase() == 'LEADER';
    final winsValue = entry['wins'] != null ? '${entry['wins']}' : '3';
    final rawPodiums = entry['podiums'];
    final podiumsValue = rawPodiums is int
        ? (rawPodiums > 0 ? '$rawPodiums' : '—')
        : (rawPodiums != null ? '$rawPodiums' : '6');
    final profile = MotorsportProfiles.findDriver(name, code: code);
    final isF1Driver = profile?.series == 'f1';

    final recentResults = const [
      {'race': 'Dutch GP', 'result': 'P1 • +25 PTS', 'highlight': true},
      {'race': 'Belgian GP', 'result': 'P3 • +15 PTS', 'highlight': false},
      {'race': 'Hungarian GP', 'result': 'P2 • +18 PTS', 'highlight': false},
      {'race': 'British GP', 'result': 'P4 • +12 PTS', 'highlight': false},
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Sticky Header
            Container(
              decoration: BoxDecoration(
                color: AppColors.background.withValues(alpha: 0.96),
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.border.withValues(alpha: 0.6),
                    width: 1,
                  ),
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppTheme.maxContentWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    child: Row(
                      children: [
                        Material(
                          color: AppColors.surface,
                          shape: const CircleBorder(
                            side: BorderSide(color: AppColors.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => Navigator.of(context).pop(),
                            child: const SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: AppColors.textPrimary,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'DRIVER PROFILE',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.rajdhani(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              height: 1.0,
                            ),
                          ),
                        ),
                        Material(
                          color: AppColors.surface,
                          shape: const CircleBorder(
                            side: BorderSide(color: AppColors.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Profile link ready to share.'),
                                  behavior: SnackBarBehavior.floating,
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                            child: const SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(
                                Icons.share_outlined,
                                color: AppColors.textPrimary,
                                size: 19,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 2. Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppTheme.maxContentWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Hero Identity Card with slanted right team stripe
                          Material(
                            color: AppColors.surface,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: const BorderSide(color: AppColors.border),
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  top: 0,
                                  bottom: 0,
                                  right: 0,
                                  width: 92,
                                  child: IgnorePointer(
                                    child: CustomPaint(
                                      painter: _HeroStripePainter(
                                        color: accentColor,
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    18,
                                    24,
                                    18,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      DriverPortrait(
                                        name: name,
                                        code: code,
                                        number: profile?.number,
                                        wikiTitle: profile?.wikiTitle,
                                        isF1: isF1Driver,
                                        accentColor: accentColor,
                                        size: 72,
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              name.toUpperCase(),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.rajdhani(
                                                color: AppColors.textPrimary,
                                                fontSize: 24,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.4,
                                                height: 1.1,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Row(
                                              children: [
                                                TeamLogoBadge(
                                                  teamName: subtitle,
                                                  fallbackColor: accentColor,
                                                  size: 22,
                                                  borderRadius: 6,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    profile != null
                                                        ? '$subtitle • #${profile.number}'
                                                        : subtitle,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: AppTextStyles.bodySm(
                                                      color: AppColors
                                                          .textSecondary,
                                                    ).copyWith(fontSize: 13),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    AppColors.surfaceElevated,
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                                border: Border.all(
                                                  color: AppColors.border,
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    width: 6,
                                                    height: 6,
                                                    decoration:
                                                        const BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: AppColors.success,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Flexible(
                                                    child: Text(
                                                      profile != null
                                                          ? '${profile.nationality} • "${profile.nickname}"'
                                                          : '2026 Season • Active',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style:
                                                          AppTextStyles.labelSm(
                                                        color: AppColors
                                                            .textPrimary,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          if (profile != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _CharacterSectionHeader(
                                    title: 'PROFILE',
                                    accentColor: accentColor,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    profile.summary,
                                    style: AppTextStyles.bodyMd(
                                      color: AppColors.textPrimary
                                          .withValues(alpha: 0.92),
                                    ).copyWith(height: 1.45),
                                  ),
                                  Divider(
                                    height: 26,
                                    color: AppColors.border
                                        .withValues(alpha: 0.7),
                                  ),
                                  _CharacterSectionHeader(
                                    title: 'KEY STRENGTHS',
                                    accentColor: accentColor,
                                  ),
                                  const SizedBox(height: 8),
                                  ...profile.strengths.map(
                                    (item) => Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 7),
                                            child: Container(
                                              width: 6,
                                              height: 6,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: accentColor,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              item,
                                              style: AppTextStyles.bodyMd(
                                                color: AppColors.textPrimary
                                                    .withValues(alpha: 0.9),
                                              ).copyWith(height: 1.45),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Divider(
                                    height: 22,
                                    color: AppColors.border
                                        .withValues(alpha: 0.7),
                                  ),
                                  _CharacterSectionHeader(
                                    title: 'DRIVING STYLE',
                                    accentColor: accentColor,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    profile.drivingStyle,
                                    style: AppTextStyles.bodyMd(
                                      color: AppColors.textPrimary
                                          .withValues(alpha: 0.92),
                                    ).copyWith(height: 1.45),
                                  ),
                                  Divider(
                                    height: 26,
                                    color: AppColors.border
                                        .withValues(alpha: 0.7),
                                  ),
                                  _CharacterSectionHeader(
                                    title: 'STYLE TAGS',
                                    accentColor: accentColor,
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: profile.styleTags
                                        .map(
                                          (tag) => Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 11,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: accentColor.withValues(
                                                alpha: 0.16,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              border: Border.all(
                                                color: accentColor.withValues(
                                                  alpha: 0.45,
                                                ),
                                              ),
                                            ),
                                            child: Text(
                                              tag,
                                              style: AppTextStyles.labelSm(
                                                color: AppColors.textPrimary,
                                                fontWeight: FontWeight.w600,
                                              ).copyWith(fontSize: 11),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 14),

                          // 2x2 Stats Grid
                          Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  label: 'POSITION',
                                  value: 'P$pos',
                                  valueColor: isLeader
                                      ? AppColors.metallicGold
                                      : AppColors.textPrimary,
                                  borderColor: isLeader
                                      ? AppColors.metallicGold
                                          .withValues(alpha: 0.65)
                                      : AppColors.border,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatCard(
                                  label: 'POINTS',
                                  value: '$pts PTS',
                                  valueColor: AppColors.textPrimary,
                                  borderColor: AppColors.border,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  label: 'WINS',
                                  value: winsValue,
                                  valueColor: AppColors.textPrimary,
                                  borderColor: AppColors.border,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatCard(
                                  label: 'PODIUMS',
                                  value: podiumsValue,
                                  valueColor: AppColors.textPrimary,
                                  borderColor: AppColors.border,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Additional Info Card
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                const _InfoRow(
                                  label: 'Pole Positions',
                                  value: '4',
                                ),
                                const Divider(
                                  height: 22,
                                  color: AppColors.border,
                                ),
                                const _InfoRow(
                                  label: 'Fastest Laps',
                                  value: '2',
                                ),
                                const Divider(
                                  height: 22,
                                  color: AppColors.border,
                                ),
                                _InfoRow(
                                  label: 'Championship Gap',
                                  value: gap,
                                  valueColor: isLeader
                                      ? AppColors.success
                                      : AppColors.textPrimary,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          Text(
                            'RECENT RESULTS',
                            style: AppTextStyles.headlineSm(
                              color: AppColors.textSecondary,
                            ).copyWith(fontSize: 15, letterSpacing: 0.8),
                          ),
                          const SizedBox(height: 10),

                          Material(
                            color: AppColors.surface,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: const BorderSide(color: AppColors.border),
                            ),
                            child: Column(
                              children: List.generate(
                                recentResults.length,
                                (i) {
                                  final r = recentResults[i];
                                  final isLast = i == recentResults.length - 1;
                                  final isHighlight = r['highlight'] as bool;
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 13,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isHighlight
                                          ? AppColors.metallicGold
                                              .withValues(alpha: 0.08)
                                          : null,
                                      border: isLast
                                          ? null
                                          : Border(
                                              bottom: BorderSide(
                                                color: AppColors.border
                                                    .withValues(alpha: 0.65),
                                              ),
                                            ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            r['race'] as String,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyles.bodyMd(
                                              color: AppColors.textPrimary,
                                            ).copyWith(
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          r['result'] as String,
                                          style: AppTextStyles.telemetrySm(
                                            color: isHighlight
                                                ? AppColors.metallicGold
                                                : AppColors.textSecondary,
                                          ).copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CharacterSectionHeader extends StatelessWidget {
  final String title;
  final Color accentColor;

  const _CharacterSectionHeader({
    required this.title,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 12,
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: AppTextStyles.labelSm(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w700,
          ).copyWith(letterSpacing: 0.9),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final Color borderColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.labelSm(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ).copyWith(fontSize: 10),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.rajdhani(
              color: valueColor,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              height: 1.05,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor = AppColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMd(color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: AppTextStyles.telemetryMd(color: valueColor)
              .copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _HeroStripePainter extends CustomPainter {
  final Color color;
  const _HeroStripePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final mainPaint = Paint()
      ..color = color.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    final accentPaint = Paint()
      ..color = color.withValues(alpha: 0.78)
      ..style = PaintingStyle.fill;

    final bgPath = Path()
      ..moveTo(w * 0.28, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final linePath = Path()
      ..moveTo(w * 0.76, 0)
      ..lineTo(w * 0.90, 0)
      ..lineTo(w * 0.62, h)
      ..lineTo(w * 0.48, h)
      ..close();

    canvas.drawPath(bgPath, mainPaint);
    canvas.drawPath(linePath, accentPaint);
  }

  @override
  bool shouldRepaint(covariant _HeroStripePainter oldDelegate) =>
      oldDelegate.color != color;
}
