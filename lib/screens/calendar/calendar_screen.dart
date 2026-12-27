import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/circuit_catalog.dart';
import '../../data/motogp_schedule.dart';
import '../../models/race_event.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/firestore_service.dart';
import '../../services/jolpica_f1_service.dart';
import '../../widgets/circuit_image_card.dart';
import '../../widgets/country_flag.dart';
import '../../widgets/series_toggle.dart';
import 'circuit_detail_screen.dart';

class CalendarScreen extends StatefulWidget {
  final VoidCallback? onOpenRace;
  final VoidCallback? onOpenProfile;

  const CalendarScreen({
    super.key,
    this.onOpenRace,
    this.onOpenProfile,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  bool _isF1Selected = true;
  bool _isScheduleTab = true;
  String _selectedMonth = 'ALL';
  late final Future<List<RaceEvent>> _f1ScheduleFuture;

  @override
  void initState() {
    super.initState();
    _f1ScheduleFuture = JolpicaF1Service.instance.getCurrentSchedule();
  }

  static const List<String> _monthFilters = [
    'ALL',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];

  final _f1Schedule = const [
    {
      'round': 'ROUND 01',
      'name': 'Australian Grand Prix',
      'circuit': 'Albert Park Circuit, Melbourne',
      'date': '14–16 MAR',
      'time': '11:00 WIB',
      'status': 'NEXT',
    },
    {
      'round': 'ROUND 02',
      'name': 'Chinese Grand Prix',
      'circuit': 'Shanghai International Circuit',
      'date': '21–23 MAR',
      'time': '14:00 WIB',
      'status': 'UPCOMING',
    },
    {
      'round': 'ROUND 03',
      'name': 'Japanese Grand Prix',
      'circuit': 'Suzuka International Racing Course',
      'date': '04–06 APR',
      'time': '12:00 WIB',
      'status': 'UPCOMING',
    },
    {
      'round': 'ROUND 04',
      'name': 'Bahrain Grand Prix',
      'circuit': 'Bahrain International Circuit, Sakhir',
      'date': '11–13 APR',
      'time': '22:00 WIB',
      'status': 'UPCOMING',
    },
    {
      'round': 'ROUND 05',
      'name': 'Saudi Arabian Grand Prix',
      'circuit': 'Jeddah Corniche Circuit',
      'date': '18–20 APR',
      'time': '00:00 WIB',
      'status': 'UPCOMING',
    },
  ];

  /// Kalender MotoGP dinamis dari Single Source of Truth (`MotoGpSchedule`)
  /// sehingga status (`COMPLETED`, `LIVE`, `NEXT`, `UPCOMING`) selalu sinkron
  /// dengan `DateTime.now()`, `HomeScreen`, dan `RaceScreen`.
  List<Map<String, String>> _buildDynamicMotoSchedule() {
    final now = DateTime.now();
    return MotoGpSchedule.allRounds.map((r) {
      return <String, String>{
        'round': r.roundLabel,
        'name': r.grandPrixName,
        'countryCode': r.countryCode,
        'city': r.city,
        'circuit': r.circuitName,
        'circuitId': r.circuitId,
        'date': r.formattedWeekendDate,
        'time': r.raceTimeWib,
        'sprintTime': r.sprintTimeWib,
        'status': MotoGpSchedule.statusForRound(r, now),
      };
    }).toList();
  }

  /// Memecah string tanggal seperti `'14–16 MAR'` atau `'28 FEB–02 MAR'`
  /// menjadi pasangan (hari, bulan) untuk kolom tanggal kartu kalender.
  (String day, String month) _parseDateBadge(String rawDate) {
    final trimmed = rawDate.trim().toUpperCase();
    final monthMatch = RegExp(
      r'(JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)(?!.*(JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC))',
    ).firstMatch(trimmed);
    final month = monthMatch?.group(1) ?? '';

    final dayNums = RegExp(r'\d{1,2}')
        .allMatches(trimmed)
        .map((m) => m.group(0)!)
        .toList();
    final day = dayNums.length >= 2
        ? '${dayNums.first}–${dayNums.last}'
        : (dayNums.isNotEmpty ? dayNums.first : trimmed);

    return (day, month);
  }

  String _monthTitle(String monthAbbr) {
    const names = {
      'JAN': 'JANUARY 2026',
      'FEB': 'FEBRUARY 2026',
      'MAR': 'MARCH 2026',
      'APR': 'APRIL 2026',
      'MAY': 'MAY 2026',
      'JUN': 'JUNE 2026',
      'JUL': 'JULY 2026',
      'AUG': 'AUGUST 2026',
      'SEP': 'SEPTEMBER 2026',
      'OCT': 'OCTOBER 2026',
      'NOV': 'NOVEMBER 2026',
      'DEC': 'DECEMBER 2026',
    };
    return names[monthAbbr] ?? '2026 SCHEDULE';
  }

  Widget _buildScheduleList(
    List<Map<String, String>> schedule,
    Color activeAccent,
  ) {
    final filtered = _selectedMonth == 'ALL'
        ? schedule
        : schedule
            .where((r) => _parseDateBadge(r['date']!).$2 == _selectedMonth)
            .toList();

    if (filtered.isEmpty) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.event_busy_rounded,
                    color: AppColors.textSecondary,
                    size: 32,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No races scheduled in $_selectedMonth',
                    style: AppTextStyles.titleMd(color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Select another month or tap ALL to view the full calendar.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySm(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Group races by month while preserving original order
    final grouped = <String, List<Map<String, String>>>{};
    for (final race in filtered) {
      final month = _parseDateBadge(race['date']!).$2;
      grouped.putIfAbsent(month, () => []).add(race);
    }

    final seriesLabel = _isF1Selected ? 'F1' : 'MOTOGP';
    final roundTintColor = _isF1Selected
        ? AppColors.onF1RedContainer
        : AppColors.onMotoGpOrangeContainer;
    final nextTextColor =
        _isF1Selected ? AppColors.onF1Red : AppColors.onMotoGpOrange;

    final entries = grouped.entries.toList();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: entries.length,
      itemBuilder: (context, sectionIndex) {
        final monthAbbr = entries[sectionIndex].key;
        final races = entries[sectionIndex].value;
        final countLabel =
            races.length == 1 ? '1 ROUND' : '${races.length} ROUNDS';

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.maxContentWidth,
            ),
            child: Padding(
              padding: EdgeInsets.only(
                bottom: sectionIndex == entries.length - 1 ? 0 : 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _monthTitle(monthAbbr),
                        style: AppTextStyles.headlineSm(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        countLabel,
                        style: AppTextStyles.telemetrySm(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...List.generate(races.length, (i) {
                    final race = races[i];
                    final status = (race['status'] ?? 'UPCOMING').toUpperCase();
                    final isNext = status == 'NEXT';
                    final circuitInfo = CircuitCatalog.resolve(
                      '${race['name']} ${race['circuit']}',
                      circuitId: race['circuitId'],
                    );
                    final flagQuery = (race['countryCode'] ?? '').isNotEmpty
                        ? race['countryCode']!
                        : (circuitInfo.countryCode.isNotEmpty
                            ? circuitInfo.countryCode
                            : '${race['name']} ${race['circuit']}');
                    final locationText = (race['city'] ?? '').isNotEmpty
                        ? race['city']!
                        : circuitInfo.location;

                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: i == races.length - 1 ? 0 : 12,
                      ),
                      child: _RaceCalendarCard(
                        seriesPrefix: seriesLabel,
                        round: race['round']!,
                        name: race['name']!,
                        location: locationText,
                        circuitName: race['circuit']!,
                        dateText: race['date']!,
                        time: race['time']!,
                        sprintTime: race['sprintTime'],
                        status: status,
                        isNext: isNext,
                        flagQuery: flagQuery,
                        circuitInfo: circuitInfo,
                        accentColor: activeAccent,
                        roundTintColor: roundTintColor,
                        nextTextColor: nextTextColor,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => CircuitDetailScreen(
                                circuit: circuitInfo,
                                seriesLabel: seriesLabel,
                                accentColor: activeAccent,
                                round: race['round'],
                                raceName: race['name'],
                                raceDate: race['date'],
                                raceTime: race['time'],
                                sprintTime: race['sprintTime'],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Map<String, String>> _mapRaceEvents(List<RaceEvent> remote) {
    return remote
        .map(
          (r) => <String, String>{
            'round': r.round,
            'name': r.name,
            'circuit': r.circuit,
            'date': r.date,
            'time': r.time,
            'status': r.status,
          },
        )
        .toList();
  }

  Widget _buildFirestoreScheduleFallback(
    String seriesKey,
    List<Map<String, String>> fallbackSchedule,
    Color activeAccent,
  ) {
    if (!FirebaseBootstrap.isInitialized) {
      return _buildScheduleList(fallbackSchedule, activeAccent);
    }
    return StreamBuilder<List<RaceEvent>>(
      stream: FirestoreService.instance.watchRaces(seriesKey),
      builder: (context, snapshot) {
        if (kDebugMode && snapshot.hasError) {
          debugPrint(
            '[CalendarScreen.races] Firestore error ($seriesKey): ${snapshot.error}',
          );
        }
        final remote = snapshot.data;
        // Gunakan jadwal Firestore jika sudah terisi penuh; untuk MotoGP yang
        // koleksi Firestore awalnya hanya beberapa dokumen seed, tampilkan full 22 seri.
        final useRemote = remote != null &&
            remote.isNotEmpty &&
            (seriesKey != 'motogp' || remote.length >= fallbackSchedule.length);
        final schedule =
            useRemote ? _mapRaceEvents(remote) : fallbackSchedule;
        return _buildScheduleList(schedule, activeAccent);
      },
    );
  }

  Widget _buildCircuitsGuideList(String seriesKey, Color activeAccent) {
    final circuits = CircuitCatalog.forSeries(seriesKey);
    final seriesLabel = seriesKey == 'f1' ? 'F1' : 'MOTOGP';

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: circuits.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final circuit = circuits[index];
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.maxContentWidth,
            ),
            child: _CircuitGuideCard(
              circuit: circuit,
              accentColor: activeAccent,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CircuitDetailScreen(
                      circuit: circuit,
                      seriesLabel: seriesLabel,
                      accentColor: activeAccent,
                    ),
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
    final fallbackSchedule =
        _isF1Selected ? _f1Schedule : _buildDynamicMotoSchedule();
    final activeAccent =
        _isF1Selected ? AppColors.f1Red : AppColors.motoGpOrange;
    final seriesKey = _isF1Selected ? 'f1' : 'motogp';
    final isMotoSeasonDone =
        !_isF1Selected && _isScheduleTab && MotoGpSchedule.isSeasonCompleted();

    return SafeArea(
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            'CALENDAR',
                            style: GoogleFonts.rajdhani(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '2026 Season',
                            style: AppTextStyles.labelSm(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Material(
                        color: AppColors.surfaceElevated,
                        shape: CircleBorder(
                          side: BorderSide(
                            color: AppColors.primary.withValues(alpha: 0.65),
                            width: 1.5,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: widget.onOpenProfile,
                          child: const SizedBox(
                            width: 36,
                            height: 36,
                            child: Icon(
                              Icons.person_rounded,
                              color: AppColors.textPrimary,
                              size: 20,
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

          // 2 & 3. Series Toggle + Compact Month Strip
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
                    const SizedBox(height: 10),
                    // Sub-toggle: Schedule | Circuits
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _CalendarModeTab(
                              label: 'Schedule',
                              isActive: _isScheduleTab,
                              onTap: () =>
                                  setState(() => _isScheduleTab = true),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: _CalendarModeTab(
                              label: 'Circuits',
                              isActive: !_isScheduleTab,
                              onTap: () =>
                                  setState(() => _isScheduleTab = false),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_isScheduleTab) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 32,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _monthFilters.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 6),
                          itemBuilder: (context, index) {
                            final month = _monthFilters[index];
                            final isSelected = _selectedMonth == month;
                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedMonth = month),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 140),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.border,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  month,
                                  style: AppTextStyles.labelSm(
                                    color: isSelected
                                        ? AppColors.textPrimary
                                        : AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Season Completed Banner (jika semua seri MotoGP musim berjalan sudah selesai)
          if (isMotoSeasonDone)
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.maxContentWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.success.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.emoji_events_rounded,
                          color: AppColors.metallicGold,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'SEASON COMPLETED • Ketuk seri mana saja untuk melihat hasil & gap sirkuit',
                            style: AppTextStyles.labelSm(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // 4. Schedule List OR Dedicated Circuits Track Guide
          Expanded(
            child: !_isScheduleTab
                ? _buildCircuitsGuideList(seriesKey, activeAccent)
                : (_isF1Selected
                    ? FutureBuilder<List<RaceEvent>>(
                        future: _f1ScheduleFuture,
                        builder: (context, snapshot) {
                          final jolpica = snapshot.data;
                          if (jolpica != null && jolpica.isNotEmpty) {
                            return _buildScheduleList(
                              _mapRaceEvents(jolpica),
                              activeAccent,
                            );
                          }
                          return _buildFirestoreScheduleFallback(
                            seriesKey,
                            fallbackSchedule,
                            activeAccent,
                          );
                        },
                      )
                    : _buildFirestoreScheduleFallback(
                        seriesKey,
                        fallbackSchedule,
                        activeAccent,
                      )),
          ),
        ],
      ),
    );
  }
}

class _CalendarModeTab extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _CalendarModeTab({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 12),
        decoration: BoxDecoration(
          color: isActive ? AppColors.textPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.labelMd(
            color: isActive ? AppColors.background : AppColors.textSecondary,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _CircuitGuideCard extends StatelessWidget {
  final CircuitInfo circuit;
  final Color accentColor;
  final VoidCallback onTap;

  const _CircuitGuideCard({
    required this.circuit,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Track Preview Box (Wikipedia map/photo with vector fallback)
              SizedBox(
                width: 96,
                child: CircuitVisual(
                  circuit: circuit,
                  accentColor: accentColor,
                  height: 66,
                  borderRadius: 14,
                ),
              ),
              const SizedBox(width: 14),
              // Circuit Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      circuit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMd(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        CountryFlag(
                          countryOrQuery: circuit.countryCode.isNotEmpty
                              ? circuit.countryCode
                              : circuit.location,
                          width: 20,
                          height: 14,
                          borderRadius: 3,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            circuit.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySm(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            circuit.lengthKm,
                            style: AppTextStyles.telemetrySm(
                              color: AppColors.textPrimary,
                            ).copyWith(fontSize: 10),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            '${circuit.turns} Turns',
                            style: AppTextStyles.telemetrySm(
                              color: AppColors.textSecondary,
                            ).copyWith(fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RaceCalendarCard extends StatelessWidget {
  final String seriesPrefix;
  final String round;
  final String name;
  final String location;
  final String circuitName;
  final String dateText;
  final String time;
  final String? sprintTime;
  final String status;
  final bool isNext;
  final String flagQuery;
  final CircuitInfo circuitInfo;
  final Color accentColor;
  final Color roundTintColor;
  final Color nextTextColor;
  final VoidCallback? onTap;

  const _RaceCalendarCard({
    required this.seriesPrefix,
    required this.round,
    required this.name,
    required this.location,
    required this.circuitName,
    required this.dateText,
    required this.time,
    this.sprintTime,
    required this.status,
    required this.isNext,
    required this.flagQuery,
    required this.circuitInfo,
    required this.accentColor,
    required this.roundTintColor,
    required this.nextTextColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = status == 'COMPLETED';
    final isLive = status == 'LIVE';
    final statusLabel = isLive
        ? 'LIVE'
        : (isNext ? 'NEXT RACE' : (isCompleted ? 'COMPLETED' : 'UPCOMING'));

    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isNext ? accentColor.withValues(alpha: 0.6) : AppColors.border,
          width: isNext ? 1.25 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header Kartu: ROUND XX + Status Pill + Tanggal & Jam WIB
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: accentColor.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      '$seriesPrefix • $round',
                      style: AppTextStyles.labelSm(
                        color: roundTintColor,
                        fontWeight: FontWeight.w700,
                      ).copyWith(
                        fontSize: 10,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isNext
                          ? accentColor
                          : (isCompleted
                              ? AppColors.success.withValues(alpha: 0.14)
                              : AppColors.surfaceLow),
                      borderRadius: BorderRadius.circular(999),
                      border: isNext
                          ? null
                          : Border.all(
                              color: isCompleted
                                  ? AppColors.success.withValues(alpha: 0.4)
                                  : AppColors.border,
                            ),
                    ),
                    child: Text(
                      statusLabel,
                      style: AppTextStyles.labelSm(
                        color: isNext
                            ? nextTextColor
                            : (isCompleted
                                ? AppColors.success
                                : AppColors.textSecondary),
                        fontWeight: FontWeight.w700,
                      ).copyWith(fontSize: 9.5),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$dateText • $time',
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.telemetrySm(
                        color: AppColors.textSecondary,
                      ).copyWith(fontSize: 10.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),

              // 2. Konten Utama: Bendera + Info GP/Sirkuit + Thumbnail Sirkuit
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CountryFlag(
                              countryOrQuery: flagQuery,
                              width: 26,
                              height: 18,
                              borderRadius: 4,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleMd(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySm(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          circuitName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.telemetrySm(
                            color: AppColors.textMuted,
                          ).copyWith(fontSize: 11),
                        ),
                        if (sprintTime != null && sprintTime!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Sprint $sprintTime • Race $time',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.telemetrySm(
                              color: accentColor.withValues(alpha: 0.9),
                            ).copyWith(fontSize: 10),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Compact Circuit Thumbnail
                  SizedBox(
                    width: 88,
                    child: CircuitVisual(
                      circuit: circuitInfo,
                      accentColor: accentColor,
                      height: 64,
                      borderRadius: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
