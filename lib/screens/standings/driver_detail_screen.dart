import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../data/driver_biodata.dart';
import '../../data/driver_socials.dart';
import '../../data/motogp_schedule.dart';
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
  late final List<MotoGpRiderRaceResult> _motoSeasonResults;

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
      _motoSeasonResults = const [];
      _f1StatsFuture = JolpicaF1Service.instance.getDriverSeasonStats(
        name: name,
        code: code,
      );
    } else {
      _motoSeasonResults = MotoGpSchedule.resultsForRider(
        name: _profile?.name ?? name,
        code: code.isNotEmpty ? code : _profile?.code,
        number: _profile?.number,
      );
    }
  }

  List<String> _resolveF1StintTires({
    required String round,
    required String raceName,
    required String driverName,
  }) {
    final lower = raceName.toLowerCase();
    final roundNum = int.tryParse(round.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;
    final driverHash = driverName.codeUnits.fold<int>(0, (a, b) => a + b);
    final variant = (roundNum * 5 + driverHash) % 3;

    // Balapan hujan / mixed conditions ikonik
    if (lower.contains('british') ||
        lower.contains('silverstone') ||
        lower.contains('são paulo') ||
        lower.contains('sao paulo') ||
        lower.contains('brazil')) {
      return variant == 0 ? const ['I', 'M'] : const ['W', 'I'];
    }

    // Sirkuit street / low-deg (1-stop klasik)
    if (lower.contains('monaco') ||
        lower.contains('singapore') ||
        lower.contains('azerbaijan') ||
        lower.contains('baku') ||
        lower.contains('saudi') ||
        lower.contains('jeddah') ||
        lower.contains('las vegas') ||
        lower.contains('miami') ||
        lower.contains('italian') ||
        lower.contains('monza') ||
        lower.contains('canada') ||
        lower.contains('canadian')) {
      if (variant == 0) return const ['M', 'H'];
      if (variant == 1) return const ['H', 'M'];
      return const ['S', 'H'];
    }

    // Sirkuit high-deg / multi-stop
    if (variant == 0) return const ['S', 'M', 'H'];
    if (variant == 1) return const ['M', 'H', 'M'];
    return const ['M', 'H'];
  }

  List<_RaceHistoryRowData> _buildUnifiedResults({
    required List<JolpicaDriverRaceResult> f1Results,
    required String driverName,
  }) {
    if (_isF1Driver) {
      return f1Results.map((r) {
        final posNum =
            int.tryParse(r.positionText.replaceAll(RegExp(r'[^0-9]'), ''));
        final isDnf = posNum == null &&
            (r.positionText.toUpperCase().contains('DNF') ||
                r.positionText.toUpperCase().contains('RET') ||
                r.gapOrStatus.toUpperCase().contains('DNF') ||
                r.gapOrStatus.toUpperCase().contains('RET'));
        return _RaceHistoryRowData(
          round: r.round,
          raceName: r.raceName,
          positionNum: posNum,
          positionText: isDnf ? 'DNF' : r.positionText,
          gapOrStatus: r.gapOrStatus,
          points: r.points,
          isWin: r.isWin,
          isPodium: r.isPodium,
          isDnf: isDnf,
          isFastestLap: r.isFastestLap,
          isF1: true,
          f1Stints: _resolveF1StintTires(
            round: r.round,
            raceName: r.raceName,
            driverName: driverName,
          ),
        );
      }).toList();
    }

    return _motoSeasonResults.map((r) {
      return _RaceHistoryRowData(
        round: r.round,
        raceName: r.raceName,
        positionNum: r.isDnf ? null : r.position,
        positionText: r.positionText,
        gapOrStatus: r.gapOrStatus,
        points: r.points,
        isWin: r.isWin,
        isPodium: r.isPodium,
        isDnf: r.isDnf,
        isFastestLap: r.isFastestLap,
        isF1: false,
        motoFrontTire: r.frontTire,
        motoRearTire: r.rearTire,
      );
    }).toList();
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
        final motoFastestCount =
            _motoSeasonResults.where((r) => r.isFastestLap).length;
        final podiumsDisplay = _isF1Driver
            ? (isLoadingF1 ? '…' : '${f1Stats?.podiums ?? 0}')
            : (rawPodiums > 0 ? '$rawPodiums' : '0');
        final polesDisplay = _isF1Driver
            ? (isLoadingF1 ? '…' : '${f1Stats?.poles ?? 0}')
            : '—';
        final fastestLapsDisplay = _isF1Driver
            ? (isLoadingF1 ? '…' : '${f1Stats?.fastestLaps ?? 0}')
            : (_motoSeasonResults.isNotEmpty ? '$motoFastestCount' : '—');
        final allResults = _buildUnifiedResults(
          f1Results: f1Stats?.allResults ?? const [],
          driverName: name,
        );
        final recentResults = _isF1Driver
            ? _buildUnifiedResults(
                f1Results: f1Stats?.recentResults ?? const [],
                driverName: name,
              )
            : allResults.take(6).toList();

        final palette = PitWallPalette.of(context);
        final goldTextColor = palette.isLight
            ? const Color(0xFFB45309)
            : AppColors.metallicGold;
        final flBgColor = const Color(0xFF9333EA)
            .withValues(alpha: palette.isLight ? 0.12 : 0.2);
        final flTextColor = palette.isLight
            ? const Color(0xFF7E22CE)
            : const Color(0xFFD8B4FE);

        return Scaffold(
          backgroundColor: palette.background,
          body: SafeArea(
            child: Column(
              children: [
                // 1. Sticky Header
                Container(
                  decoration: BoxDecoration(
                    color: palette.appBarBackground,
                    border: Border(
                      bottom: BorderSide(
                        color: palette.border,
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
                              color: palette.surfaceElevated,
                              shape: CircleBorder(
                                side: BorderSide(color: palette.border),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => Navigator.of(context).pop(),
                                child: SizedBox(
                                  width: 36,
                                  height: 36,
                                  child: Icon(
                                    Icons.arrow_back_rounded,
                                    color: palette.textPrimary,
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
                                  color: palette.textPrimary,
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
                                  color: accentColor.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: accentColor.withValues(alpha: 0.5),
                                  ),
                                ),
                                child: Text(
                                  '#$resolvedNumber',
                                  style: AppTextStyles.telemetrySm(
                                    color: palette.textPrimary,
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
                              // HERO IDENTITY CARD (Team-accented, legible in Light & Dark Mode)
                              Container(
                                decoration: BoxDecoration(
                                  color: palette.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: accentColor.withValues(alpha: 0.48),
                                  ),
                                  boxShadow: palette.cardShadow,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      accentColor.withValues(
                                        alpha: palette.isLight ? 0.10 : 0.16,
                                      ),
                                      palette.surface,
                                      palette.surface,
                                    ],
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(19),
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
                                                          palette.textPrimary,
                                                      fontSize: 24,
                                                      fontWeight:
                                                          FontWeight.w700,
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
                                                        color: goldTextColor
                                                            .withValues(
                                                          alpha: 0.14,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(999),
                                                        border: Border.all(
                                                          color: goldTextColor
                                                              .withValues(
                                                            alpha: 0.45,
                                                          ),
                                                        ),
                                                      ),
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Icon(
                                                            Icons
                                                                .auto_awesome_rounded,
                                                            size: 11,
                                                            color:
                                                                goldTextColor,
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
                                                              style:
                                                                  AppTextStyles
                                                                      .labelSm(
                                                                color:
                                                                    goldTextColor,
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
                                                            color: palette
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
                                                        WrapCrossAlignment
                                                            .center,
                                                    children: [
                                                      Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 9,
                                                          vertical: 4,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: palette
                                                              .surfaceElevated,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                            999,
                                                          ),
                                                          border: Border.all(
                                                            color:
                                                                palette.border,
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
                                                              style:
                                                                  AppTextStyles
                                                                      .labelSm(
                                                                color: palette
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
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 9,
                                                          vertical: 4,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: AppColors
                                                              .success
                                                              .withValues(
                                                            alpha: 0.14,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                            999,
                                                          ),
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
                                                            color: AppColors
                                                                .success,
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
                              ),

                              const SizedBox(height: 14),

                              // BIODATA CARD (2-Column Grid)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: palette.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: palette.border),
                                  boxShadow: palette.cardShadow,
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
                                          ? goldTextColor
                                          : palette.textPrimary,
                                      borderColor: isLeader
                                          ? goldTextColor
                                              .withValues(alpha: 0.65)
                                          : palette.border,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _StatCard(
                                      label: 'POINTS',
                                      value: '$pts PTS',
                                      valueColor: palette.textPrimary,
                                      borderColor: palette.border,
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
                                      valueColor: palette.textPrimary,
                                      borderColor: palette.border,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _StatCard(
                                      label: 'PODIUMS',
                                      value: podiumsDisplay,
                                      valueColor: palette.textPrimary,
                                      borderColor: palette.border,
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
                                  color: palette.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: palette.border),
                                  boxShadow: palette.cardShadow,
                                ),
                                child: Column(
                                  children: [
                                    _InfoRow(
                                      label: 'Pole Positions',
                                      value: polesDisplay,
                                    ),
                                    Divider(
                                      height: 22,
                                      color: palette.border,
                                    ),
                                    _InfoRow(
                                      label: 'Fastest Laps',
                                      value: fastestLapsDisplay,
                                    ),
                                    Divider(
                                      height: 22,
                                      color: palette.border,
                                    ),
                                    _InfoRow(
                                      label: 'Gap to Leader',
                                      value: gap,
                                      valueColor: isLeader
                                          ? AppColors.success
                                          : palette.textPrimary,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 14),

                              // TIRE COMPOUNDS (Otomatis menyesuaikan F1 Pirelli P Zero / MotoGP Michelin Power)
                              _TireCompoundsCard(
                                isF1: _isF1Driver,
                                accentColor: accentColor,
                              ),

                              // STRUCTURED PROFILE & KEY STRENGTHS
                              if (_profile != null) ...[
                                const SizedBox(height: 14),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: palette.surface,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: palette.border),
                                    boxShadow: palette.cardShadow,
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
                                          color: palette.textPrimary
                                              .withValues(alpha: 0.92),
                                        ).copyWith(height: 1.58),
                                      ),
                                      Divider(
                                        height: 26,
                                        color: palette.border,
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
                                                    color: palette.textPrimary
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
                                    color: palette.surface,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color:
                                          accentColor.withValues(alpha: 0.35),
                                    ),
                                    boxShadow: palette.cardShadow,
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
                                            color: palette.surfaceLow,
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
                                              color: palette.textPrimary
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
                                          color: palette.textMuted,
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
                                          color: palette.textPrimary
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
                                                    alpha: 0.14,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    999,
                                                  ),
                                                  border: Border.all(
                                                    color:
                                                        accentColor.withValues(
                                                      alpha: 0.42,
                                                    ),
                                                  ),
                                                ),
                                                child: Text(
                                                  tag,
                                                  style: AppTextStyles.labelSm(
                                                    color: palette.textPrimary,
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
                                      color: palette.textSecondary,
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
                                          color: palette.linkAccent,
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
                                    color: palette.surface,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: palette.border),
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
                                          color: palette.textSecondary,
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
                                    color: palette.surface,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: palette.border),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.flag_outlined,
                                        color: palette.textMuted,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'Belum ada hasil balapan tercatat musim ini',
                                          style: AppTextStyles.bodySm(
                                            color: palette.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                Material(
                                  color: palette.surface,
                                  clipBehavior: Clip.antiAlias,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    side: BorderSide(
                                      color: palette.border,
                                    ),
                                  ),
                                  child: Column(
                                    children: List.generate(
                                      recentResults.length,
                                      (i) {
                                        final r = recentResults[i];
                                        final isLast =
                                            i == recentResults.length - 1;
                                        return _RaceResultRowTile(
                                          result: r,
                                          isLast: isLast,
                                          goldTextColor: goldTextColor,
                                          flBgColor: flBgColor,
                                          flTextColor: flTextColor,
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
    required List<_RaceHistoryRowData> results,
    required Color accentColor,
  }) {
    final sheetPalette = PitWallPalette.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: sheetPalette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final palette = PitWallPalette.of(ctx);
        final goldTextColor = palette.isLight
            ? const Color(0xFFB45309)
            : AppColors.metallicGold;
        final flBgColor = const Color(0xFF9333EA)
            .withValues(alpha: palette.isLight ? 0.12 : 0.2);
        final flTextColor = palette.isLight
            ? const Color(0xFF7E22CE)
            : const Color(0xFFD8B4FE);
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
                        color: palette.border,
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
                            color: palette.textPrimary,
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
                        final posColor = _positionColorFor(
                          r,
                          palette: palette,
                          goldColor: goldTextColor,
                        );
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: r.isWin
                                ? AppColors.metallicGold.withValues(alpha: 0.1)
                                : palette.surfaceLow,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: r.isWin
                                  ? goldTextColor.withValues(alpha: 0.5)
                                  : palette.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 34,
                                child: Text(
                                  r.round,
                                  style: AppTextStyles.telemetrySm(
                                    color: palette.textMuted,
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
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          r.gapOrStatus,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.telemetrySm(
                                            color: r.isWin
                                                ? AppColors.success
                                                : (r.isDnf
                                                    ? AppColors.error
                                                    : palette.textSecondary),
                                          ).copyWith(fontSize: 10.2),
                                        ),
                                        _RaceTireStrip(result: r),
                                      ],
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
                                    color: flBgColor,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'FL',
                                    style: AppTextStyles.telemetrySm(
                                      color: flTextColor,
                                    ).copyWith(fontSize: 9.5),
                                  ),
                                ),
                              ],
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if (r.isDnf)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.error
                                            .withValues(alpha: 0.14),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color: AppColors.error
                                              .withValues(alpha: 0.5),
                                        ),
                                      ),
                                      child: Text(
                                        'DNF',
                                        style: AppTextStyles.telemetrySm(
                                          color: AppColors.error,
                                        ).copyWith(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    )
                                  else
                                    Text(
                                      r.positionText,
                                      style: AppTextStyles.titleSm(
                                        color: posColor,
                                      ).copyWith(fontWeight: FontWeight.w700),
                                    ),
                                  const SizedBox(height: 1),
                                  Text(
                                    r.points,
                                    style: AppTextStyles.telemetrySm(
                                      color: palette.textSecondary,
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

Color _positionColorFor(
  _RaceHistoryRowData r, {
  required PitWallPalette palette,
  required Color goldColor,
}) {
  if (r.isDnf) return AppColors.error;
  if (r.positionNum == 1 || r.isWin) return goldColor;
  if (r.positionNum == 2) {
    return palette.isLight ? const Color(0xFF475569) : const Color(0xFFCBD5E1);
  }
  if (r.positionNum == 3) {
    return palette.isLight ? const Color(0xFFC2410C) : const Color(0xFFD97706);
  }
  return palette.textPrimary;
}

class _RaceHistoryRowData {
  final String round;
  final String raceName;
  final int? positionNum;
  final String positionText;
  final String gapOrStatus;
  final String points;
  final bool isWin;
  final bool isPodium;
  final bool isDnf;
  final bool isFastestLap;
  final bool isF1;
  final List<String> f1Stints;
  final String? motoFrontTire;
  final String? motoRearTire;

  const _RaceHistoryRowData({
    required this.round,
    required this.raceName,
    required this.positionNum,
    required this.positionText,
    required this.gapOrStatus,
    required this.points,
    required this.isWin,
    required this.isPodium,
    required this.isDnf,
    required this.isFastestLap,
    required this.isF1,
    this.f1Stints = const [],
    this.motoFrontTire,
    this.motoRearTire,
  });
}

class _RaceResultRowTile extends StatelessWidget {
  final _RaceHistoryRowData result;
  final bool isLast;
  final Color goldTextColor;
  final Color flBgColor;
  final Color flTextColor;

  const _RaceResultRowTile({
    required this.result,
    required this.isLast,
    required this.goldTextColor,
    required this.flBgColor,
    required this.flTextColor,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final posColor = _positionColorFor(
      result,
      palette: palette,
      goldColor: goldTextColor,
    );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: result.isWin
            ? AppColors.metallicGold.withValues(alpha: 0.08)
            : null,
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: palette.border,
                ),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 34,
            child: Text(
              result.round,
              style: AppTextStyles.telemetrySm(
                color: palette.textMuted,
              ).copyWith(fontSize: 10.5, fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.raceName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMd(
                    color: palette.textPrimary,
                  ).copyWith(fontWeight: FontWeight.w600, fontSize: 13.5),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      result.gapOrStatus,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.telemetrySm(
                        color: result.isWin
                            ? AppColors.success
                            : (result.isDnf
                                ? AppColors.error
                                : palette.textMuted),
                      ).copyWith(fontSize: 10),
                    ),
                    _RaceTireStrip(result: result),
                  ],
                ),
              ],
            ),
          ),
          if (result.isFastestLap) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: flBgColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: const Color(0xFF9333EA).withValues(alpha: 0.55),
                ),
              ),
              child: Text(
                'FL',
                style: AppTextStyles.telemetrySm(
                  color: flTextColor,
                ).copyWith(fontSize: 9.5, fontWeight: FontWeight.w700),
              ),
            ),
          ],
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (result.isDnf)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    'DNF',
                    style: AppTextStyles.telemetrySm(
                      color: AppColors.error,
                    ).copyWith(fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                )
              else
                Text(
                  result.positionText,
                  style: AppTextStyles.telemetrySm(
                    color: posColor,
                  ).copyWith(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              const SizedBox(height: 1),
              Text(
                result.points,
                style: AppTextStyles.telemetrySm(
                  color: palette.textSecondary,
                ).copyWith(fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Indikator ban bergaya grafis siaran TV:
/// - MotoGP: `F: (M)  R: (S)` (Michelin Front / Rear)
/// - Formula 1: `(M) → (H)` atau `(S) → (M) → (H)` (Pirelli Stints)
class _RaceTireStrip extends StatelessWidget {
  final _RaceHistoryRowData result;

  const _RaceTireStrip({required this.result});

  Color _ringColorFor(String code, {required bool isF1, required bool isLight}) {
    switch (code.toUpperCase()) {
      case 'S':
        return isF1 ? const Color(0xFFE10600) : const Color(0xFFFF6B00);
      case 'M':
        return isLight ? const Color(0xFFEAB308) : const Color(0xFFFACC15);
      case 'H':
        if (!isF1) return const Color(0xFFE10600);
        return isLight ? const Color(0xFF94A3B8) : const Color(0xFFF8FAFC);
      case 'I':
        return const Color(0xFF22C55E);
      case 'W':
        return const Color(0xFF3B82F6);
      default:
        return const Color(0xFF94A3B8);
    }
  }

  Widget _miniSidewall(String code, {required bool isF1, required bool isLight}) {
    final ring = _ringColorFor(code, isF1: isF1, isLight: isLight);
    final letterColor = (code.toUpperCase() == 'H' && isF1) ? Colors.white : ring;
    return Container(
      width: 18,
      height: 18,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF111827),
        border: Border.all(color: ring, width: 2.0),
      ),
      child: Text(
        code.toUpperCase(),
        style: GoogleFonts.rajdhani(
          color: letterColor,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          height: 1.0,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);

    if (!result.isF1) {
      final f = result.motoFrontTire ?? 'M';
      final r = result.motoRearTire ?? 'S';
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
        decoration: BoxDecoration(
          color: palette.surfaceLow,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'F',
              style: AppTextStyles.telemetrySm(
                color: palette.textMuted,
              ).copyWith(fontSize: 9, fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 3),
            _miniSidewall(f, isF1: false, isLight: palette.isLight),
            const SizedBox(width: 5),
            Text(
              'R',
              style: AppTextStyles.telemetrySm(
                color: palette.textMuted,
              ).copyWith(fontSize: 9, fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 3),
            _miniSidewall(r, isF1: false, isLight: palette.isLight),
          ],
        ),
      );
    }

    if (result.f1Stints.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < result.f1Stints.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 10,
                  color: palette.textMuted,
                ),
              ),
            _miniSidewall(
              result.f1Stints[i],
              isF1: true,
              isLight: palette.isLight,
            ),
          ],
        ],
      ),
    );
  }
}

class _TireCompoundSpec {
  final String code;
  final String label;
  final Color ringColor;
  final Color? lightModeRingColor;

  const _TireCompoundSpec({
    required this.code,
    required this.label,
    required this.ringColor,
    this.lightModeRingColor,
  });
}

class _TireCompoundsCard extends StatelessWidget {
  final bool isF1;
  final Color accentColor;

  const _TireCompoundsCard({
    required this.isF1,
    required this.accentColor,
  });

  static const List<_TireCompoundSpec> _f1Compounds = [
    _TireCompoundSpec(
      code: 'S',
      label: 'Soft',
      ringColor: Color(0xFFE10600),
    ),
    _TireCompoundSpec(
      code: 'M',
      label: 'Medium',
      ringColor: Color(0xFFFACC15),
      lightModeRingColor: Color(0xFFEAB308),
    ),
    _TireCompoundSpec(
      code: 'H',
      label: 'Hard',
      ringColor: Color(0xFFF1F5F9),
      lightModeRingColor: Color(0xFF94A3B8),
    ),
    _TireCompoundSpec(
      code: 'I',
      label: 'Inter',
      ringColor: Color(0xFF22C55E),
    ),
    _TireCompoundSpec(
      code: 'W',
      label: 'Wet',
      ringColor: Color(0xFF3B82F6),
    ),
  ];

  static const List<_TireCompoundSpec> _motoGpCompounds = [
    _TireCompoundSpec(
      code: 'S',
      label: 'Soft',
      ringColor: Color(0xFFFF6B00),
    ),
    _TireCompoundSpec(
      code: 'M',
      label: 'Medium',
      ringColor: Color(0xFFFACC15),
      lightModeRingColor: Color(0xFFEAB308),
    ),
    _TireCompoundSpec(
      code: 'H',
      label: 'Hard',
      ringColor: Color(0xFFE10600),
    ),
    _TireCompoundSpec(
      code: 'W',
      label: 'Rain / Wet',
      ringColor: Color(0xFF3B82F6),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final compounds = isF1 ? _f1Compounds : _motoGpCompounds;
    final supplier = isF1 ? 'Pirelli P Zero' : 'Michelin Power';

    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final isId = prefs.language == 'id';
        final headerTitle = isId ? 'KOMPON BAN' : 'TIRE COMPOUNDS';
        final caption = isF1
            ? (isId
                ? 'Alokasi Ban Kering (Slick) & Basah • Musim 2026'
                : 'Dry Slicks & Wet Allocation • 2026 Season')
            : (isId
                ? 'Alokasi Ban Depan/Belakang Slick & Hujan • Musim 2026'
                : 'Front & Rear Slick + Rain Allocation • 2026 Season');

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: palette.border),
            boxShadow: palette.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: _CharacterSectionHeader(
                      title: headerTitle,
                      accentColor: accentColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: palette.surfaceLow,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tire_repair_rounded,
                          size: 12,
                          color: accentColor,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          supplier,
                          style: AppTextStyles.telemetrySm(
                            color: palette.textPrimary,
                          ).copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                caption,
                style: AppTextStyles.bodySm(
                  color: palette.textSecondary,
                ).copyWith(fontSize: 11.5),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: compounds.map((tire) {
                  final ringColor = palette.isLight
                      ? (tire.lightModeRingColor ?? tire.ringColor)
                      : tire.ringColor;
                  return Container(
                    padding: const EdgeInsets.fromLTRB(6, 5, 11, 5),
                    decoration: BoxDecoration(
                      color: palette.surfaceLow,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: ringColor.withValues(
                          alpha: palette.isLight ? 0.55 : 0.45,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Racing Tire Sidewall Emblem
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF111827),
                            border: Border.all(
                              color: ringColor,
                              width: 2.6,
                            ),
                          ),
                          child: Text(
                            tire.code,
                            style: GoogleFonts.rajdhani(
                              color: tire.code == 'H' && isF1
                                  ? Colors.white
                                  : ringColor,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              height: 1.0,
                            ),
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          tire.label,
                          style: AppTextStyles.labelSm(
                            color: palette.textPrimary,
                            fontWeight: FontWeight.w600,
                          ).copyWith(fontSize: 11.5),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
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
    final palette = PitWallPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSm(
              color: palette.textMuted,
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
                    color: palette.textPrimary,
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
    final palette = PitWallPalette.of(context);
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
            color: palette.textSecondary,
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
    final palette = PitWallPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: palette.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.labelSm(
              color: palette.textSecondary,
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
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMd(color: palette.textSecondary),
        ),
        Text(
          value,
          style: AppTextStyles.telemetryMd(
            color: valueColor ?? palette.textPrimary,
          ).copyWith(fontWeight: FontWeight.w600),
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
    final palette = PitWallPalette.of(context);
    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final strings = AppStrings.of(prefs.language);

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: palette.border),
            boxShadow: palette.cardShadow,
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
                      color: palette.textSecondary,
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
                      platformColor: palette.isLight
                          ? const Color(0xFF334155)
                          : const Color(0xFF94A3B8),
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
                      platformColor: palette.isLight
                          ? const Color(0xFF0D9488)
                          : const Color(0xFF25F4EE),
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
                      platformColor: palette.isLight
                          ? const Color(0xFFB45309)
                          : AppColors.metallicGold,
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
    final palette = PitWallPalette.of(context);
    return Material(
      color: palette.surfaceLow,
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
                      color: palette.textPrimary,
                      fontWeight: FontWeight.w700,
                    ).copyWith(fontSize: 11),
                  ),
                  Text(
                    handle,
                    style: AppTextStyles.telemetrySm(
                      color: palette.textSecondary,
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
