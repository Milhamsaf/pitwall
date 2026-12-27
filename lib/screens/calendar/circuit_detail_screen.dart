import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/circuit_catalog.dart';
import '../../widgets/circuit_image_card.dart';
import '../../widgets/country_flag.dart';

class CircuitDetailScreen extends StatelessWidget {
  final CircuitInfo circuit;
  final String seriesLabel;
  final Color accentColor;
  final String? round;
  final String? raceName;
  final String? raceDate;
  final String? raceTime;
  final String? sprintTime;

  const CircuitDetailScreen({
    super.key,
    required this.circuit,
    required this.seriesLabel,
    required this.accentColor,
    this.round,
    this.raceName,
    this.raceDate,
    this.raceTime,
    this.sprintTime,
  });

  @override
  Widget build(BuildContext context) {
    final isF1 = seriesLabel.toUpperCase() == 'F1';
    final badgeBg =
        isF1 ? AppColors.f1RedContainer : AppColors.motoGpOrangeContainer;
    final badgeText =
        isF1 ? AppColors.onF1RedContainer : AppColors.onMotoGpOrangeContainer;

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
                            'CIRCUIT DETAIL',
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
                          // Hero Track Map Card
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: accentColor.withValues(alpha: 0.45),
                              ),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  accentColor.withValues(alpha: 0.14),
                                  AppColors.surface,
                                  AppColors.surface,
                                ],
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: badgeBg,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color: accentColor.withValues(
                                            alpha: 0.5,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        round != null
                                            ? '$seriesLabel • $round'
                                            : seriesLabel,
                                        style: AppTextStyles.labelSm(
                                          color: badgeText,
                                          fontWeight: FontWeight.w600,
                                        ).copyWith(fontSize: 10),
                                      ),
                                    ),
                                    if (raceDate != null && raceTime != null)
                                      Text(
                                        '$raceDate • $raceTime',
                                        style: AppTextStyles.telemetrySm(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                CircuitVisual(
                                  circuit: circuit,
                                  accentColor: accentColor,
                                  height: 210,
                                  borderRadius: 16,
                                  interactive: true,
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    const Icon(
                                      Icons.zoom_in_rounded,
                                      size: 13,
                                      color: AppColors.textMuted,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Pinch or scroll to zoom map',
                                      style: AppTextStyles.telemetrySm(
                                        color: AppColors.textMuted,
                                      ).copyWith(fontSize: 10),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  raceName ?? circuit.name,
                                  style: GoogleFonts.rajdhani(
                                    color: AppColors.textPrimary,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    height: 1.15,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    CountryFlag(
                                      countryOrQuery:
                                          circuit.countryCode.isNotEmpty
                                              ? circuit.countryCode
                                              : circuit.location,
                                      width: 24,
                                      height: 16,
                                      borderRadius: 4,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${circuit.name} • ${circuit.location}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.bodySm(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (sprintTime != null &&
                                    sprintTime!.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'Sprint: $sprintTime • Main Race: ${raceTime ?? '-'}',
                                    style: AppTextStyles.telemetrySm(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceElevated,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Text(
                                    circuit.characterTag,
                                    style: AppTextStyles.labelSm(
                                      color: AppColors.onPrimaryContainer,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 14),

                          // 2x2 Track Specs Grid
                          Row(
                            children: [
                              Expanded(
                                child: _SpecCard(
                                  label: 'CIRCUIT LENGTH',
                                  value: circuit.lengthKm,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SpecCard(
                                  label: 'CORNERS',
                                  value: '${circuit.turns} Turns',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _SpecCard(
                                  label: 'RACE DISTANCE',
                                  value: '${circuit.laps} Laps',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SpecCard(
                                  label: 'LAP RECORD',
                                  value: circuit.lapRecord,
                                  subtitle: circuit.recordHolder,
                                  accentValue: AppColors.metallicGold,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Track Character Description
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
                                  'TRACK CHARACTER',
                                  style: AppTextStyles.labelSm(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  circuit.description,
                                  style: AppTextStyles.bodyMd(
                                    color: AppColors.textPrimary
                                        .withValues(alpha: 0.92),
                                  ).copyWith(height: 1.6),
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

class _SpecCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final Color accentValue;

  const _SpecCard({
    required this.label,
    required this.value,
    this.subtitle,
    this.accentValue = AppColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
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
              color: accentValue,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.05,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.telemetrySm(
                color: AppColors.textSecondary,
              ).copyWith(fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }
}
