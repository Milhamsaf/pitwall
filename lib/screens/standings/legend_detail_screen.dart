import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/motorsport_profiles.dart';
import '../../widgets/driver_portrait.dart';

class LegendDetailScreen extends StatelessWidget {
  final MotorsportLegend legend;

  const LegendDetailScreen({super.key, required this.legend});

  @override
  Widget build(BuildContext context) {
    final isF1 = legend.series == 'f1';
    final accent = Color(legend.accentColorValue);
    final titleSuffix = isF1 ? 'WDC' : 'WC';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Sticky Header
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
                            'HALL OF FAME',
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.metallicGold.withValues(
                              alpha: 0.16,
                            ),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.metallicGold.withValues(
                                alpha: 0.45,
                              ),
                            ),
                          ),
                          child: Text(
                            '${legend.titles}× $titleSuffix',
                            style: AppTextStyles.labelSm(
                              color: AppColors.metallicGold,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Body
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
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Hero Legend Card
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.metallicGold.withValues(
                                  alpha: 0.45,
                                ),
                              ),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.metallicGold.withValues(
                                    alpha: 0.14,
                                  ),
                                  AppColors.surface,
                                  AppColors.surface,
                                ],
                              ),
                            ),
                            child: Column(
                              children: [
                                DriverPortrait(
                                  name: legend.name,
                                  wikiTitle: legend.wikiTitle,
                                  accentColor: AppColors.metallicGold,
                                  size: 92,
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  legend.name.toUpperCase(),
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.rajdhani(
                                    color: AppColors.textPrimary,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '"${legend.nickname}"',
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.bodyMd(
                                    color: AppColors.metallicGold,
                                  ).copyWith(fontStyle: FontStyle.italic),
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceElevated,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Text(
                                    '${isF1 ? 'FORMULA 1' : 'MOTOGP'} LEGEND • ${legend.era}',
                                    style: AppTextStyles.telemetrySm(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 14),

                          // 2x2 Career Honors
                          Row(
                            children: [
                              Expanded(
                                child: _LegendStatCard(
                                  label: 'WORLD TITLES',
                                  value: '${legend.titles}×',
                                  valueColor: AppColors.metallicGold,
                                  borderColor: AppColors.metallicGold
                                      .withValues(alpha: 0.55),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _LegendStatCard(
                                  label: 'GP VICTORIES',
                                  value: '${legend.wins}',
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
                                child: _LegendStatCard(
                                  label: 'ACTIVE ERA',
                                  value: legend.era,
                                  valueColor: AppColors.textPrimary,
                                  borderColor: AppColors.border,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _LegendStatCard(
                                  label: 'ICONIC TEAM',
                                  value: legend.iconicTeam,
                                  valueColor: AppColors.textPrimary,
                                  borderColor: AppColors.border,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Character & Biography Card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'RACING CHARACTER & LEGACY',
                                  style: AppTextStyles.labelSm(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: legend.styleTags
                                      .map(
                                        (tag) => Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: accent.withValues(
                                              alpha: 0.16,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            border: Border.all(
                                              color: accent.withValues(
                                                alpha: 0.45,
                                              ),
                                            ),
                                          ),
                                          child: Text(
                                            tag,
                                            style: AppTextStyles.labelSm(
                                              color: AppColors.textPrimary,
                                              fontWeight: FontWeight.w600,
                                            ).copyWith(fontSize: 10),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  legend.bio,
                                  style: AppTextStyles.bodyMd(
                                    color: AppColors.textPrimary
                                        .withValues(alpha: 0.92),
                                  ).copyWith(height: 1.65),
                                ),
                              ],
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

class _LegendStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final Color borderColor;
  final double fontSize;

  const _LegendStatCard({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.borderColor,
    this.fontSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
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
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              height: 1.1,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
