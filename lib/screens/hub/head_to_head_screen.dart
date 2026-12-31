import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/motorsport_profiles.dart';
import '../../data/team_catalog.dart';
import '../../l10n/app_strings.dart';
import '../../models/standing_entry.dart';
import '../../services/jolpica_f1_service.dart';
import '../../services/user_preferences_service.dart';
import '../../widgets/country_flag.dart';
import '../../widgets/driver_portrait.dart';
import '../../widgets/team_logo_badge.dart';
import '../standings/driver_detail_screen.dart';

class _H2hCompetitor {
  final int championshipPos;
  final String name;
  final String code;
  final String number;
  final String countryCode;
  final String team;
  final int points;
  final int wins;
  final int podiums;
  final int worldTitles;
  final Color color;
  final String? wikiTitle;

  const _H2hCompetitor({
    required this.championshipPos,
    required this.name,
    required this.code,
    required this.number,
    required this.countryCode,
    required this.team,
    required this.points,
    required this.wins,
    required this.podiums,
    required this.worldTitles,
    required this.color,
    this.wikiTitle,
  });

  String get lastName {
    final parts = name.trim().split(' ');
    return parts.isNotEmpty ? parts.last : name;
  }
}

/// Halaman perbandingan statistik 2 pembalap/rider bergaya grafis siaran TV F1/MotoGP.
class HeadToHeadScreen extends StatefulWidget {
  final bool isMotoGP;

  const HeadToHeadScreen({
    super.key,
    this.isMotoGP = false,
  });

  @override
  State<HeadToHeadScreen> createState() => _HeadToHeadScreenState();
}

class _HeadToHeadScreenState extends State<HeadToHeadScreen> {
  late bool _isMotoGP;
  late List<_H2hCompetitor> _competitors;
  int _leftIndex = 0;
  int _rightIndex = 1;

  static const Map<String, int> _careerWorldTitles = {
    'lewis hamilton': 7,
    'max verstappen': 4,
    'fernando alonso': 2,
    'lando norris': 1,
    'marc márquez': 8,
    'marc marquez': 8,
    'francesco bagnaia': 3,
    'jorge martín': 2,
    'jorge martin': 2,
    'fabio quartararo': 1,
    'joan mir': 2,
    'pedro acosta': 2,
    'alex márquez': 2,
    'alex marquez': 2,
    'johann zarco': 2,
    'enea bastianini': 1,
    'brad binder': 1,
    'maverick viñales': 1,
    'maverick vinales': 1,
    'franco morbidelli': 1,
    'ai ogura': 1,
    'diogo moreira': 1,
  };

    // ==================== FULL 22 F1 DRIVERS (11 TEAMS, 2026) ====================
    // Fallback offline-first lengkap seluruh 22 pembalap F1 2026 (diperbarui otomatis jika Jolpica aktif)
    static final List<_H2hCompetitor> _fallbackF1 = _buildFull2026Grid(
      isMotoGP: false,
    );

    // ==================== FULL 22 MOTOGP RIDERS (11 TEAMS, 2026) ====================
    static final List<_H2hCompetitor> _motoGp2026 = _buildFull2026Grid(
      isMotoGP: true,
    );

    static const Map<String, ({int pos, int pts, int wins, int podiums, String cc})>
        _f1SeedStats2026 = {
      'max verstappen': (pos: 1, pts: 437, wins: 9, podiums: 14, cc: 'nl'),
      'lando norris': (pos: 2, pts: 374, wins: 4, podiums: 13, cc: 'gb'),
      'charles leclerc': (pos: 3, pts: 356, wins: 3, podiums: 13, cc: 'mc'),
      'oscar piastri': (pos: 4, pts: 292, wins: 2, podiums: 8, cc: 'au'),
      'george russell': (pos: 5, pts: 245, wins: 2, podiums: 4, cc: 'gb'),
      'lewis hamilton': (pos: 6, pts: 223, wins: 2, podiums: 5, cc: 'gb'),
      'kimi antonelli': (pos: 7, pts: 210, wins: 2, podiums: 6, cc: 'it'),
      'andrea kimi antonelli': (pos: 7, pts: 210, wins: 2, podiums: 6, cc: 'it'),
      'carlos sainz': (pos: 8, pts: 185, wins: 1, podiums: 4, cc: 'es'),
      'fernando alonso': (pos: 9, pts: 98, wins: 0, podiums: 1, cc: 'es'),
      'yuki tsunoda': (pos: 10, pts: 86, wins: 0, podiums: 1, cc: 'jp'),
      'pierre gasly': (pos: 11, pts: 72, wins: 0, podiums: 1, cc: 'fr'),
      'alex albon': (pos: 12, pts: 64, wins: 0, podiums: 0, cc: 'th'),
      'nico hülkenberg': (pos: 13, pts: 54, wins: 0, podiums: 0, cc: 'de'),
      'esteban ocon': (pos: 14, pts: 48, wins: 0, podiums: 0, cc: 'fr'),
      'liam lawson': (pos: 15, pts: 42, wins: 0, podiums: 0, cc: 'nz'),
      'lance stroll': (pos: 16, pts: 36, wins: 0, podiums: 0, cc: 'ca'),
      'oliver bearman': (pos: 17, pts: 28, wins: 0, podiums: 0, cc: 'gb'),
      'isack hadjar': (pos: 18, pts: 24, wins: 0, podiums: 0, cc: 'fr'),
      'gabriel bortoleto': (pos: 19, pts: 18, wins: 0, podiums: 0, cc: 'br'),
      'franco colapinto': (pos: 20, pts: 14, wins: 0, podiums: 0, cc: 'ar'),
      'sergio pérez': (pos: 21, pts: 12, wins: 0, podiums: 0, cc: 'mx'),
      'valtteri bottas': (pos: 22, pts: 8, wins: 0, podiums: 0, cc: 'fi'),
    };

    static const Map<String, ({int pos, int pts, int wins, int podiums, String cc})>
        _motoSeedStats2026 = {
      'marc márquez': (pos: 1, pts: 459, wins: 7, podiums: 14, cc: 'es'),
      'marco bezzecchi': (pos: 2, pts: 419, wins: 4, podiums: 12, cc: 'it'),
      'jorge martín': (pos: 3, pts: 416, wins: 4, podiums: 11, cc: 'es'),
      'pedro acosta': (pos: 4, pts: 348, wins: 2, podiums: 9, cc: 'es'),
      'francesco bagnaia': (pos: 5, pts: 332, wins: 2, podiums: 8, cc: 'it'),
      'álex márquez': (pos: 6, pts: 274, wins: 1, podiums: 6, cc: 'es'),
      'ai ogura': (pos: 7, pts: 242, wins: 1, podiums: 5, cc: 'jp'),
      'fabio quartararo': (pos: 8, pts: 218, wins: 1, podiums: 4, cc: 'fr'),
      'raúl fernández': (pos: 9, pts: 204, wins: 0, podiums: 3, cc: 'es'),
      'fabio di giannantonio': (pos: 10, pts: 196, wins: 0, podiums: 3, cc: 'it'),
      'brad binder': (pos: 11, pts: 184, wins: 0, podiums: 2, cc: 'za'),
      'enea bastianini': (pos: 12, pts: 174, wins: 0, podiums: 2, cc: 'it'),
      'maverick viñales': (pos: 13, pts: 162, wins: 0, podiums: 2, cc: 'es'),
      'franco morbidelli': (pos: 14, pts: 148, wins: 0, podiums: 1, cc: 'it'),
      'fermín aldeguer': (pos: 15, pts: 136, wins: 0, podiums: 1, cc: 'es'),
      'diogo moreira': (pos: 16, pts: 124, wins: 0, podiums: 1, cc: 'br'),
      'johann zarco': (pos: 17, pts: 112, wins: 0, podiums: 0, cc: 'fr'),
      'luca marini': (pos: 18, pts: 96, wins: 0, podiums: 0, cc: 'it'),
      'joan mir': (pos: 19, pts: 88, wins: 0, podiums: 0, cc: 'es'),
      'jack miller': (pos: 20, pts: 76, wins: 0, podiums: 0, cc: 'au'),
      'álex rins': (pos: 21, pts: 64, wins: 0, podiums: 0, cc: 'es'),
      'toprak razgatlıoğlu': (pos: 22, pts: 58, wins: 0, podiums: 0, cc: 'tr'),
    };

    static List<_H2hCompetitor> _buildFull2026Grid({required bool isMotoGP}) {
      final seriesKey = isMotoGP ? 'motogp' : 'f1';
      final seedMap = isMotoGP ? _motoSeedStats2026 : _f1SeedStats2026;
      final teams = TeamCatalog.allTeams.where((t) => t.series == seriesKey);
      final list = <_H2hCompetitor>[];
      int fallbackPos = 1;

      for (final team in teams) {
        for (final riderName in team.riders2026) {
          final lower = riderName.toLowerCase();
          final seed = seedMap[lower];
          final profile = MotorsportProfiles.findDriver(riderName);
          final titles = _careerWorldTitles[lower] ?? 0;

          list.add(
            _H2hCompetitor(
              championshipPos: seed?.pos ?? fallbackPos,
              name: riderName,
              code: profile?.code ??
                  riderName
                      .replaceAll(RegExp(r'[^A-Za-z]'), '')
                      .substring(0, 3)
                      .toUpperCase(),
              number: profile?.number ?? '${seed?.pos ?? fallbackPos}',
              countryCode: seed?.cc ?? profile?.nationality ?? team.countryCode,
              team: team.name,
              points: seed?.pts ?? 0,
              wins: seed?.wins ?? 0,
              podiums: seed?.podiums ?? 0,
              worldTitles: titles,
              color: Color(team.colorValue),
              wikiTitle: profile?.wikiTitle,
            ),
          );
          fallbackPos++;
        }
      }

      list.sort((a, b) => a.championshipPos.compareTo(b.championshipPos));
      return list;
    }

  @override
  void initState() {
    super.initState();
    _isMotoGP = widget.isMotoGP;
    _competitors = _isMotoGP ? _motoGp2026 : _fallbackF1;
    if (!_isMotoGP) {
      _loadLiveF1();
    }
  }

  Future<void> _loadLiveF1() async {
    try {
      final list = await JolpicaF1Service.instance.getDriverStandings();
      if (!mounted || list.isEmpty || _isMotoGP) return;
      final mapped = List.generate(
        list.length,
        (i) => _mapStandingToCompetitor(list[i], i + 1),
      );
      if (mapped.length >= 2) {
        setState(() {
          _competitors = mapped;
          _leftIndex = _leftIndex.clamp(0, mapped.length - 1);
          _rightIndex = _rightIndex.clamp(0, mapped.length - 1);
          if (_leftIndex == _rightIndex) _rightIndex = 1;
        });
      }
    } catch (_) {}
  }

  _H2hCompetitor _mapStandingToCompetitor(StandingEntry e, int fallbackPos) {
    final profile = MotorsportProfiles.findDriver(e.name);
    final pts = int.tryParse(e.pts) ?? 0;
    final pos = int.tryParse(e.pos) ?? fallbackPos;
    final winsMatch = RegExp(r'(\d+)\s*Win', caseSensitive: false).firstMatch(
      e.stats,
    );
    final podMatch = RegExp(r'(\d+)\s*Pod', caseSensitive: false).firstMatch(
      e.stats,
    );
    final wins =
        winsMatch != null ? (int.tryParse(winsMatch.group(1)!) ?? 0) : 0;
    final podiums =
        podMatch != null ? (int.tryParse(podMatch.group(1)!) ?? wins) : wins;
    final titles = _careerWorldTitles[e.name.toLowerCase()] ?? 0;

    return _H2hCompetitor(
      championshipPos: pos,
      name: e.name,
      code: profile?.code ?? e.name.substring(0, 3).toUpperCase(),
      number: profile?.number ?? e.pos,
      countryCode: profile?.nationality ?? '',
      team: e.subtitle,
      points: pts,
      wins: wins,
      podiums: podiums,
      worldTitles: titles,
      color: e.color,
      wikiTitle: profile?.wikiTitle,
    );
  }

  void _swapCompetitors() {
    setState(() {
      final tmp = _leftIndex;
      _leftIndex = _rightIndex;
      _rightIndex = tmp;
    });
  }

  void _applyTop2Preset() {
    if (_competitors.length < 2) return;
    setState(() {
      _leftIndex = 0;
      _rightIndex = 1;
    });
  }

  void _applyTeammatePreset() {
    for (int i = 0; i < _competitors.length; i++) {
      for (int j = i + 1; j < _competitors.length; j++) {
        if (_competitors[i].team.toLowerCase() ==
            _competitors[j].team.toLowerCase()) {
          setState(() {
            _leftIndex = i;
            _rightIndex = j;
          });
          return;
        }
      }
    }
  }

  void _applyChampionsPreset() {
    final indexed = List.generate(_competitors.length, (i) => i);
    indexed.sort(
      (a, b) =>
          _competitors[b].worldTitles.compareTo(_competitors[a].worldTitles),
    );
    if (indexed.length >= 2) {
      setState(() {
        _leftIndex = indexed[0];
        _rightIndex = indexed[1];
      });
    }
  }

  void _openDriverProfile(_H2hCompetitor c) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DriverDetailScreen(
          entry: {
            'pos': c.championshipPos.toString().padLeft(2, '0'),
            'code': c.code,
            'name': c.name.toUpperCase(),
            'subtitle': c.team,
            'pts': '${c.points}',
            'gap': c.championshipPos == 1 ? 'LEADER' : '2026 Grid',
            'wins': c.wins,
            'podiums': c.podiums,
            'color': c.color,
            'isMotoGP': _isMotoGP,
            'series': _isMotoGP ? 'motogp' : 'f1',
          },
        ),
      ),
    );
  }

  void _openPicker({required bool isLeft, required AppStrings strings}) {
    final seriesKey = _isMotoGP ? 'motogp' : 'f1';
    final seriesTeams =
        TeamCatalog.allTeams.where((t) => t.series == seriesKey).toList();

    // Kelompokkan indeks _competitors berdasarkan Tim resmi 2026
    final Map<String, List<int>> groupedByTeamId = {};
    final List<int> ungroupedIndices = [];

    for (int i = 0; i < _competitors.length; i++) {
      final comp = _competitors[i];
      final matchedTeam = TeamCatalog.findTeam(comp.team, isMotoGP: _isMotoGP) ??
          seriesTeams.where((t) {
            return t.riders2026.any(
              (r) =>
                  r.toLowerCase().contains(comp.lastName.toLowerCase()) ||
                  comp.name.toLowerCase().contains(r.toLowerCase()),
            );
          }).firstOrNull;
      if (matchedTeam != null) {
        groupedByTeamId.putIfAbsent(matchedTeam.id, () => <int>[]).add(i);
      } else {
        ungroupedIndices.add(i);
      }
    }

    final activeTeams =
        seriesTeams.where((t) => groupedByTeamId[t.id]?.isNotEmpty == true).toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final palette = PitWallPalette.of(ctx);
        return Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: AppTheme.maxContentWidth,
            maxHeight: MediaQuery.of(context).size.height * 0.78,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(
                top: BorderSide(color: palette.border),
                left: BorderSide(color: palette.border),
                right: BorderSide(color: palette.border),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 12, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.h2hChooseCompetitor,
                            style: GoogleFonts.rajdhani(
                              color: palette.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${activeTeams.length} Teams • ${_competitors.length} ${_isMotoGP ? 'Riders' : 'Drivers'}',
                            style: AppTextStyles.bodySm(
                              color: palette.textSecondary,
                            ).copyWith(fontSize: 11.5),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(
                  color: palette.border,
                  height: 1,
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
                    itemCount:
                        activeTeams.length + (ungroupedIndices.isNotEmpty ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, teamIdx) {
                      if (teamIdx >= activeTeams.length) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: ungroupedIndices.map((compIdx) {
                            final c = _competitors[compIdx];
                            final isSelected = isLeft
                                ? compIdx == _leftIndex
                                : compIdx == _rightIndex;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _buildPickerDriverRow(
                                ctx: ctx,
                                c: c,
                                compIdx: compIdx,
                                isLeft: isLeft,
                                isSelected: isSelected,
                              ),
                            );
                          }).toList(),
                        );
                      }

                      final team = activeTeams[teamIdx];
                      final teamColor = Color(team.colorValue);
                      final memberIndices = groupedByTeamId[team.id] ?? const [];

                      return Container(
                        decoration: BoxDecoration(
                          color: palette.surfaceLow,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: teamColor.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Team Header Strip
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(15),
                                ),
                                gradient: LinearGradient(
                                  colors: [
                                    teamColor.withValues(alpha: 0.18),
                                    palette.surfaceLow,
                                  ],
                                ),
                                border: Border(
                                  bottom: BorderSide(
                                    color: palette.border,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 3.5,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: teamColor,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  const SizedBox(width: 9),
                                  TeamLogoBadge(
                                    teamName: team.name,
                                    isMotoGP: _isMotoGP,
                                    fallbackColor: teamColor,
                                    size: 28,
                                    borderRadius: 7,
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          team.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.titleSm(
                                            color: palette.textPrimary,
                                          ).copyWith(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Text(
                                          team.machine,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.telemetrySm(
                                            color: palette.textSecondary,
                                          ).copyWith(fontSize: 9.5),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Team Drivers / Riders
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                children: List.generate(memberIndices.length, (k) {
                                  final compIdx = memberIndices[k];
                                  final c = _competitors[compIdx];
                                  final isSelected = isLeft
                                      ? compIdx == _leftIndex
                                      : compIdx == _rightIndex;
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom:
                                          k == memberIndices.length - 1 ? 0 : 6,
                                    ),
                                    child: _buildPickerDriverRow(
                                      ctx: ctx,
                                      c: c,
                                      compIdx: compIdx,
                                      isLeft: isLeft,
                                      isSelected: isSelected,
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      },
    );
  }

  Widget _buildPickerDriverRow({
    required BuildContext ctx,
    required _H2hCompetitor c,
    required int compIdx,
    required bool isLeft,
    required bool isSelected,
  }) {
    final palette = PitWallPalette.of(ctx);
    return Material(
      color: isSelected
          ? c.color.withValues(alpha: 0.16)
          : palette.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          setState(() {
            if (isLeft) {
              _leftIndex = compIdx;
            } else {
              _rightIndex = compIdx;
            }
          });
          Navigator.of(ctx).pop();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? c.color : palette.border,
            ),
          ),
          child: Row(
            children: [
              DriverPortrait(
                name: c.name,
                code: c.code,
                number: c.number,
                wikiTitle: c.wikiTitle,
                isF1: !_isMotoGP,
                accentColor: c.color,
                size: 36,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSm(
                        color: palette.textPrimary,
                      ).copyWith(fontSize: 13),
                    ),
                    Text(
                      '#${c.number} • P${c.championshipPos}',
                      style: AppTextStyles.telemetrySm(
                        color: palette.textSecondary,
                      ).copyWith(fontSize: 10),
                    ),
                  ],
                ),
              ),
              Text(
                '${c.points} PTS',
                style: AppTextStyles.telemetrySm(
                  color: palette.textPrimary,
                ).copyWith(fontWeight: FontWeight.w700, fontSize: 11),
              ),
              if (isSelected) ...[
                const SizedBox(width: 6),
                Icon(Icons.check_circle_rounded, size: 17, color: c.color),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _ensureDistinctColor(Color leftColor, Color rightColor) {
    if (leftColor.toARGB32() == rightColor.toARGB32()) {
      return const Color(0xFF38BDF8);
    }
    return rightColor;
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = _isMotoGP ? AppColors.motoGpOrange : AppColors.f1Red;
    final left = _competitors[_leftIndex.clamp(0, _competitors.length - 1)];
    final right = _competitors[_rightIndex.clamp(0, _competitors.length - 1)];

    final leftColor = left.color;
    final rightColor = _ensureDistinctColor(leftColor, right.color);

    final totalRaces = _isMotoGP ? 22 : 24;
    final leftAvg = left.points / totalRaces;
    final rightAvg = right.points / totalRaces;

    // Hitung skor keunggulan kategori (6 metrik)
    int leftScore = 0;
    int rightScore = 0;
    void tally(num l, num r, {bool lowerIsBetter = false}) {
      if (l == r) return;
      final leftWins = lowerIsBetter ? l < r : l > r;
      if (leftWins) {
        leftScore++;
      } else {
        rightScore++;
      }
    }

    tally(left.championshipPos, right.championshipPos, lowerIsBetter: true);
    tally(left.points, right.points);
    tally(left.wins, right.wins);
    tally(left.podiums, right.podiums);
    tally(leftAvg, rightAvg);
    tally(left.worldTitles, right.worldTitles);

    final ptsGap = (left.points - right.points).abs();

    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final palette = PitWallPalette.of(context);
        final goldColor = palette.isLight
            ? const Color(0xFFB45309)
            : AppColors.metallicGold;
        final strings = AppStrings.of(prefs.language);

        final String tapeHeadline;
        final Color tapeColor;
        if (leftScore > rightScore) {
          tapeHeadline =
              '${left.lastName.toUpperCase()} ${strings.h2hLeads} $leftScore - $rightScore';
          tapeColor = leftColor;
        } else if (rightScore > leftScore) {
          tapeHeadline =
              '${right.lastName.toUpperCase()} ${strings.h2hLeads} $rightScore - $leftScore';
          tapeColor = rightColor;
        } else {
          tapeHeadline = '${strings.h2hTied} $leftScore - $rightScore';
          tapeColor = goldColor;
        }

        return Scaffold(
          backgroundColor: palette.background,
          body: SafeArea(
            child: Column(
              children: [
                // Sticky Header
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
                                    size: 19,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    strings.h2hScreenTitle,
                                    style: GoogleFonts.rajdhani(
                                      color: palette.textPrimary,
                                      fontSize: 21,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                      height: 1.0,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _isMotoGP
                                        ? 'MotoGP • 2026 Broadcast Telemetry'
                                        : 'Formula 1 • 2026 Broadcast Telemetry',
                                    style: AppTextStyles.bodySm(
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
                                _isMotoGP ? 'MOTOGP' : 'F1',
                                style: AppTextStyles.telemetrySm(
                                  color: palette.textPrimary,
                                ).copyWith(
                                  fontSize: 10,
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
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                          child: Column(
                            children: [
                              // Quick 1-Tap Duel Presets
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    _PresetDuelChip(
                                      icon: Icons.emoji_events_rounded,
                                      label: strings.h2hTopTitleFight,
                                      accent: accentColor,
                                      onTap: _applyTop2Preset,
                                    ),
                                    const SizedBox(width: 8),
                                    _PresetDuelChip(
                                      icon: Icons.groups_rounded,
                                      label: strings.h2hTeammateBattle,
                                      accent: const Color(0xFF0284C7),
                                      onTap: _applyTeammatePreset,
                                    ),
                                    const SizedBox(width: 8),
                                    _PresetDuelChip(
                                      icon: Icons.workspace_premium_rounded,
                                      label: strings.h2hChampionsClash,
                                      accent: goldColor,
                                      onTap: _applyChampionsPreset,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 14),

                              // Broadcast TV Style Duel Cards + VS + Swap
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: _BroadcastDuelCard(
                                      competitor: left,
                                      isMotoGP: _isMotoGP,
                                      accentColor: leftColor,
                                      isLeft: true,
                                      switchLabel: strings.h2hSwitch,
                                      viewProfileLabel: strings.h2hViewProfile,
                                      onSwitch: () => _openPicker(
                                        isLeft: true,
                                        strings: strings,
                                      ),
                                      onViewProfile: () =>
                                          _openDriverProfile(left),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 36,
                                          height: 36,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                leftColor.withValues(
                                                  alpha: 0.25,
                                                ),
                                                palette.surfaceElevated,
                                                rightColor.withValues(
                                                  alpha: 0.25,
                                                ),
                                              ],
                                            ),
                                            border: Border.all(
                                              color: goldColor
                                                  .withValues(alpha: 0.7),
                                              width: 1.4,
                                            ),
                                          ),
                                          child: Text(
                                            'VS',
                                            style: GoogleFonts.rajdhani(
                                              color: goldColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Tooltip(
                                          message: 'Swap',
                                          child: Material(
                                            color: palette.surfaceElevated,
                                            shape: CircleBorder(
                                              side: BorderSide(
                                                color: palette.border,
                                              ),
                                            ),
                                            clipBehavior: Clip.antiAlias,
                                            child: InkWell(
                                              onTap: _swapCompetitors,
                                              child: SizedBox(
                                                width: 30,
                                                height: 30,
                                                child: Icon(
                                                  Icons.swap_horiz_rounded,
                                                  size: 16,
                                                  color: palette.textPrimary,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: _BroadcastDuelCard(
                                      competitor: right,
                                      isMotoGP: _isMotoGP,
                                      accentColor: rightColor,
                                      isLeft: false,
                                      switchLabel: strings.h2hSwitch,
                                      viewProfileLabel: strings.h2hViewProfile,
                                      onSwitch: () => _openPicker(
                                        isLeft: false,
                                        strings: strings,
                                      ),
                                      onViewProfile: () =>
                                          _openDriverProfile(right),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 14),

                              // Tale of the Tape Summary Strip
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: tapeColor.withValues(alpha: 0.45),
                                  ),
                                  boxShadow: palette.cardShadow,
                                  gradient: LinearGradient(
                                    colors: [
                                      leftColor.withValues(
                                        alpha: palette.isLight ? 0.08 : 0.14,
                                      ),
                                      palette.surface,
                                      rightColor.withValues(
                                        alpha: palette.isLight ? 0.08 : 0.14,
                                      ),
                                    ],
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            strings.h2hTaleOfTheTape,
                                            style: AppTextStyles.telemetrySm(
                                              color: palette.textSecondary,
                                            ).copyWith(
                                              fontSize: 8.8,
                                              letterSpacing: 0.8,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            tapeHeadline,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.rajdhani(
                                              color: palette.textPrimary,
                                              fontSize: 17,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.4,
                                              height: 1.1,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.surfaceLow,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                        border: Border.all(
                                          color:
                                              goldColor.withValues(alpha: 0.5),
                                        ),
                                      ),
                                      child: Text(
                                        'GAP: +$ptsGap PTS',
                                        style: AppTextStyles.telemetrySm(
                                          color: goldColor,
                                        ).copyWith(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 14),

                              // Animated Broadcast Stat Comparison Card
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: palette.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: palette.border),
                                  boxShadow: palette.cardShadow,
                                ),
                                child: Column(
                                  children: [
                                    _AnimatedStatComparisonBar(
                                      label: strings.h2hChampionshipPos,
                                      leftValue: left.championshipPos.toDouble(),
                                      rightValue:
                                          right.championshipPos.toDouble(),
                                      leftDisplay: 'P${left.championshipPos}',
                                      rightDisplay: 'P${right.championshipPos}',
                                      leftColor: leftColor,
                                      rightColor: rightColor,
                                      lowerIsBetter: true,
                                    ),
                                    const SizedBox(height: 15),
                                    _AnimatedStatComparisonBar(
                                      label: 'POINTS (2026)',
                                      leftValue: left.points.toDouble(),
                                      rightValue: right.points.toDouble(),
                                      leftDisplay: '${left.points}',
                                      rightDisplay: '${right.points}',
                                      leftColor: leftColor,
                                      rightColor: rightColor,
                                    ),
                                    const SizedBox(height: 15),
                                    _AnimatedStatComparisonBar(
                                      label: 'WINS (2026)',
                                      leftValue: left.wins.toDouble(),
                                      rightValue: right.wins.toDouble(),
                                      leftDisplay: '${left.wins}',
                                      rightDisplay: '${right.wins}',
                                      leftColor: leftColor,
                                      rightColor: rightColor,
                                    ),
                                    const SizedBox(height: 15),
                                    _AnimatedStatComparisonBar(
                                      label: 'PODIUMS (2026)',
                                      leftValue: left.podiums.toDouble(),
                                      rightValue: right.podiums.toDouble(),
                                      leftDisplay: '${left.podiums}',
                                      rightDisplay: '${right.podiums}',
                                      leftColor: leftColor,
                                      rightColor: rightColor,
                                    ),
                                    const SizedBox(height: 15),
                                    _AnimatedStatComparisonBar(
                                      label: strings.h2hAvgPtsPerRace,
                                      leftValue: leftAvg,
                                      rightValue: rightAvg,
                                      leftDisplay: leftAvg.toStringAsFixed(1),
                                      rightDisplay: rightAvg.toStringAsFixed(1),
                                      leftColor: leftColor,
                                      rightColor: rightColor,
                                    ),
                                    const SizedBox(height: 15),
                                    _AnimatedStatComparisonBar(
                                      label:
                                          strings.h2hWorldTitles.toUpperCase(),
                                      leftValue: left.worldTitles.toDouble(),
                                      rightValue: right.worldTitles.toDouble(),
                                      leftDisplay: '${left.worldTitles}',
                                      rightDisplay: '${right.worldTitles}',
                                      leftColor: leftColor,
                                      rightColor: rightColor,
                                    ),
                                    const SizedBox(height: 18),
                                    Divider(
                                      color: palette.border,
                                      height: 1,
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      strings.h2hTeamLabel.toUpperCase(),
                                      style: AppTextStyles.telemetrySm(
                                        color: palette.textSecondary,
                                      ).copyWith(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.7,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              TeamLogoBadge(
                                                teamName: left.team,
                                                isMotoGP: _isMotoGP,
                                                size: 28,
                                                borderRadius: 7,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  left.team,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: AppTextStyles.bodySm(
                                                    color: palette.textPrimary,
                                                  ).copyWith(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  right.team,
                                                  maxLines: 2,
                                                  textAlign: TextAlign.right,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: AppTextStyles.bodySm(
                                                    color: palette.textPrimary,
                                                  ).copyWith(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              TeamLogoBadge(
                                                teamName: right.team,
                                                isMotoGP: _isMotoGP,
                                                size: 28,
                                                borderRadius: 7,
                                              ),
                                            ],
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
}

class _PresetDuelChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  const _PresetDuelChip({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: accent.withValues(alpha: 0.45)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: accent),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.labelSm(
                  color: palette.textPrimary,
                  fontWeight: FontWeight.w600,
                ).copyWith(fontSize: 10.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BroadcastDuelCard extends StatelessWidget {
  final _H2hCompetitor competitor;
  final bool isMotoGP;
  final Color accentColor;
  final bool isLeft;
  final String switchLabel;
  final String viewProfileLabel;
  final VoidCallback onSwitch;
  final VoidCallback onViewProfile;

  const _BroadcastDuelCard({
    required this.competitor,
    required this.isMotoGP,
    required this.accentColor,
    required this.isLeft,
    required this.switchLabel,
    required this.viewProfileLabel,
    required this.onSwitch,
    required this.onViewProfile,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final team = TeamCatalog.findTeam(competitor.team, isMotoGP: isMotoGP);

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.52),
          width: 1.2,
        ),
        boxShadow: palette.cardShadow,
        gradient: LinearGradient(
          begin: isLeft ? Alignment.topLeft : Alignment.topRight,
          end: Alignment.bottomCenter,
          colors: [
            accentColor.withValues(alpha: palette.isLight ? 0.14 : 0.24),
            palette.surface,
            palette.surfaceLow,
          ],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          children: [
            // Large Faded Racing Number Watermark in Corner
            Positioned(
              top: -8,
              right: isLeft ? 6 : null,
              left: isLeft ? null : 6,
              child: IgnorePointer(
                child: Text(
                  competitor.number,
                  style: GoogleFonts.rajdhani(
                    color: accentColor.withValues(alpha: 0.14),
                    fontSize: 64,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.italic,
                    height: 1.0,
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 11),
              child: Column(
                children: [
                  // Portrait with team glow (tappable -> DriverDetailScreen)
                  GestureDetector(
                    onTap: onViewProfile,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.surface,
                            border: Border.all(color: accentColor, width: 2.2),
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withValues(
                                  alpha: palette.isLight ? 0.25 : 0.42,
                                ),
                                blurRadius: 16,
                                spreadRadius: 0.5,
                              ),
                            ],
                          ),
                          child: DriverPortrait(
                            name: competitor.name,
                            code: competitor.code,
                            number: competitor.number,
                            wikiTitle: competitor.wikiTitle,
                            isF1: !isMotoGP,
                            accentColor: accentColor,
                            size: 66,
                          ),
                        ),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: TeamLogoBadge(
                            teamName: competitor.team,
                            isMotoGP: isMotoGP,
                            size: 22,
                            borderRadius: 7,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 9),

                  Text(
                    competitor.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.titleSm(
                      color: palette.textPrimary,
                    ).copyWith(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 4),

                  // Country Flag + #Number + Team Code
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (competitor.countryCode.isNotEmpty) ...[
                        CountryFlag(
                          countryOrQuery: competitor.countryCode,
                          width: 16,
                          height: 11,
                          borderRadius: 2,
                        ),
                        const SizedBox(width: 5),
                      ],
                      Flexible(
                        child: Text(
                          '#${competitor.number} • ${team?.code ?? competitor.code}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.telemetrySm(
                            color: palette.textSecondary,
                          ).copyWith(fontSize: 9.8, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 9),

                  // Switch + View Profile Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: InkWell(
                          onTap: onSwitch,
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: palette.surfaceLow,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: accentColor.withValues(alpha: 0.55),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    switchLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.labelSm(
                                      color: palette.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ).copyWith(fontSize: 9.5),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 13,
                                  color: accentColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  GestureDetector(
                    onTap: onViewProfile,
                    child: Text(
                      '$viewProfileLabel →',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.telemetrySm(
                        color: accentColor,
                      ).copyWith(fontSize: 9.2, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bar perbandingan 2 sisi dengan animasi halus (`TweenAnimationBuilder`),
/// highlight pemenang, dan fix bersih untuk nilai `0` (tidak ada potongan warna di sisi 0).
class _AnimatedStatComparisonBar extends StatelessWidget {
  final String label;
  final double leftValue;
  final double rightValue;
  final String leftDisplay;
  final String rightDisplay;
  final Color leftColor;
  final Color rightColor;
  final bool lowerIsBetter;

  const _AnimatedStatComparisonBar({
    required this.label,
    required this.leftValue,
    required this.rightValue,
    required this.leftDisplay,
    required this.rightDisplay,
    required this.leftColor,
    required this.rightColor,
    this.lowerIsBetter = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final bool leftWins;
    final bool rightWins;
    if (leftValue == rightValue) {
      leftWins = false;
      rightWins = false;
    } else if (lowerIsBetter) {
      leftWins = leftValue < rightValue;
      rightWins = rightValue < leftValue;
    } else {
      leftWins = leftValue > rightValue;
      rightWins = rightValue > leftValue;
    }

    // Hitung rasio bar masing-masing sisi (0.0 .. 1.0)
    // Jika nilai == 0 (untuk metrik normal), sisi tersebut WAJIB 0.0 (kosong/gelap bersih)
    final double targetLeftRatio;
    final double targetRightRatio;

    if (lowerIsBetter) {
      // Semakin kecil posisi (mis. P1 vs P5), semakin besar bar
      final invL = leftValue > 0 ? 1.0 / leftValue : 0.0;
      final invR = rightValue > 0 ? 1.0 / rightValue : 0.0;
      final sum = invL + invR;
      targetLeftRatio = sum == 0 ? 0.5 : (invL / sum);
      targetRightRatio = sum == 0 ? 0.5 : (invR / sum);
    } else {
      final sum = leftValue + rightValue;
      if (sum <= 0) {
        targetLeftRatio = 0.0;
        targetRightRatio = 0.0;
      } else {
        targetLeftRatio = leftValue <= 0 ? 0.0 : (leftValue / sum);
        targetRightRatio = rightValue <= 0 ? 0.0 : (rightValue / sum);
      }
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leftWins) ...[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: leftColor,
                    ),
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  leftDisplay,
                  style: GoogleFonts.rajdhani(
                    color: leftWins ? leftColor : palette.textSecondary,
                    fontSize: leftWins ? 21 : 18.5,
                    fontWeight: leftWins ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ],
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.telemetrySm(
                    color: palette.textSecondary,
                  ).copyWith(
                    fontSize: 9.8,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  rightDisplay,
                  style: GoogleFonts.rajdhani(
                    color: rightWins ? rightColor : palette.textSecondary,
                    fontSize: rightWins ? 21 : 18.5,
                    fontWeight: rightWins ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
                if (rightWins) ...[
                  const SizedBox(width: 5),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: rightColor,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: targetLeftRatio),
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          builder: (context, animLeft, _) {
            return TweenAnimationBuilder<double>(
              tween: Tween<double>(end: targetRightRatio),
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutCubic,
              builder: (context, animRight, _) {
                final leftFlex = (animLeft * 1000).round();
                final rightFlex = (animRight * 1000).round();
                final emptyFlex = (1000 - leftFlex - rightFlex).clamp(0, 1000);

                return ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 9,
                    color: palette.surfaceLow,
                    child: Row(
                      children: [
                        if (leftFlex > 0)
                          Expanded(
                            flex: leftFlex,
                            child: Container(color: leftColor),
                          ),
                        if (leftFlex > 0 && rightFlex > 0)
                          const SizedBox(width: 2),
                        if (emptyFlex > 0)
                          Expanded(
                            flex: emptyFlex,
                            child: const SizedBox.shrink(),
                          ),
                        if (rightFlex > 0)
                          Expanded(
                            flex: rightFlex,
                            child: Container(color: rightColor),
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
