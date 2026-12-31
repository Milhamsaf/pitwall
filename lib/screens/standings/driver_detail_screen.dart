import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../data/driver_biodata.dart';
import '../../data/driver_socials.dart';
import '../../data/motorsport_profiles.dart';
import '../../data/team_catalog.dart';
import '../../l10n/app_strings.dart';
import '../../services/jolpica_f1_service.dart';
import '../../services/user_preferences_service.dart';
import '../../widgets/country_flag.dart';
import '../../widgets/driver_portrait.dart';
import '../../widgets/team_logo_badge.dart';

class DriverDetailScreen extends StatefulWidget {
  final Map<String, dynamic> entry;

  const DriverDetailScreen({super.key, required this.entry});

  @override
  State<DriverDetailScreen> createState() => _DriverDetailScreenState();
}

class _DriverDetailScreenState extends State<DriverDetailScreen> {
  Future<JolpicaDriverSeasonStats?>? _f1StatsFuture;
  late final bool _isF1Driver;
  late final DriverCharacterProfile? _profile;
  late final DriverBiodata? _biodata;
  late final DriverSocialLinks? _socials;

  @override
  void initState() {
    super.initState();
    final name = (widget.entry['name'] as String?) ?? '';
    final code = (widget.entry['code'] as String?) ?? '';
    final subtitle = (widget.entry['subtitle'] as String?) ?? '';

    _profile = MotorsportProfiles.findDriver(name, code: code);
    _biodata = DriverBiodataCatalog.find(name);
    _socials = DriverSocialCatalog.find(
      _profile?.name ?? name,
    );

    final explicitMoto = widget.entry['isMotoGP'] as bool?;
    final explicitSeries =
        (widget.entry['series'] as String?)?.trim().toLowerCase();
    final teamSeries = TeamCatalog.findTeam(subtitle)?.series;
    final isMoto = explicitMoto ??
        (explicitSeries == 'motogp' ||
            _profile?.series == 'motogp' ||
            teamSeries == 'motogp');
    _isF1Driver = !isMoto;

    if (_isF1Driver && name.trim().isNotEmpty) {
      _f1StatsFuture = JolpicaF1Service.instance.getDriverSeasonStats(
        name: name,
        code: code,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final name = (entry['name'] as String?) ?? 'DRIVER';
    final code = (entry['code'] as String?) ?? '';
    final subtitle = (entry['subtitle'] as String?) ?? 'Motorsport Team';
    final pos = (entry['pos'] as String?) ?? '—';
    final pts = (entry['pts'] as String?) ?? '0';
    final gap = (entry['gap'] as String?) ?? '—';
    final accentColor = (entry['color'] as Color?) ?? AppColors.f1Red;
    final isLeader = pos == '01' || pos == '1' || gap.toUpperCase() == 'LEADER';
    final winsNum = entry['wins'] is int
        ? entry['wins'] as int
        : int.tryParse('${entry['wins'] ?? ''}') ?? 0;
    final rawPodiums = entry['podiums'] is int
        ? entry['podiums'] as int
        : int.tryParse('${entry['podiums'] ?? ''}') ?? 0;

    return FutureBuilder<JolpicaDriverSeasonStats?>(
      future: _f1StatsFuture,
      builder: (context, snapshot) {
        final isLoadingF1 =
            _isF1Driver && snapshot.connectionState == ConnectionState.waiting;
        final f1Stats = snapshot.data;

        final resolvedNumber = (_profile?.number.isNotEmpty ?? false)
            ? _profile!.number
            : (f1Stats?.permanentNumber.isNotEmpty == true
                ? f1Stats!.permanentNumber
                : '');
        final resolvedNationality = (_profile?.nationality.isNotEmpty ?? false)
            ? _profile!.nationality
            : (f1Stats?.nationality.isNotEmpty == true
                ? f1Stats!.nationality
                : '—');
        final flagCode = _biodata?.countryCode ??
            DriverBiodataCatalog.iso2FromNationality(resolvedNationality) ??
            resolvedNationality;
        final resolvedDob = DriverBiodataCatalog.formatDobWithAge(
          _biodata?.dateOfBirth ?? f1Stats?.dateOfBirth,
        );
        final placeOfBirth = _biodata?.placeOfBirth ?? '—';
        final debutText = _biodata != null
            ? '${_biodata.debutYear} • ${_isF1Driver ? 'Formula 1' : 'MotoGP'}'
            : (_isF1Driver ? 'Formula 1' : 'MotoGP');

        // Statistik 100% sinkron tanpa angka dummy palsu
        final podiumsDisplay = _isF1Driver
            ? (isLoadingF1 ? '…' : '${f1Stats?.podiums ?? 0}')
            : (rawPodiums > 0 ? '$rawPodiums' : '0');
        final polesDisplay = _isF1Driver
            ? (isLoadingF1 ? '…' : '${f1Stats?.poles ?? 0}')
            : '—';
        final fastestLapsDisplay = _isF1Driver
            ? (isLoadingF1 ? '…' : '${f1Stats?.fastestLaps ?? 0}')
            : '—';
        final recentResults = f1Stats?.recentResults ?? const [];
        final allResults = f1Stats?.allResults ?? const [];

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
                                _isF1Driver ? 'DRIVER PROFILE' : 'RIDER PROFILE',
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
                            if (resolvedNumber.isNotEmpty)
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
                                  '#$resolvedNumber',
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
                              // HERO IDENTITY CARD
                              Material(
                                color: AppColors.surface,
                                clipBehavior: Clip.antiAlias,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: accentColor.withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    Positioned(
                                      top: 0,
                                      bottom: 0,
                                      right: 0,
                                      width: 96,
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
                                        22,
                                        18,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          DriverPortrait(
                                            name: name,
                                            code: code,
                                            number: resolvedNumber,
                                            wikiTitle: _profile?.wikiTitle,
                                            isF1: _isF1Driver,
                                            accentColor: accentColor,
                                            size: 84,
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
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: GoogleFonts.rajdhani(
                                                    color:
                                                        AppColors.textPrimary,
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.w700,
                                                    letterSpacing: 0.4,
                                                    height: 1.08,
                                                  ),
                                                ),
                                                if (_profile != null &&
                                                    _profile
                                                        .nickname
                                                        .isNotEmpty) ...[
                                                  const SizedBox(height: 5),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 9,
                                                      vertical: 3,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: AppColors
                                                          .metallicGold
                                                          .withValues(
                                                        alpha: 0.14,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        999,
                                                      ),
                                                      border: Border.all(
                                                        color: AppColors
                                                            .metallicGold
                                                            .withValues(
                                                          alpha: 0.45,
                                                        ),
                                                      ),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        const Icon(
                                                          Icons
                                                              .auto_awesome_rounded,
                                                          size: 11,
                                                          color: AppColors
                                                              .metallicGold,
                                                        ),
                                                        const SizedBox(
                                                          width: 5,
                                                        ),
                                                        Flexible(
                                                          child: Text(
                                                            '"${_profile.nickname}"',
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: AppTextStyles
                                                                .labelSm(
                                                              color: AppColors
                                                                  .metallicGold,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                            ).copyWith(
                                                              fontSize: 10.5,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                                const SizedBox(height: 6),
                                                Row(
                                                  children: [
                                                    TeamLogoBadge(
                                                      teamName: subtitle,
                                                      isMotoGP: !_isF1Driver,
                                                      fallbackColor:
                                                          accentColor,
                                                      size: 22,
                                                      borderRadius: 6,
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Expanded(
                                                      child: Text(
                                                        subtitle,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: AppTextStyles
                                                            .bodySm(
                                                          color: AppColors
                                                              .textSecondary,
                                                        ).copyWith(
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 8),
                                                Wrap(
                                                  spacing: 6,
                                                  runSpacing: 6,
                                                  crossAxisAlignment:
                                                      WrapCrossAlignment.center,
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 9,
                                                        vertical: 4,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: AppColors
                                                            .surfaceElevated,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(999),
                                                        border: Border.all(
                                                          color:
                                                              AppColors.border,
                                                        ),
                                                      ),
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          CountryFlag(
                                                            countryOrQuery:
                                                                flagCode,
                                                            width: 16,
                                                            height: 11,
                                                            borderRadius: 2,
                                                          ),
                                                          const SizedBox(
                                                            width: 6,
                                                          ),
                                                          Text(
                                                            resolvedNationality,
                                                            style: AppTextStyles
                                                                .labelSm(
                                                              color: AppColors
                                                                  .textPrimary,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ).copyWith(
                                                              fontSize: 10.5,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 9,
                                                        vertical: 4,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: AppColors.success
                                                            .withValues(
                                                          alpha: 0.14,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(999),
                                                        border: Border.all(
                                                          color: AppColors
                                                              .success
                                                              .withValues(
                                                            alpha: 0.4,
                                                          ),
                                                        ),
                                                      ),
                                                      child: Text(
                                                        '2026 Active',
                                                        style: AppTextStyles
                                                            .labelSm(
                                                          color:
                                                              AppColors.success,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ).copyWith(
                                                          fontSize: 10.5,
                                                        ),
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
                                  ],
                                ),
                              ),

                              const SizedBox(height: 14),

                              // BIODATA CARD (2-Column Grid)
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
                                      title: 'BIODATA',
                                      accentColor: accentColor,
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: _BiodataItem(
                                            label: 'NATIONALITY',
                                            value: resolvedNationality,
                                            leading: CountryFlag(
                                              countryOrQuery: flagCode,
                                              width: 18,
                                              height: 12,
                                              borderRadius: 3,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _BiodataItem(
                                            label: 'DATE OF BIRTH',
                                            value: resolvedDob,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: _BiodataItem(
                                            label: 'PLACE OF BIRTH',
                                            value: placeOfBirth,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _BiodataItem(
                                            label: _isF1Driver
                                                ? 'CAR NUMBER'
                                                : 'BIKE NUMBER',
                                            value: resolvedNumber.isNotEmpty
                                                ? '#$resolvedNumber'
                                                : '—',
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: _BiodataItem(
                                            label: 'TEAM',
                                            value: subtitle,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _BiodataItem(
                                            label: 'DEBUT / SERIES',
                                            value: debutText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 14),

                              // 2x2 SEASON STATS GRID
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
                                      value: '$winsNum',
                                      valueColor: AppColors.textPrimary,
                                      borderColor: AppColors.border,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _StatCard(
                                      label: 'PODIUMS',
                                      value: podiumsDisplay,
                                      valueColor: AppColors.textPrimary,
                                      borderColor: AppColors.border,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 14),

                              // ADDITIONAL SEASON METRICS (100% SINKRON)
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
                                    _InfoRow(
                                      label: 'Pole Positions',
                                      value: polesDisplay,
                                    ),
                                    const Divider(
                                      height: 22,
                                      color: AppColors.border,
                                    ),
                                    _InfoRow(
                                      label: 'Fastest Laps',
                                      value: fastestLapsDisplay,
                                    ),
                                    const Divider(
                                      height: 22,
                                      color: AppColors.border,
                                    ),
                                    _InfoRow(
                                      label: 'Gap to Leader',
                                      value: gap,
                                      valueColor: isLeader
                                          ? AppColors.success
                                          : AppColors.textPrimary,
                                    ),
                                  ],
                                ),
                              ),

                              // STRUCTURED PROFILE & KEY STRENGTHS
                              if (_profile != null) ...[
                                const SizedBox(height: 14),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(20),
                                    border:
                                        Border.all(color: AppColors.border),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _CharacterSectionHeader(
                                        title: 'BIOGRAPHY & PROFILE',
                                        accentColor: accentColor,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        _profile.summary,
                                        style: AppTextStyles.bodyMd(
                                          color: AppColors.textPrimary
                                              .withValues(alpha: 0.92),
                                        ).copyWith(height: 1.58),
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
                                      ..._profile.strengths.map(
                                        (item) => Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 6),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 7,
                                                ),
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
                                                  ).copyWith(height: 1.48),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // RACING PHILOSOPHY & STYLE CARD
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color:
                                          accentColor.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _CharacterSectionHeader(
                                        title: 'RACING PHILOSOPHY & STYLE',
                                        accentColor: accentColor,
                                      ),
                                      if (_profile
                                          .racingPhilosophy
                                          .isNotEmpty) ...[
                                        const SizedBox(height: 10),
                                        Container(
                                          padding: const EdgeInsets.fromLTRB(
                                            12,
                                            10,
                                            12,
                                            10,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceLow,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            border: Border(
                                              left: BorderSide(
                                                color: accentColor,
                                                width: 3,
                                              ),
                                            ),
                                          ),
                                          child: Text(
                                            _profile.racingPhilosophy,
                                            style: AppTextStyles.bodyMd(
                                              color: AppColors.textPrimary
                                                  .withValues(alpha: 0.92),
                                            ).copyWith(height: 1.56),
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 12),
                                      Text(
                                        _isF1Driver
                                            ? 'DRIVING STYLE'
                                            : 'RIDING STYLE',
                                        style: AppTextStyles.telemetrySm(
                                          color: AppColors.textMuted,
                                        ).copyWith(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.7,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        _profile.drivingStyle,
                                        style: AppTextStyles.bodyMd(
                                          color: AppColors.textPrimary
                                              .withValues(alpha: 0.9),
                                        ).copyWith(height: 1.55),
                                      ),
                                      const SizedBox(height: 14),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: _profile.styleTags
                                            .map(
                                              (tag) => Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 11,
                                                  vertical: 5,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: accentColor.withValues(
                                                    alpha: 0.16,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    999,
                                                  ),
                                                  border: Border.all(
                                                    color:
                                                        accentColor.withValues(
                                                      alpha: 0.45,
                                                    ),
                                                  ),
                                                ),
                                                child: Text(
                                                  tag,
                                                  style: AppTextStyles.labelSm(
                                                    color:
                                                        AppColors.textPrimary,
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

                              if (_socials != null && _socials.hasAny) ...[
                                const SizedBox(height: 16),
                                _OfficialSocialsCard(
                                  socials: _socials,
                                  accentColor: accentColor,
                                ),
                              ],

                              const SizedBox(height: 20),

                              // RECENT RESULTS (ASLI / JUJUR + SEE ALL)
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'RECENT RESULTS',
                                    style: AppTextStyles.headlineSm(
                                      color: AppColors.textSecondary,
                                    ).copyWith(
                                      fontSize: 15,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  if (allResults.isNotEmpty)
                                    GestureDetector(
                                      onTap: () => _showFullSeasonResultsSheet(
                                        context: context,
                                        driverName: name,
                                        results: allResults,
                                        accentColor: accentColor,
                                      ),
                                      child: Text(
                                        'See All (${allResults.length} Races) →',
                                        style: AppTextStyles.labelSm(
                                          color: AppColors.onPrimaryContainer,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              if (isLoadingF1)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 22,
                                    horizontal: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(20),
                                    border:
                                        Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: accentColor,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'Memuat hasil balapan musim ini...',
                                        style: AppTextStyles.bodySm(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else if (recentResults.isEmpty)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 20,
                                    horizontal: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(20),
                                    border:
                                        Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.flag_outlined,
                                        color: AppColors.textMuted,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'Belum ada hasil balapan tercatat musim ini',
                                          style: AppTextStyles.bodySm(
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                Material(
                                  color: AppColors.surface,
                                  clipBehavior: Clip.antiAlias,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    side: const BorderSide(
                                      color: AppColors.border,
                                    ),
                                  ),
                                  child: Column(
                                    children: List.generate(
                                      recentResults.length,
                                      (i) {
                                        final r = recentResults[i];
                                        final isLast =
                                            i == recentResults.length - 1;
                                        return Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 13,
                                          ),
                                          decoration: BoxDecoration(
                                            color: r.isWin
                                                ? AppColors.metallicGold
                                                    .withValues(alpha: 0.08)
                                                : null,
                                            border: isLast
                                                ? null
                                                : Border(
                                                    bottom: BorderSide(
                                                      color: AppColors.border
                                                          .withValues(
                                                        alpha: 0.65,
                                                      ),
                                                    ),
                                                  ),
                                          ),
                                          child: Row(
                                            children: [
                                              SizedBox(
                                                width: 34,
                                                child: Text(
                                                  r.round,
                                                  style:
                                                      AppTextStyles.telemetrySm(
                                                    color: AppColors.textMuted,
                                                  ).copyWith(fontSize: 10.5),
                                                ),
                                              ),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      r.raceName,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style:
                                                          AppTextStyles.bodyMd(
                                                        color: AppColors
                                                            .textPrimary,
                                                      ).copyWith(
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                    Text(
                                                      r.gapOrStatus,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: AppTextStyles
                                                          .telemetrySm(
                                                        color: r.isWin
                                                            ? AppColors.success
                                                            : AppColors
                                                                .textMuted,
                                                      ).copyWith(fontSize: 10),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (r.isFastestLap) ...[
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                      0xFF9333EA,
                                                    ).withValues(alpha: 0.2),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      6,
                                                    ),
                                                    border: Border.all(
                                                      color: const Color(
                                                        0xFF9333EA,
                                                      ).withValues(alpha: 0.55),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    'FL',
                                                    style: AppTextStyles
                                                        .telemetrySm(
                                                      color: const Color(
                                                        0xFFD8B4FE,
                                                      ),
                                                    ).copyWith(fontSize: 9.5),
                                                  ),
                                                ),
                                              ],
                                              const SizedBox(width: 10),
                                              Text(
                                                '${r.positionText} • ${r.points}',
                                                style:
                                                    AppTextStyles.telemetrySm(
                                                  color: r.isPodium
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
      },
    );
  }
  void _showFullSeasonResultsSheet({
    required BuildContext context,
    required String driverName,
    required List<JolpicaDriverRaceResult> results,
    required Color accentColor,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.78,
          minChildSize: 0.5,
          maxChildSize: 0.92,
          expand: false,
          builder: (ctx, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'FULL SEASON RESULTS • ${driverName.toUpperCase()}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.headlineSm(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '${results.length} Races',
                        style: AppTextStyles.telemetrySm(
                          color: accentColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final r = results[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: r.isWin
                                ? AppColors.metallicGold.withValues(alpha: 0.1)
                                : AppColors.surfaceLow,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: r.isWin
                                  ? AppColors.metallicGold
                                      .withValues(alpha: 0.5)
                                  : AppColors.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 34,
                                child: Text(
                                  r.round,
                                  style: AppTextStyles.telemetrySm(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      r.raceName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.titleSm(
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      r.gapOrStatus,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.telemetrySm(
                                        color: r.isWin
                                            ? AppColors.success
                                            : AppColors.textSecondary,
                                      ).copyWith(fontSize: 10.5),
                                    ),
                                  ],
                                ),
                              ),
                              if (r.isFastestLap) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF9333EA)
                                        .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'FL',
                                    style: AppTextStyles.telemetrySm(
                                      color: const Color(0xFFD8B4FE),
                                    ).copyWith(fontSize: 9.5),
                                  ),
                                ),
                              ],
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    r.positionText,
                                    style: AppTextStyles.titleSm(
                                      color: r.isPodium
                                          ? AppColors.metallicGold
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    r.points,
                                    style: AppTextStyles.telemetrySm(
                                      color: AppColors.textSecondary,
                                    ).copyWith(fontSize: 10),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _BiodataItem extends StatelessWidget {
  final String label;
  final String value;
  final Widget? leading;

  const _BiodataItem({
    required this.label,
    required this.value,
    this.leading,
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
          Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySm(
                    color: AppColors.textPrimary,
                  ).copyWith(fontWeight: FontWeight.w600, fontSize: 12.5),
                ),
              ),
            ],
          ),
        ],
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

class _OfficialSocialsCard extends StatelessWidget {
  final DriverSocialLinks socials;
  final Color accentColor;

  const _OfficialSocialsCard({
    required this.socials,
    required this.accentColor,
  });

  Future<void> _openUrl(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tidak dapat membuka $url'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tidak dapat membuka $url'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final strings = AppStrings.of(prefs.language);

        return Container(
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
              Row(
                children: [
                  Container(
                    width: 3,
                    height: 13,
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    strings.officialSocialMedia,
                    style: AppTextStyles.labelSm(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ).copyWith(letterSpacing: 0.8),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (socials.instagram != null &&
                      socials.instagram!.isNotEmpty)
                    _SocialChipButton(
                      icon: Icons.camera_alt_rounded,
                      label: 'Instagram',
                      handle: '@${socials.instagram}',
                      platformColor: const Color(0xFFE1306C),
                      onTap: () => _openUrl(
                        context,
                        'https://www.instagram.com/${socials.instagram}/',
                      ),
                    ),
                  if (socials.x != null && socials.x!.isNotEmpty)
                    _SocialChipButton(
                      icon: Icons.alternate_email_rounded,
                      label: 'X (Twitter)',
                      handle: '@${socials.x}',
                      platformColor: const Color(0xFF94A3B8),
                      onTap: () => _openUrl(
                        context,
                        'https://x.com/${socials.x}',
                      ),
                    ),
                  if (socials.tiktok != null && socials.tiktok!.isNotEmpty)
                    _SocialChipButton(
                      icon: Icons.music_note_rounded,
                      label: 'TikTok',
                      handle: '@${socials.tiktok}',
                      platformColor: const Color(0xFF25F4EE),
                      onTap: () => _openUrl(
                        context,
                        'https://www.tiktok.com/@${socials.tiktok}',
                      ),
                    ),
                  if (socials.website != null && socials.website!.isNotEmpty)
                    _SocialChipButton(
                      icon: Icons.language_rounded,
                      label: 'Website',
                      handle: Uri.tryParse(socials.website!)?.host ?? 'Official',
                      platformColor: AppColors.metallicGold,
                      onTap: () => _openUrl(context, socials.website!),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SocialChipButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String handle;
  final Color platformColor;
  final VoidCallback onTap;

  const _SocialChipButton({
    required this.icon,
    required this.label,
    required this.handle,
    required this.platformColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceLow,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: platformColor.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: platformColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: platformColor),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.labelSm(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ).copyWith(fontSize: 11),
                  ),
                  Text(
                    handle,
                    style: AppTextStyles.telemetrySm(
                      color: AppColors.textSecondary,
                    ).copyWith(fontSize: 9.5),
                  ),
                ],
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.open_in_new_rounded,
                size: 13,
                color: platformColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
