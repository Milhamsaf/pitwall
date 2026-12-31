import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/motorsport_profiles.dart';
import '../../data/team_catalog.dart';
import '../../models/standing_entry.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/firestore_service.dart';
import '../../services/jolpica_f1_service.dart';
import '../../widgets/driver_portrait.dart';
import '../../widgets/series_toggle.dart';
import '../../widgets/team_logo_badge.dart';
import '../../widgets/user_avatar_badge.dart';
import 'legend_detail_screen.dart';
import 'team_detail_screen.dart';

class StandingsScreen extends StatefulWidget {
  final VoidCallback? onOpenProfile;
  final void Function(Map<String, dynamic> entry)? onOpenDetail;
  final bool showBackButton;
  final bool initialIsF1;

  const StandingsScreen({
    super.key,
    this.onOpenProfile,
    this.onOpenDetail,
    this.showBackButton = false,
    this.initialIsF1 = true,
  });

  @override
  State<StandingsScreen> createState() => _StandingsScreenState();
}

enum _StandingsTab { drivers, teams, legends }

class _StandingsScreenState extends State<StandingsScreen> {
  bool _isF1Selected = true;
  _StandingsTab _activeTab = _StandingsTab.drivers;
  late final Future<List<StandingEntry>> _f1DriversFuture;
  late final Future<List<StandingEntry>> _f1ConstructorsFuture;

  List<Map<String, dynamic>> _latestF1Drivers = const [];

  @override
  void initState() {
    super.initState();
    _isF1Selected = widget.initialIsF1;
    _f1DriversFuture = JolpicaF1Service.instance.getDriverStandings();
    _f1DriversFuture.then((list) {
      if (mounted && list.isNotEmpty) {
        setState(() {
          _latestF1Drivers = list.map((e) => e.toCardMap()).toList();
        });
      }
    });
    _f1ConstructorsFuture = JolpicaF1Service.instance.getConstructorStandings();
  }

  final _f1Drivers = const [
    {
      'pos': '01',
      'name': 'CHARLES LECLERC',
      'subtitle': 'Scuderia Ferrari HP',
      'pts': '151',
      'gap': 'LEADER',
      'stats': '3 Wins · 6 Podiums',
      'color': Color(0xFFE10600),
    },
    {
      'pos': '02',
      'name': 'LANDO NORRIS',
      'subtitle': 'McLaren Formula 1 Team',
      'pts': '138',
      'gap': '-13 PTS',
      'stats': '2 Wins · 5 Podiums',
      'color': Color(0xFFFF8000),
    },
    {
      'pos': '03',
      'name': 'MAX VERSTAPPEN',
      'subtitle': 'Oracle Red Bull Racing',
      'pts': '124',
      'gap': '-27 PTS',
      'stats': '2 Wins · 4 Podiums',
      'color': Color(0xFF3671C6),
    },
    {
      'pos': '04',
      'name': 'OSCAR PIASTRI',
      'subtitle': 'McLaren Formula 1 Team',
      'pts': '109',
      'gap': '-42 PTS',
      'stats': '1 Win · 4 Podiums',
      'color': Color(0xFFFF8000),
    },
  ];

  final _f1Teams = const [
    {
      'pos': '01',
      'name': 'SCUDERIA FERRARI HP',
      'subtitle': 'Leclerc · Hamilton',
      'pts': '258',
      'gap': 'LEADER',
      'stats': '4 Wins · 9 Podiums',
      'color': Color(0xFFE10600),
    },
    {
      'pos': '02',
      'name': 'MCLAREN F1 TEAM',
      'subtitle': 'Norris · Piastri',
      'pts': '247',
      'gap': '-11 PTS',
      'stats': '3 Wins · 9 Podiums',
      'color': Color(0xFFFF8000),
    },
    {
      'pos': '03',
      'name': 'RED BULL RACING',
      'subtitle': 'Verstappen · Tsunoda',
      'pts': '186',
      'gap': '-72 PTS',
      'stats': '2 Wins · 5 Podiums',
      'color': Color(0xFF3671C6),
    },
  ];

  /// Klasemen akhir resmi MotoGP 2026 (22 Riders).
  final _motoRiders = const [
    {
      'pos': '01',
      'code': 'MAR',
      'name': 'MARC MÁRQUEZ',
      'subtitle': 'Ducati Lenovo Team',
      'pts': '459',
      'gap': 'LEADER',
      'stats': '2026 Champion · 9 Wins · 15 Podiums',
      'wins': 9,
      'podiums': 15,
      'color': Color(0xFFCC0000),
    },
    {
      'pos': '02',
      'code': 'BEZ',
      'name': 'MARCO BEZZECCHI',
      'subtitle': 'Aprilia Racing',
      'pts': '419',
      'gap': '-40 PTS',
      'stats': '5 Wins · 13 Podiums',
      'wins': 5,
      'podiums': 13,
      'color': Color(0xFF9CA3AF),
    },
    {
      'pos': '03',
      'code': 'MRT',
      'name': 'JORGE MARTÍN',
      'subtitle': 'Aprilia Racing',
      'pts': '416',
      'gap': '-43 PTS',
      'stats': '4 Wins · 14 Podiums',
      'wins': 4,
      'podiums': 14,
      'color': Color(0xFF9CA3AF),
    },
    {
      'pos': '04',
      'code': 'ACO',
      'name': 'PEDRO ACOSTA',
      'subtitle': 'Red Bull KTM Factory Racing',
      'pts': '334',
      'gap': '-125 PTS',
      'stats': '2 Wins · 9 Podiums',
      'wins': 2,
      'podiums': 9,
      'color': Color(0xFFFF6600),
    },
    {
      'pos': '05',
      'code': 'OGU',
      'name': 'AI OGURA',
      'subtitle': 'Trackhouse MotoGP Team',
      'pts': '325',
      'gap': '-134 PTS',
      'stats': '1 Win · 8 Podiums',
      'wins': 1,
      'podiums': 8,
      'color': Color(0xFF2563EB),
    },
    {
      'pos': '06',
      'code': 'DIG',
      'name': 'FABIO DI GIANNANTONIO',
      'subtitle': 'Pertamina Enduro VR46',
      'pts': '310',
      'gap': '-149 PTS',
      'stats': '1 Win · 7 Podiums',
      'wins': 1,
      'podiums': 7,
      'color': Color(0xFFCCFF00),
    },
    {
      'pos': '07',
      'code': 'FER',
      'name': 'RAÚL FERNÁNDEZ',
      'subtitle': 'Trackhouse MotoGP Team',
      'pts': '308',
      'gap': '-151 PTS',
      'stats': '0 Wins · 6 Podiums',
      'wins': 0,
      'podiums': 6,
      'color': Color(0xFF2563EB),
    },
    {
      'pos': '08',
      'code': 'AM73',
      'name': 'ÁLEX MÁRQUEZ',
      'subtitle': 'Gresini Racing MotoGP',
      'pts': '208',
      'gap': '-251 PTS',
      'stats': '0 Wins · 3 Podiums',
      'wins': 0,
      'podiums': 3,
      'color': Color(0xFF56B4E9),
    },
    {
      'pos': '09',
      'code': 'BAG',
      'name': 'FRANCESCO BAGNAIA',
      'subtitle': 'Ducati Lenovo Team',
      'pts': '173',
      'gap': '-286 PTS',
      'stats': '0 Wins · 2 Podiums',
      'wins': 0,
      'podiums': 2,
      'color': Color(0xFFCC0000),
    },
    {
      'pos': '10',
      'code': 'BAS',
      'name': 'ENEA BASTIANINI',
      'subtitle': 'Red Bull KTM Tech3',
      'pts': '167',
      'gap': '-292 PTS',
      'stats': '0 Wins · 2 Podiums',
      'wins': 0,
      'podiums': 2,
      'color': Color(0xFFFF8C42),
    },
    {
      'pos': '11',
      'code': 'ALD',
      'name': 'FERMÍN ALDEGUER',
      'subtitle': 'Gresini Racing MotoGP',
      'pts': '148',
      'gap': '-311 PTS',
      'stats': '0 Wins · 1 Podium',
      'wins': 0,
      'podiums': 1,
      'color': Color(0xFF56B4E9),
    },
    {
      'pos': '12',
      'code': 'BIN',
      'name': 'BRAD BINDER',
      'subtitle': 'Red Bull KTM Factory Racing',
      'pts': '129',
      'gap': '-330 PTS',
      'stats': '0 Wins · 1 Podium',
      'wins': 0,
      'podiums': 1,
      'color': Color(0xFFFF6600),
    },
    {
      'pos': '13',
      'code': 'MRN',
      'name': 'LUCA MARINI',
      'subtitle': 'Honda HRC Castrol',
      'pts': '125',
      'gap': '-334 PTS',
      'stats': '0 Wins · 1 Podium',
      'wins': 0,
      'podiums': 1,
      'color': Color(0xFFE10600),
    },
    {
      'pos': '14',
      'code': 'QUA',
      'name': 'FABIO QUARTARARO',
      'subtitle': 'Monster Energy Yamaha MotoGP',
      'pts': '87',
      'gap': '-372 PTS',
      'stats': '0 Wins · 0 Podiums',
      'wins': 0,
      'podiums': 0,
      'color': Color(0xFF1D63FF),
    },
    {
      'pos': '15',
      'code': 'MOR',
      'name': 'DIOGO MOREIRA',
      'subtitle': 'LCR Honda',
      'pts': '82',
      'gap': '-377 PTS',
      'stats': '2026 Rookie of the Year',
      'wins': 0,
      'podiums': 0,
      'color': Color(0xFF10B981),
    },
    {
      'pos': '16',
      'code': 'FMO',
      'name': 'FRANCO MORBIDELLI',
      'subtitle': 'Pertamina Enduro VR46',
      'pts': '78',
      'gap': '-381 PTS',
      'stats': '0 Wins · 0 Podiums',
      'wins': 0,
      'podiums': 0,
      'color': Color(0xFFCCFF00),
    },
    {
      'pos': '17',
      'code': 'ZAR',
      'name': 'JOHANN ZARCO',
      'subtitle': 'LCR Honda',
      'pts': '74',
      'gap': '-385 PTS',
      'stats': '0 Wins · 0 Podiums',
      'wins': 0,
      'podiums': 0,
      'color': Color(0xFF10B981),
    },
    {
      'pos': '18',
      'code': 'MIR',
      'name': 'JOAN MIR',
      'subtitle': 'Honda HRC Castrol',
      'pts': '68',
      'gap': '-391 PTS',
      'stats': '0 Wins · 0 Podiums',
      'wins': 0,
      'podiums': 0,
      'color': Color(0xFFE10600),
    },
    {
      'pos': '19',
      'code': 'MIL',
      'name': 'JACK MILLER',
      'subtitle': 'Prima Pramac Yamaha',
      'pts': '64',
      'gap': '-395 PTS',
      'stats': '0 Wins · 0 Podiums',
      'wins': 0,
      'podiums': 0,
      'color': Color(0xFF7C3AED),
    },
    {
      'pos': '20',
      'code': 'RIN',
      'name': 'ÁLEX RINS',
      'subtitle': 'Monster Energy Yamaha MotoGP',
      'pts': '58',
      'gap': '-401 PTS',
      'stats': '0 Wins · 0 Podiums',
      'wins': 0,
      'podiums': 0,
      'color': Color(0xFF1D63FF),
    },
    {
      'pos': '21',
      'code': 'RAZ',
      'name': 'TOPRAK RAZGATLIOĞLU',
      'subtitle': 'Prima Pramac Yamaha',
      'pts': '54',
      'gap': '-405 PTS',
      'stats': '2026 Rookie · 0 Wins',
      'wins': 0,
      'podiums': 0,
      'color': Color(0xFF7C3AED),
    },
    {
      'pos': '22',
      'code': 'VIN',
      'name': 'MAVERICK VIÑALES',
      'subtitle': 'Red Bull KTM Tech3',
      'pts': '51',
      'gap': '-408 PTS',
      'stats': '0 Wins · 0 Podiums',
      'wins': 0,
      'podiums': 0,
      'color': Color(0xFFFF8C42),
    },
  ];

  /// Klasemen akhir resmi Tim MotoGP 2026 (11 Teams).
  final _motoTeams = const [
    {
      'pos': '01',
      'name': 'APRILIA RACING',
      'subtitle': 'Bezzecchi · Martín',
      'pts': '835',
      'gap': 'LEADER',
      'stats': '2026 Teams Champion · 9 Wins',
      'color': Color(0xFF9CA3AF),
    },
    {
      'pos': '02',
      'name': 'TRACKHOUSE MOTOGP TEAM',
      'subtitle': 'Ogura · R. Fernández',
      'pts': '633',
      'gap': '-202 PTS',
      'stats': '1 Win · 14 Podiums',
      'color': Color(0xFF2563EB),
    },
    {
      'pos': '03',
      'name': 'DUCATI LENOVO TEAM',
      'subtitle': 'M. Márquez · Bagnaia',
      'pts': '632',
      'gap': '-203 PTS',
      'stats': '9 Wins · 17 Podiums',
      'color': Color(0xFFCC0000),
    },
    {
      'pos': '04',
      'name': 'RED BULL KTM FACTORY RACING',
      'subtitle': 'Acosta · Binder',
      'pts': '463',
      'gap': '-372 PTS',
      'stats': '2 Wins · 10 Podiums',
      'color': Color(0xFFFF6600),
    },
    {
      'pos': '05',
      'name': 'PERTAMINA ENDURO VR46',
      'subtitle': 'Di Giannantonio · Morbidelli',
      'pts': '388',
      'gap': '-447 PTS',
      'stats': '1 Win · 7 Podiums',
      'color': Color(0xFFCCFF00),
    },
    {
      'pos': '06',
      'name': 'GRESINI RACING MOTOGP',
      'subtitle': 'Á. Márquez · Aldeguer',
      'pts': '356',
      'gap': '-479 PTS',
      'stats': '0 Wins · 4 Podiums',
      'color': Color(0xFF56B4E9),
    },
    {
      'pos': '07',
      'name': 'RED BULL KTM TECH3',
      'subtitle': 'Bastianini · Viñales',
      'pts': '218',
      'gap': '-617 PTS',
      'stats': '0 Wins · 2 Podiums',
      'color': Color(0xFFFF8C42),
    },
    {
      'pos': '08',
      'name': 'HONDA HRC CASTROL',
      'subtitle': 'Marini · Mir',
      'pts': '193',
      'gap': '-642 PTS',
      'stats': '0 Wins · 1 Podium',
      'color': Color(0xFFE10600),
    },
    {
      'pos': '09',
      'name': 'LCR HONDA',
      'subtitle': 'Moreira · Zarco',
      'pts': '156',
      'gap': '-679 PTS',
      'stats': 'Rookie of the Year Team',
      'color': Color(0xFF10B981),
    },
    {
      'pos': '10',
      'name': 'MONSTER ENERGY YAMAHA MOTOGP',
      'subtitle': 'Quartararo · Rins',
      'pts': '145',
      'gap': '-690 PTS',
      'stats': '0 Wins · 0 Podiums',
      'color': Color(0xFF1D63FF),
    },
    {
      'pos': '11',
      'name': 'PRIMA PRAMAC YAMAHA',
      'subtitle': 'Miller · Razgatlıoğlu',
      'pts': '118',
      'gap': '-717 PTS',
      'stats': '0 Wins · 0 Podiums',
      'color': Color(0xFF7C3AED),
    },
  ];

  List<Map<String, dynamic>> _currentSeriesDrivers() {
    if (_isF1Selected) {
      return _latestF1Drivers.isNotEmpty ? _latestF1Drivers : _f1Drivers;
    }
    return _motoRiders;
  }

  void _openDriverByChip({
    required String chipName,
    required String teamName,
    required Color teamColor,
  }) {
    final driversPool = _currentSeriesDrivers();
    final normChip = chipName.trim().toLowerCase();
    final isMoto = !_isF1Selected;

    // Cari kecocokan nama di daftar klasemen seri aktif terlebih dahulu
    Map<String, dynamic>? matched;
    for (final d in driversPool) {
      final dName = ((d['name'] as String?) ?? '').trim().toLowerCase();
      if (dName == normChip || dName.contains(normChip)) {
        matched = d;
        break;
      }
      final chipLast = normChip.split(' ').last;
      if (chipLast.length >= 4 && dName.contains(chipLast)) {
        matched = d;
        break;
      }
    }

    if (matched != null) {
      widget.onOpenDetail?.call({
        ...matched,
        'isMotoGP': isMoto,
        'series': isMoto ? 'motogp' : 'f1',
      });
      return;
    }

    // Fallback ke katalog profil pembalap
    final profile = MotorsportProfiles.findDriver(chipName);
    widget.onOpenDetail?.call({
      'pos': '—',
      'code': profile?.code ?? '',
      'name': (profile?.name ?? chipName).toUpperCase(),
      'subtitle': teamName,
      'pts': '0',
      'gap': '—',
      'wins': 0,
      'podiums': 0,
      'color': teamColor,
      'isMotoGP': isMoto,
      'series': isMoto ? 'motogp' : 'f1',
    });
  }

  void _openTeamDetail(Map<String, dynamic> teamItem) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TeamDetailScreen(
          entry: teamItem,
          isMotoGP: !_isF1Selected,
          allDrivers: _currentSeriesDrivers(),
        ),
      ),
    );
  }

  double _parsePtsNumber(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0;
  }

  int _extractWins(Map<String, dynamic> item) {
    if (item['wins'] is int) return item['wins'] as int;
    final stats = (item['stats'] as String?) ?? '';
    final m = RegExp(r'(\d+)\s*Win', caseSensitive: false).firstMatch(stats);
    return m != null ? (int.tryParse(m.group(1)!) ?? 0) : 0;
  }

  Widget _buildStandingsList(List<Map<String, dynamic>> items) {
    final isTeamTab = _activeTab == _StandingsTab.teams;
    final isMoto = !_isF1Selected;
    final leaderPts =
        items.isNotEmpty ? _parsePtsNumber(items.first['pts'] as String) : 1.0;

    // Hitung Title Gap & Most Wins untuk Season Highlights Strip
    final titleGap = items.length >= 2
        ? '+${(_parsePtsNumber(items[0]['pts'] as String) - _parsePtsNumber(items[1]['pts'] as String)).round()} PTS'
        : '—';
    Map<String, dynamic>? topWinner;
    var maxWins = -1;
    for (final it in items) {
      final w = _extractWins(it);
      if (w > maxWins) {
        maxWins = w;
        topWinner = it;
      }
    }
    final mostWinsLabel = topWinner != null && maxWins > 0
        ? '${((topWinner['code'] as String?)?.isNotEmpty == true ? topWinner['code'] : (topWinner['name'] as String).split(' ').first)} ($maxWins)'
        : '—';
    final progressLabel = _isF1Selected ? '24/24 R' : '22/22 R';

    final hasPodium = items.length >= 3;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        if (hasPodium) ...[
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.maxContentWidth,
              ),
              child: _PodiumShowcase(
                p1: items[0],
                p2: items[1],
                p3: items[2],
                isTeamTab: isTeamTab,
                isMotoGP: isMoto,
                onTapEntry: (entry) {
                  if (isTeamTab) {
                    _openTeamDetail(entry);
                  } else {
                    widget.onOpenDetail?.call({
                      ...entry,
                      'isMotoGP': isMoto,
                      'series': _isF1Selected ? 'f1' : 'motogp',
                    });
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.maxContentWidth,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _HighlightMiniCard(
                      label: 'TITLE GAP',
                      value: titleGap,
                      accent: AppColors.metallicGold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _HighlightMiniCard(
                      label: 'MOST WINS',
                      value: mostWinsLabel,
                      accent: _isF1Selected
                          ? AppColors.f1Red
                          : AppColors.motoGpOrange,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _HighlightMiniCard(
                      label: 'SEASON',
                      value: progressLabel,
                      accent: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        ...List.generate(items.length, (index) {
          final item = items[index];
          final itemName = item['name'] as String;
          final itemSubtitle = item['subtitle'] as String;
          final itemColor = item['color'] as Color;
          final itemPts = _parsePtsNumber(item['pts'] as String);
          final progressRatio =
              leaderPts > 0 ? (itemPts / leaderPts).clamp(0.04, 1.0) : 0.0;
          final teamInfo = isTeamTab
              ? TeamCatalog.findTeam(itemName, isMotoGP: isMoto)
              : null;
          final driverChips = isTeamTab
              ? (teamInfo?.riders2026 ??
                  itemSubtitle
                      .split('·')
                      .map((s) => s.trim())
                      .where((s) => s.isNotEmpty)
                      .toList())
              : const <String>[];

          return Padding(
            padding: EdgeInsets.only(bottom: index == items.length - 1 ? 0 : 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.maxContentWidth,
                ),
                child: _StandingCard(
                  pos: item['pos'] as String,
                  name: itemName,
                  subtitle: itemSubtitle,
                  pts: item['pts'] as String,
                  gap: item['gap'] as String,
                  stats: item['stats'] as String,
                  stripeColor: itemColor,
                  isLeader: index == 0,
                  isTeamCard: isTeamTab,
                  isMotoGP: isMoto,
                  pointsRatio: progressRatio,
                  driverChips: driverChips,
                  onDriverChipTap: (chipName) => _openDriverByChip(
                    chipName: chipName,
                    teamName: itemName,
                    teamColor: itemColor,
                  ),
                  onDetailTap: () {
                    if (isTeamTab) {
                      _openTeamDetail(item);
                    } else {
                      widget.onOpenDetail?.call({
                        ...item,
                        'isMotoGP': isMoto,
                        'series': _isF1Selected ? 'f1' : 'motogp',
                      });
                    }
                  },
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildFirestoreStandingsFallback(
    String seriesKey,
    String categoryKey,
    List<Map<String, dynamic>> fallbackItems,
  ) {
    if (!FirebaseBootstrap.isInitialized) {
      return _buildStandingsList(fallbackItems);
    }
    return StreamBuilder<List<StandingEntry>>(
      stream: FirestoreService.instance.watchStandings(
        series: seriesKey,
        category: categoryKey,
      ),
      builder: (context, snapshot) {
        if (kDebugMode && snapshot.hasError) {
          debugPrint(
            '[StandingsScreen] Firestore error ($seriesKey/$categoryKey): ${snapshot.error}',
          );
        }
        final remote = snapshot.data;
        // Cegah koleksi Firestore lama (seed 2025 yang hanya berisi 3 dokumen)
        // menimpa klasemen resmi akhir musim 2026 lengkap (22 riders / 11 teams).
        final minFullCount = categoryKey == 'drivers' ? 15 : 10;
        final isComplete2026Remote = remote != null &&
            remote.length >= minFullCount &&
            (seriesKey != 'motogp' || remote.first.pts == '459' || remote.first.pts == '835');
        final items = isComplete2026Remote
            ? remote.map((e) => e.toCardMap()).toList()
            : fallbackItems;
        return _buildStandingsList(items);
      },
    );
  }

  Widget _buildLegendsList(String seriesKey) {
    final legends = MotorsportProfiles.legendsForSeries(seriesKey);
    final titleSuffix = seriesKey == 'f1' ? 'WDC' : 'WC';

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: legends.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final legend = legends[index];
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.maxContentWidth,
            ),
            child: _LegendCard(
              legend: legend,
              titleSuffix: titleSuffix,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => LegendDetailScreen(legend: legend),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final activeAccent =
        _isF1Selected ? AppColors.f1Red : AppColors.motoGpOrange;
    final isDriversTab = _activeTab == _StandingsTab.drivers;
    final fallbackItems = _isF1Selected
        ? (isDriversTab ? _f1Drivers : _f1Teams)
        : (isDriversTab ? _motoRiders : _motoTeams);
    final seriesKey = _isF1Selected ? 'f1' : 'motogp';
    final categoryKey = isDriversTab ? 'drivers' : 'teams';

    final content = SafeArea(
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          if (widget.showBackButton) ...[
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
                            const SizedBox(width: 10),
                          ],
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'STANDINGS',
                                style: GoogleFonts.rajdhani(
                                  color: palette.textPrimary,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                  height: 1.0,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    '2026 Season',
                                    style: AppTextStyles.bodySm(
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withValues(
                                        alpha: 0.15,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: AppColors.success.withValues(
                                          alpha: 0.4,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: AppColors.success,
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          'LIVE',
                                          style: AppTextStyles.labelSm(
                                            color: AppColors.success,
                                            fontWeight: FontWeight.w600,
                                          ).copyWith(fontSize: 10),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                      UserAvatarBadge(
                        size: 36,
                        borderColor: activeAccent,
                        onTap: widget.onOpenProfile,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 2 & 3. Controls (Series Toggle + Drivers/Teams Pill Tabs)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  children: [
                    SeriesToggle(
                      isF1Selected: _isF1Selected,
                      onChanged: (val) => setState(() => _isF1Selected = val),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _SubTabButton(
                              label: _isF1Selected ? 'Drivers' : 'Riders',
                              isActive: _activeTab == _StandingsTab.drivers,
                              onTap: () => setState(
                                () => _activeTab = _StandingsTab.drivers,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: _SubTabButton(
                              label: 'Teams',
                              isActive: _activeTab == _StandingsTab.teams,
                              onTap: () => setState(
                                () => _activeTab = _StandingsTab.teams,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: _SubTabButton(
                              label: 'Legends',
                              isActive: _activeTab == _StandingsTab.legends,
                              onTap: () => setState(
                                () => _activeTab = _StandingsTab.legends,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 4. Standings Cards List (Legends OR Jolpica F1 -> Firestore -> Dummy)
          Expanded(
            child: _activeTab == _StandingsTab.legends
                ? _buildLegendsList(seriesKey)
                : (_isF1Selected
                    ? FutureBuilder<List<StandingEntry>>(
                        future: isDriversTab
                            ? _f1DriversFuture
                            : _f1ConstructorsFuture,
                        builder: (context, snapshot) {
                          final jolpica = snapshot.data;
                          if (jolpica != null && jolpica.isNotEmpty) {
                            return _buildStandingsList(
                              jolpica.map((e) => e.toCardMap()).toList(),
                            );
                          }
                          return _buildFirestoreStandingsFallback(
                            seriesKey,
                            categoryKey,
                            fallbackItems,
                          );
                        },
                      )
                    : _buildFirestoreStandingsFallback(
                        seriesKey,
                        categoryKey,
                        fallbackItems,
                      )),
          ),
        ],
      ),
    );

    if (widget.showBackButton) {
      return Scaffold(
        backgroundColor: palette.background,
        body: content,
      );
    }
    return content;
  }
}

class _SubTabButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _SubTabButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: isActive ? palette.textPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.labelMd(
            color: isActive ? palette.background : palette.textSecondary,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _StandingCard extends StatelessWidget {
  final String pos;
  final String name;
  final String subtitle;
  final String pts;
  final String gap;
  final String stats;
  final Color stripeColor;
  final bool isLeader;
  final bool isTeamCard;
  final bool isMotoGP;
  final double pointsRatio;
  final List<String> driverChips;
  final ValueChanged<String>? onDriverChipTap;
  final VoidCallback? onDetailTap;

  const _StandingCard({
    required this.pos,
    required this.name,
    required this.subtitle,
    required this.pts,
    required this.gap,
    required this.stats,
    required this.stripeColor,
    required this.isLeader,
    this.isTeamCard = false,
    this.isMotoGP = false,
    this.pointsRatio = 1.0,
    this.driverChips = const [],
    this.onDriverChipTap,
    this.onDetailTap,
  });

  String _shortChipLabel(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length <= 1) return fullName;
    if (parts.last.toLowerCase() == 'márquez' ||
        parts.last.toLowerCase() == 'marquez' ||
        parts.last.toLowerCase() == 'fernández' ||
        parts.last.toLowerCase() == 'fernandez') {
      return '${parts.first[0]}. ${parts.last}';
    }
    return parts.last;
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Material(
      color: palette.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: palette.border),
      ),
      child: InkWell(
        onTap: onDetailTap,
        child: Stack(
        children: [
          // Left vertical team color indicator
          Positioned(
            top: 12,
            bottom: 12,
            left: 0,
            child: Container(
              width: 3.5,
              decoration: BoxDecoration(
                color: stripeColor,
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(4),
                ),
              ),
            ),
          ),
          // Slanted team-color stripe on the right (Stitch -skew-x-12 style)
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            width: 82,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SlantedStripePainter(color: stripeColor),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 26, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 38,
                      child: Text(
                        pos,
                        style: GoogleFonts.rajdhani(
                          color: isLeader
                              ? AppColors.metallicGold
                              : palette.textSecondary,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          height: 1.0,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (isTeamCard) ...[
                      TeamLogoBadge(
                        teamName: name,
                        isMotoGP: isMotoGP,
                        fallbackColor: stripeColor,
                        size: 40,
                        borderRadius: 10,
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.rajdhani(
                              color: palette.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 5),
                          if (isTeamCard && driverChips.isNotEmpty)
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: driverChips.map((chipName) {
                                return Material(
                                  color: palette.surfaceElevated,
                                  clipBehavior: Clip.antiAlias,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(999),
                                    side: BorderSide(
                                      color: stripeColor.withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: InkWell(
                                    onTap: () => onDriverChipTap?.call(chipName),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            _shortChipLabel(chipName),
                                            style: AppTextStyles.labelSm(
                                              color: palette.textPrimary,
                                              fontWeight: FontWeight.w600,
                                            ).copyWith(fontSize: 10.5),
                                          ),
                                          const SizedBox(width: 3),
                                          Icon(
                                            Icons.north_east_rounded,
                                            size: 11,
                                            color: palette.linkAccent,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            )
                          else if (isTeamCard)
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySm(
                                color: palette.textSecondary,
                              ),
                            )
                          else
                            Row(
                              children: [
                                TeamLogoBadge(
                                  teamName: subtitle,
                                  isMotoGP: isMotoGP,
                                  fallbackColor: stripeColor,
                                  size: 18,
                                  borderRadius: 5,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodySm(
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          pts,
                          style: GoogleFonts.rajdhani(
                            color: palette.textPrimary,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'PTS',
                          style: AppTextStyles.labelSm(
                            color: palette.textSecondary,
                            fontWeight: FontWeight.w600,
                          ).copyWith(fontSize: 10),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          gap,
                          style: AppTextStyles.telemetrySm(
                            color: isLeader
                                ? AppColors.success
                                : palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Mini Points Progress Bar relative to P1
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: pointsRatio,
                    minHeight: 4,
                    backgroundColor: palette.surfaceLow,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isLeader
                          ? AppColors.metallicGold
                          : stripeColor.withValues(alpha: 0.85),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isLeader
                              ? AppColors.metallicGold.withValues(alpha: 0.15)
                              : palette.surfaceElevated,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: isLeader
                                ? AppColors.metallicGold.withValues(alpha: 0.4)
                                : palette.border,
                          ),
                        ),
                        child: Text(
                          stats,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSm(
                            color: isLeader
                                ? AppColors.metallicGold
                                : palette.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: palette.surfaceElevated,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                        side: BorderSide(color: palette.border),
                      ),
                      child: InkWell(
                        onTap: onDetailTap,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Text(
                            'View Detail >>>',
                            style: AppTextStyles.labelSm(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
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
    );
  }
}

class _PodiumShowcase extends StatelessWidget {
  final Map<String, dynamic> p1;
  final Map<String, dynamic> p2;
  final Map<String, dynamic> p3;
  final bool isTeamTab;
  final bool isMotoGP;
  final ValueChanged<Map<String, dynamic>> onTapEntry;

  const _PodiumShowcase({
    required this.p1,
    required this.p2,
    required this.p3,
    required this.isTeamTab,
    required this.isMotoGP,
    required this.onTapEntry,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
        boxShadow: palette.cardShadow,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.metallicGold.withValues(alpha: 0.1),
            palette.surface,
          ],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: _PodiumColumn(
              entry: p2,
              rankLabel: 'P2',
              medalColor: const Color(0xFF94A3B8),
              isCenter: false,
              isTeamTab: isTeamTab,
              isMotoGP: isMotoGP,
              onTap: () => onTapEntry(p2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _PodiumColumn(
              entry: p1,
              rankLabel: 'P1',
              medalColor: AppColors.metallicGold,
              isCenter: true,
              isTeamTab: isTeamTab,
              isMotoGP: isMotoGP,
              onTap: () => onTapEntry(p1),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _PodiumColumn(
              entry: p3,
              rankLabel: 'P3',
              medalColor: const Color(0xFFD97706),
              isCenter: false,
              isTeamTab: isTeamTab,
              isMotoGP: isMotoGP,
              onTap: () => onTapEntry(p3),
            ),
          ),
        ],
      ),
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  final Map<String, dynamic> entry;
  final String rankLabel;
  final Color medalColor;
  final bool isCenter;
  final bool isTeamTab;
  final bool isMotoGP;
  final VoidCallback onTap;

  const _PodiumColumn({
    required this.entry,
    required this.rankLabel,
    required this.medalColor,
    required this.isCenter,
    required this.isTeamTab,
    required this.isMotoGP,
    required this.onTap,
  });

  String _shortTitle() {
    final name = (entry['name'] as String?) ?? '';
    final code = (entry['code'] as String?) ?? '';
    if (!isTeamTab && code.isNotEmpty) return code;
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length <= 1) return name;
    return isTeamTab ? parts.first : parts.last;
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final name = (entry['name'] as String?) ?? '';
    final pts = (entry['pts'] as String?) ?? '0';
    final color = (entry['color'] as Color?) ?? medalColor;
    final profile =
        !isTeamTab ? MotorsportProfiles.findDriver(name) : null;

    return Material(
      color: isCenter
          ? medalColor.withValues(alpha: 0.12)
          : palette.surfaceLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isCenter ? medalColor.withValues(alpha: 0.65) : palette.border,
          width: isCenter ? 1.3 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            8,
            isCenter ? 14 : 10,
            8,
            isCenter ? 14 : 10,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: medalColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  rankLabel,
                  style: AppTextStyles.telemetrySm(color: medalColor)
                      .copyWith(fontSize: 10, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 8),
              if (isTeamTab)
                TeamLogoBadge(
                  teamName: name,
                  isMotoGP: isMotoGP,
                  fallbackColor: color,
                  size: isCenter ? 46 : 38,
                  borderRadius: 11,
                )
              else
                DriverPortrait(
                  name: name,
                  code: profile?.code ?? (entry['code'] as String?),
                  number: profile?.number,
                  wikiTitle: profile?.wikiTitle,
                  isF1: !isMotoGP,
                  accentColor: color,
                  size: isCenter ? 52 : 42,
                ),
              const SizedBox(height: 8),
              Text(
                _shortTitle().toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleSm(color: palette.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                '$pts PTS',
                style: AppTextStyles.telemetrySm(
                  color: isCenter ? medalColor : palette.textSecondary,
                ).copyWith(fontSize: 10.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightMiniCard extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;

  const _HighlightMiniCard({
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final resolvedAccent =
        accent == AppColors.textPrimary ? palette.textPrimary : accent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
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
            ).copyWith(fontSize: 9),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.telemetrySm(color: resolvedAccent)
                .copyWith(fontSize: 11.5, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _SlantedStripePainter extends CustomPainter {
  final Color color;
  _SlantedStripePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final mainPaint = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;

    final accentPaint = Paint()
      ..color = color.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;

    final bgPath = Path()
      ..moveTo(w * 0.28, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final linePath = Path()
      ..moveTo(w * 0.78, 0)
      ..lineTo(w * 0.92, 0)
      ..lineTo(w * 0.64, h)
      ..lineTo(w * 0.50, h)
      ..close();

    canvas.drawPath(bgPath, mainPaint);
    canvas.drawPath(linePath, accentPaint);
  }

  @override
  bool shouldRepaint(covariant _SlantedStripePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _LegendCard extends StatelessWidget {
  final MotorsportLegend legend;
  final String titleSuffix;
  final VoidCallback onTap;

  const _LegendCard({
    required this.legend,
    required this.titleSuffix,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Material(
      color: palette.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: palette.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              DriverPortrait(
                name: legend.name,
                wikiTitle: legend.wikiTitle,
                accentColor: AppColors.metallicGold,
                size: 58,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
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
                              '${legend.titles}x WORLD CHAMPION',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelSm(
                                color: AppColors.metallicGold,
                                fontWeight: FontWeight.w700,
                              ).copyWith(fontSize: 9.5),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          legend.era,
                          style: AppTextStyles.telemetrySm(
                            color: palette.textSecondary,
                          ).copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      legend.name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.rajdhani(
                        color: palette.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '"${legend.nickname}" • ${legend.iconicTeam}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySm(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: palette.textMuted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
