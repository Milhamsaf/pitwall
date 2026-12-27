import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/motorsport_profiles.dart';
import '../../data/team_catalog.dart';
import '../../widgets/country_flag.dart';
import '../../widgets/driver_portrait.dart';
import '../../widgets/team_logo_badge.dart';
import 'driver_detail_screen.dart';

class TeamDetailScreen extends StatelessWidget {
  final Map<String, dynamic> entry;
  final bool isMotoGP;
  final List<Map<String, dynamic>> allDrivers;

  const TeamDetailScreen({
    super.key,
    required this.entry,
    required this.isMotoGP,
    this.allDrivers = const [],
  });

  int _extractStatNumber(String stats, RegExp pattern) {
    final m = pattern.firstMatch(stats);
    return m != null ? (int.tryParse(m.group(1)!) ?? 0) : 0;
  }

  Map<String, dynamic> _resolveDriverEntry(
    String riderName,
    String teamName,
    Color accentColor,
  ) {
    final normTarget = riderName.trim().toLowerCase();
    for (final d in allDrivers) {
      final dName = ((d['name'] as String?) ?? '').trim().toLowerCase();
      if (dName == normTarget ||
          dName.contains(normTarget) ||
          normTarget.contains(dName)) {
        return {
          ...d,
          'isMotoGP': isMotoGP,
          'series': isMotoGP ? 'motogp' : 'f1',
        };
      }
      final last = normTarget.split(' ').last;
      if (last.length >= 4 && dName.contains(last)) {
        return {
          ...d,
          'isMotoGP': isMotoGP,
          'series': isMotoGP ? 'motogp' : 'f1',
        };
      }
    }

    final profile = MotorsportProfiles.findDriver(riderName);
    return {
      'pos': '—',
      'code': profile?.code ?? '',
      'name': (profile?.name ?? riderName).toUpperCase(),
      'subtitle': teamName,
      'pts': '0',
      'gap': '—',
      'wins': 0,
      'podiums': 0,
      'color': accentColor,
      'isMotoGP': isMotoGP,
      'series': isMotoGP ? 'motogp' : 'f1',
    };
  }

  @override
  Widget build(BuildContext context) {
    final name = (entry['name'] as String?) ?? 'MOTORSPORT TEAM';
    final pos = (entry['pos'] as String?) ?? '01';
    final pts = (entry['pts'] as String?) ?? '0';
    final gap = (entry['gap'] as String?) ?? '—';
    final statsRaw = (entry['stats'] as String?) ?? '';
    final isLeader = pos == '01' || pos == '1' || gap.toUpperCase() == 'LEADER';

    final teamInfo = TeamCatalog.findTeam(name, isMotoGP: isMotoGP);
    final accentColor = teamInfo != null
        ? Color(teamInfo.colorValue)
        : ((entry['color'] as Color?) ??
            (isMotoGP ? AppColors.motoGpOrange : AppColors.f1Red));

    final winsNum = entry['wins'] is int
        ? entry['wins'] as int
        : _extractStatNumber(statsRaw, RegExp(r'(\d+)\s*Win', caseSensitive: false));
    final podiumsNum = entry['podiums'] is int
        ? entry['podiums'] as int
        : _extractStatNumber(
            statsRaw,
            RegExp(r'(\d+)\s*Podium', caseSensitive: false),
          );

    final countryCode = teamInfo?.countryCode ?? (isMotoGP ? 'it' : 'gb');
    final countryName = teamInfo?.countryName ?? (isMotoGP ? 'Italia' : 'Inggris');
    final seriesLabel = isMotoGP ? 'MotoGP' : 'Formula 1';
    final lineupNames = teamInfo?.riders2026 ??
        ((entry['subtitle'] as String?) ?? '')
            .split('·')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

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
                            'TEAM PROFILE',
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
                        if (teamInfo != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: accentColor.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(
                              teamInfo.code,
                              style: AppTextStyles.telemetrySm(
                                color: AppColors.textPrimary,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 2. Scrollable Body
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
                          // HERO CARD (Square rounded TeamLogoBadge — NEVER circular DriverPortrait)
                          Material(
                            color: AppColors.surface,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: accentColor.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    accentColor.withValues(alpha: 0.16),
                                    AppColors.surface,
                                    AppColors.surface,
                                  ],
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  TeamLogoBadge(
                                    teamName: teamInfo?.name ?? name,
                                    isMotoGP: isMotoGP,
                                    fallbackColor: accentColor,
                                    size: 74,
                                    borderRadius: 16,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          (teamInfo?.name ?? name)
                                              .toUpperCase(),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.rajdhani(
                                            color: AppColors.textPrimary,
                                            fontSize: 23,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.4,
                                            height: 1.1,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 9,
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
                                                  CountryFlag(
                                                    countryOrQuery: countryCode,
                                                    width: 16,
                                                    height: 11,
                                                    borderRadius: 2,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    countryName,
                                                    style:
                                                        AppTextStyles.labelSm(
                                                      color:
                                                          AppColors.textPrimary,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ).copyWith(fontSize: 10.5),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 9,
                                                vertical: 4,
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
                                                '$seriesLabel • 2026',
                                                style: AppTextStyles.labelSm(
                                                  color: AppColors.textPrimary,
                                                  fontWeight: FontWeight.w600,
                                                ).copyWith(fontSize: 10.5),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // 2026 LINEUP (Interactive Rider/Driver Cards)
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
                                _TeamSectionHeader(
                                  title: '2026 LINEUP',
                                  accentColor: accentColor,
                                ),
                                const SizedBox(height: 12),
                                ...List.generate(lineupNames.length, (i) {
                                  final rName = lineupNames[i];
                                  final driverEntry = _resolveDriverEntry(
                                    rName,
                                    teamInfo?.name ?? name,
                                    accentColor,
                                  );
                                  final profile = MotorsportProfiles.findDriver(
                                    rName,
                                    code: driverEntry['code'] as String?,
                                  );
                                  final dPts =
                                      (driverEntry['pts'] as String?) ?? '0';
                                  final isLast = i == lineupNames.length - 1;

                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom: isLast ? 0 : 10,
                                    ),
                                    child: Material(
                                      color: AppColors.surfaceLow,
                                      clipBehavior: Clip.antiAlias,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        side: const BorderSide(
                                          color: AppColors.border,
                                        ),
                                      ),
                                      child: InkWell(
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  DriverDetailScreen(
                                                entry: driverEntry,
                                              ),
                                            ),
                                          );
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 11,
                                          ),
                                          child: Row(
                                            children: [
                                              DriverPortrait(
                                                name: profile?.name ?? rName,
                                                code: profile?.code ??
                                                    (driverEntry['code']
                                                        as String?),
                                                number: profile?.number,
                                                wikiTitle: profile?.wikiTitle,
                                                isF1: !isMotoGP,
                                                accentColor: accentColor,
                                                size: 48,
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      (profile?.name ?? rName)
                                                          .toUpperCase(),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: AppTextStyles
                                                          .titleMd(
                                                        color: AppColors
                                                            .textPrimary,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      profile != null
                                                          ? '#${profile.number} • ${profile.nationality}'
                                                          : (teamInfo?.name ??
                                                              name),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style:
                                                          AppTextStyles.bodySm(
                                                        color: AppColors
                                                            .textSecondary,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.end,
                                                children: [
                                                  Text(
                                                    '$dPts PTS',
                                                    style: AppTextStyles
                                                        .telemetrySm(
                                                      color:
                                                          AppColors.textPrimary,
                                                    ).copyWith(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  const Icon(
                                                    Icons
                                                        .arrow_outward_rounded,
                                                    size: 14,
                                                    color: AppColors
                                                        .onPrimaryContainer,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),

                          const SizedBox(height: 14),

                          // TEAM INFO CARD (2-Column Grid)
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
                                _TeamSectionHeader(
                                  title: 'TEAM INFO',
                                  accentColor: accentColor,
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _TeamInfoTile(
                                        label: 'BASE / HQ',
                                        value: teamInfo?.base ?? countryName,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _TeamInfoTile(
                                        label: 'TEAM PRINCIPAL',
                                        value: teamInfo?.teamPrincipal ?? '—',
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _TeamInfoTile(
                                        label: isMotoGP
                                            ? 'MACHINE'
                                            : 'POWER UNIT',
                                        value: teamInfo?.machine ?? '—',
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _TeamInfoTile(
                                        label: 'SERIES',
                                        value: seriesLabel,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _TeamInfoTile(
                                        label: 'WORLD TITLES',
                                        value: teamInfo?.worldTitles ?? '—',
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _TeamInfoTile(
                                        label: 'STATUS',
                                        value: teamInfo?.status ?? 'Constructor',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 14),

                          // SEASON STATS 2x2 GRID
                          Row(
                            children: [
                              Expanded(
                                child: _TeamStatCard(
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
                                child: _TeamStatCard(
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
                                child: _TeamStatCard(
                                  label: 'WINS',
                                  value: '$winsNum',
                                  valueColor: AppColors.textPrimary,
                                  borderColor: AppColors.border,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _TeamStatCard(
                                  label: 'PODIUMS',
                                  value: '$podiumsNum',
                                  valueColor: AppColors.textPrimary,
                                  borderColor: AppColors.border,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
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
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Gap to Leader',
                                  style: AppTextStyles.bodyMd(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  gap,
                                  style: AppTextStyles.telemetryMd(
                                    color: isLeader
                                        ? AppColors.success
                                        : AppColors.textPrimary,
                                  ).copyWith(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),

                          if (teamInfo != null &&
                              teamInfo.overview.isNotEmpty) ...[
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
                                  _TeamSectionHeader(
                                    title: 'TEAM OVERVIEW',
                                    accentColor: accentColor,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    teamInfo.overview,
                                    style: AppTextStyles.bodyMd(
                                      color: AppColors.textPrimary
                                          .withValues(alpha: 0.92),
                                    ).copyWith(height: 1.45),
                                  ),
                                ],
                              ),
                            ),
                          ],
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

class _TeamSectionHeader extends StatelessWidget {
  final String title;
  final Color accentColor;

  const _TeamSectionHeader({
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

class _TeamInfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _TeamInfoTile({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.85)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSm(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ).copyWith(fontSize: 9.5),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySm(
              color: AppColors.textPrimary,
            ).copyWith(fontWeight: FontWeight.w600, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

class _TeamStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final Color borderColor;

  const _TeamStatCard({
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
