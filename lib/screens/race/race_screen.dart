import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../data/circuit_catalog.dart';
import '../../data/motogp_schedule.dart';
import '../../l10n/app_strings.dart';
import '../../models/race_event.dart';
import '../../services/jolpica_f1_service.dart';
import '../../services/openf1_service.dart';
import '../../services/user_preferences_service.dart';
import '../../services/youtube_highlights_service.dart';
import '../../widgets/circuit_image_card.dart';
import '../../widgets/country_flag.dart';
import '../../widgets/series_toggle.dart';
import '../../widgets/user_avatar_badge.dart';
import '../calendar/circuit_detail_screen.dart';

class RaceScreen extends StatefulWidget {
  final VoidCallback? onOpenCalendar;
  final VoidCallback? onOpenStandings;
  final VoidCallback? onOpenProfile;

  const RaceScreen({
    super.key,
    this.onOpenCalendar,
    this.onOpenStandings,
    this.onOpenProfile,
  });

  @override
  State<RaceScreen> createState() => _RaceScreenState();
}

class _RaceScreenState extends State<RaceScreen>
    with SingleTickerProviderStateMixin {
  bool _isF1Selected = true;
  bool _f1SprintSelected = false;
  bool _motoSprintSelected = false;
  bool _showAllTiming = false;
  bool _showAllMotoTiming = false;
  bool _isLoadingTelemetry = true;
  bool _isRefreshingTelemetry = false;
  OpenF1RaceCenterData? _openF1Data;
  int? _selectedF1Round;
  String? _selectedF1RaceName;
  int _selectedMotoRound = MotoGpSchedule.nextOrLatestRound().roundNumber;
  Future<JolpicaRaceClassification?>? _f1ClassificationFuture;
  Future<JolpicaRaceClassification?>? _f1SprintFuture;
  Timer? _liveRefreshTimer;
  Timer? _countdownTimer;

  late final AnimationController _pulseController;
  late final Future<JolpicaNextRace?> _f1NextRaceFuture;
  late final Future<List<RaceEvent>> _f1ScheduleFuture;
  late final Future<List<HighlightVideo>> _f1HighlightsFuture;
  late final Future<List<HighlightVideo>> _motoHighlightsFuture;

  static const _f1Broadcasts = [
    _BroadcastChannel(
      name: 'Vidio',
      subtitle: 'Indonesia Official',
      url: 'https://www.vidio.com/categories/f1',
      accent: Color(0xFFE10600),
    ),
    _BroadcastChannel(
      name: 'beIN Sports',
      subtitle: 'Asia Live',
      url: 'https://connect-id.beinsports.com/',
      accent: Color(0xFF7C3AED),
    ),
    _BroadcastChannel(
      name: 'F1 TV',
      subtitle: 'Global Pro',
      url: 'https://f1tv.formula1.com/',
      accent: Color(0xFFFF1E1E),
    ),
  ];

  static const _motoBroadcasts = [
    _BroadcastChannel(
      name: 'Vidio',
      subtitle: 'Indonesia Official',
      url: 'https://www.vidio.com/categories/motogp',
      accent: Color(0xFFFF6B00),
    ),
    _BroadcastChannel(
      name: 'SPOTV / Vision+',
      subtitle: 'Asia & ID Live',
      url: 'https://www.visionplus.id/',
      accent: Color(0xFF1D63FF),
    ),
    _BroadcastChannel(
      name: 'MotoGP VideoPass',
      subtitle: 'Official Global',
      url: 'https://www.motogp.com/en/videopass',
      accent: Color(0xFFFF8C42),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _f1NextRaceFuture = JolpicaF1Service.instance.getNextRace();
    _f1ScheduleFuture = JolpicaF1Service.instance.getCurrentSchedule();
    _f1ClassificationFuture =
        JolpicaF1Service.instance.getRaceResultsByRound();
    _f1SprintFuture = JolpicaF1Service.instance.getSprintResultsByRound();
    _f1HighlightsFuture = YouTubeHighlightsService.instance.getHighlights(
      isF1: true,
    );
    _motoHighlightsFuture = YouTubeHighlightsService.instance.getHighlights(
      isF1: false,
    );

    _loadOpenF1Telemetry();
    _countdownTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) {
        if (mounted) setState(() {});
      },
    );
  }

  @override
  void dispose() {
    _liveRefreshTimer?.cancel();
    _countdownTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadOpenF1Telemetry({bool forceRefresh = false}) async {
    if (forceRefresh && mounted) {
      setState(() => _isRefreshingTelemetry = true);
    }

    final data = await OpenF1Service.instance.getLatestRaceCenter(
      forceRefresh: forceRefresh,
    );

    if (!mounted) return;
    setState(() {
      _openF1Data = data;
      _isLoadingTelemetry = false;
      _isRefreshingTelemetry = false;
    });

    _syncLiveTimer();
  }

  void _syncLiveTimer() {
    _liveRefreshTimer?.cancel();
    _liveRefreshTimer = null;

    if (_isF1Selected && (_openF1Data?.session.isLive ?? false)) {
      _liveRefreshTimer = Timer.periodic(
        const Duration(seconds: 15),
        (_) => _loadOpenF1Telemetry(forceRefresh: true),
      );
    }
  }

  Future<void> _openExternalUrl(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open external link.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open external link.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final activeAccent =
        _isF1Selected ? AppColors.f1Red : AppColors.motoGpOrange;
    final broadcasts = _isF1Selected ? _f1Broadcasts : _motoBroadcasts;

    return SafeArea(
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'RACE CENTER',
                            style: GoogleFonts.rajdhani(
                              color: palette.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Live Telemetry, Broadcasts & Highlights',
                            style: AppTextStyles.bodySm(
                              color: palette.textSecondary,
                            ),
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

          // Scrollable Content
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
                        // Series Toggle
                        SeriesToggle(
                          isF1Selected: _isF1Selected,
                          onChanged: (val) {
                            setState(() => _isF1Selected = val);
                            _syncLiveTimer();
                          },
                        ),

                        const SizedBox(height: 18),

                        // SECTION 1: Active Event Header + Weekend Schedule + Track Snapshot + Telemetry
                        if (_isF1Selected) ...[
                          _buildF1EventOverviewSection(),
                          const SizedBox(height: 18),
                          _buildF1RoundSelector(),
                          const SizedBox(height: 12),
                          _buildF1TelemetrySection(),
                        ] else
                          _buildMotoGpHubSection(),

                        const SizedBox(height: 22),

                        // SECTION 2: Watch Live (Official Broadcast)
                        const _SectionTitle(title: 'WATCH LIVE'),
                        const SizedBox(height: 10),
                        Row(
                          children: List.generate(broadcasts.length, (i) {
                            final channel = broadcasts[i];
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: i == broadcasts.length - 1 ? 0 : 8,
                                ),
                                child: _BroadcastCard(
                                  channel: channel,
                                  onTap: () => _openExternalUrl(channel.url),
                                ),
                              ),
                            );
                          }),
                        ),

                        const SizedBox(height: 22),

                        // SECTION 3: Official Highlights (YouTube RSS)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const _SectionTitle(title: 'OFFICIAL HIGHLIGHTS'),
                            GestureDetector(
                              onTap: () => _openExternalUrl(
                                _isF1Selected
                                    ? YouTubeHighlightsService.f1ChannelUrl
                                    : YouTubeHighlightsService.motoGpChannelUrl,
                              ),
                              child: Text(
                                'YouTube →',
                                style: AppTextStyles.labelSm(
                                  color: palette.linkAccent,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _buildHighlightsSection(activeAccent),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== F1 ACTIVE EVENT, SCHEDULE & TRACK SNAPSHOT ====================

  bool _isF1SprintWeekend(String raceName) =>
      JolpicaF1Service.isF1SprintWeekend(raceName);

  List<_WeekendSession> _buildF1WeekendSessions(
    String raceName,
    String raceTime,
    bool isLive,
  ) {
    final isSprint = _isF1SprintWeekend(raceName);
    if (isSprint) {
      return [
        const _WeekendSession(
          name: 'Free Practice 1',
          dayTime: 'FRI • 16:30 WIB',
          status: 'DONE',
        ),
        const _WeekendSession(
          name: 'Sprint Qualifying',
          dayTime: 'FRI • 20:30 WIB',
          status: 'DONE',
        ),
        _WeekendSession(
          name: 'F1 Sprint',
          dayTime: 'SAT • 16:00 WIB',
          status: isLive ? 'LIVE' : 'UPCOMING',
        ),
        const _WeekendSession(
          name: 'Qualifying',
          dayTime: 'SAT • 20:00 WIB',
          status: 'UPCOMING',
        ),
        _WeekendSession(
          name: 'Grand Prix Race',
          dayTime: 'SUN • $raceTime',
          status: 'UPCOMING',
          isMainRace: true,
        ),
      ];
    }

    return [
      const _WeekendSession(
        name: 'Free Practice 1',
        dayTime: 'FRI • 08:30 WIB',
        status: 'DONE',
      ),
      const _WeekendSession(
        name: 'Free Practice 2',
        dayTime: 'FRI • 12:00 WIB',
        status: 'DONE',
      ),
      _WeekendSession(
        name: 'Free Practice 3',
        dayTime: 'SAT • 08:30 WIB',
        status: isLive ? 'LIVE' : 'UPCOMING',
      ),
      const _WeekendSession(
        name: 'Qualifying',
        dayTime: 'SAT • 12:00 WIB',
        status: 'UPCOMING',
      ),
      _WeekendSession(
        name: 'Grand Prix Race',
        dayTime: 'SUN • $raceTime',
        status: 'UPCOMING',
        isMainRace: true,
      ),
    ];
  }

  (String d, String h, String m) _parseCountdownParts(String raw) {
    final upper = raw.toUpperCase();
    final d = RegExp(r'(\d+)D').firstMatch(upper)?.group(1) ?? '02';
    final h = RegExp(r'(\d+)H').firstMatch(upper)?.group(1) ?? '14';
    final m = RegExp(r'(\d+)M').firstMatch(upper)?.group(1) ?? '35';
    return (d.padLeft(2, '0'), h.padLeft(2, '0'), m.padLeft(2, '0'));
  }

  Widget _buildF1EventOverviewSection() {
    final isLive = _openF1Data?.session.isLive ?? false;
    final strings =
        AppStrings.of(UserPreferencesService.instance.current.language);

    return FutureBuilder<JolpicaNextRace?>(
      future: _f1NextRaceFuture,
      builder: (context, snapshot) {
        final next = snapshot.data;
        final event = next?.event;
        final isF1OffSeason = !isLive &&
            ((next?.raceDateTimeUtc == null &&
                    DateTime.now().isAfter(DateTime.utc(2026, 12, 8))) ||
                (event != null && event.status == 'COMPLETED'));

        final round = event?.round ?? 'ROUND 24';
        final name = event?.name ??
            (isF1OffSeason ? 'Abu Dhabi Grand Prix' : 'Australian Grand Prix');
        final circuitName = event != null
            ? event.circuit.split(',').first.trim()
            : (isF1OffSeason ? 'Yas Marina Circuit' : 'Albert Park Circuit');
        final city = (event != null && event.city.isNotEmpty)
            ? event.city
            : (isF1OffSeason ? 'Abu Dhabi, UAE' : 'Melbourne, Australia');
        final date = event?.date ?? '04–06 DEC';
        final time = event?.time ?? '20:00 WIB';
        final circuitInfo = CircuitCatalog.resolve('$name $circuitName $city');
        final (days, hours, mins) = _parseCountdownParts(
          next?.countdownLabel ?? 'IN 00D 00H',
        );
        final sessions = _buildF1WeekendSessions(name, time, isLive);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isF1OffSeason)
              _OffSeasonHeroCard(
                seriesLabel: 'FORMULA 1',
                badgeText: strings.offSeasonBadge,
                title: strings.seeYouIn2027,
                subtitle: strings.offSeasonSubtitle,
                primaryLabel: strings.finalStandings2026,
                secondaryLabel: 'Open F1 Live Timing',
                accentColor: AppColors.f1Red,
                onPrimaryTap: widget.onOpenStandings,
                onSecondaryTap: () =>
                    _openExternalUrl('https://www.formula1.com/en/timing/f1-live'),
              )
            else
              _ActiveEventHeaderCard(
                seriesLabel: 'F1',
                round: round,
                raceName: name,
                circuitName: circuitInfo.name,
                location: city,
                flagQuery: circuitInfo.countryCode.isNotEmpty
                    ? circuitInfo.countryCode
                    : '$name $city',
                statusLabel: isLive ? 'LIVE' : 'RACE WEEK',
                isLive: isLive,
                pulseController: _pulseController,
                days: days,
                hours: hours,
                mins: mins,
                accentColor: AppColors.f1Red,
                badgeBg: AppColors.f1RedContainer,
                badgeText: AppColors.onF1RedContainer,
              ),
            const SizedBox(height: 14),
            if (isF1OffSeason)
              _SeasonArchiveCard(
                title: '2026 SEASON ARCHIVE',
                subtitle: 'Season Finale • $round',
                raceName: name,
                circuitLocation: '${circuitInfo.name} • $city',
                flagQuery: circuitInfo.countryCode.isNotEmpty
                    ? circuitInfo.countryCode
                    : city,
                accentColor: AppColors.f1Red,
                onBrowseCalendar: widget.onOpenCalendar,
              )
            else
              _WeekendScheduleCard(
                title: 'WEEKEND SCHEDULE',
                subtitle: _isF1SprintWeekend(name)
                    ? 'Sprint Format • WIB'
                    : 'Standard Format • WIB',
                sessions: sessions,
                accentColor: AppColors.f1Red,
              ),
            const SizedBox(height: 14),
            _TrackSnapshotCard(
              circuit: circuitInfo,
              accentColor: AppColors.f1Red,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CircuitDetailScreen(
                      circuit: circuitInfo,
                      seriesLabel: 'F1',
                      accentColor: AppColors.f1Red,
                      round: round,
                      raceName: name,
                      raceDate: date,
                      raceTime: time,
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  // ==================== F1 ROUND / CIRCUIT SELECTOR ====================

  void _selectF1Round(int? round, {String? raceName}) {
    final isSprintCapable =
        raceName != null && _isF1SprintWeekend(raceName);
    setState(() {
      _selectedF1Round = round;
      _selectedF1RaceName = raceName;
      _showAllTiming = false;
      if (!isSprintCapable) {
        _f1SprintSelected = false;
      }
      _f1ClassificationFuture = JolpicaF1Service.instance.getRaceResultsByRound(
        round: round,
      );
      _f1SprintFuture = JolpicaF1Service.instance.getSprintResultsByRound(
        round: round,
        raceNameHint: raceName,
      );
    });
  }

  List<String> _f1TiresForRow({
    required int roundNumber,
    required String raceName,
    required int position,
    required bool isSprint,
  }) =>
      JolpicaF1Service.f1TiresForRow(
        roundNumber: roundNumber,
        raceName: raceName,
        position: position,
        isSprint: isSprint,
      );

  Widget _buildF1RoundSelector() {
    final palette = PitWallPalette.of(context);
    return FutureBuilder<List<RaceEvent>>(
      future: _f1ScheduleFuture,
      builder: (context, snapshot) {
        final races = snapshot.data ?? const <RaceEvent>[];
        String activeRaceName = _selectedF1RaceName ?? '';
        if (activeRaceName.isEmpty && races.isNotEmpty) {
          if (_selectedF1Round != null) {
            final match = races.where((r) => r.order == _selectedF1Round);
            if (match.isNotEmpty) activeRaceName = match.first.name;
          } else {
            final completed = races.where((r) => r.status == 'COMPLETED');
            activeRaceName = completed.isNotEmpty
                ? completed.last.name
                : races.first.name;
          }
        }
        final hasSprintWeekend = _isF1SprintWeekend(activeRaceName);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const _SectionTitle(title: 'RACE CLASSIFICATION & GAP'),
                if (races.isNotEmpty)
                  GestureDetector(
                    onTap: () => _showRoundPickerSheet(
                      title: 'Select F1 Round / Circuit',
                      accentColor: AppColors.f1Red,
                      items: races
                          .map(
                            (r) => (
                              round: r.order,
                              label: _isF1SprintWeekend(r.name)
                                  ? '${r.round} • ${r.name} (Sprint)'
                                  : '${r.round} • ${r.name}',
                              subtitle: '${r.circuit} • ${r.date}',
                              status: r.status,
                            ),
                          )
                          .toList(),
                      selectedRound: _selectedF1Round,
                      onSelected: (round) {
                        final match = races.where((r) => r.order == round);
                        _selectF1Round(
                          round,
                          raceName: match.isNotEmpty ? match.first.name : null,
                        );
                      },
                    ),
                    child: Text(
                      'See All (${races.length}) →',
                      style: AppTextStyles.labelSm(
                        color: palette.linkAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            if (races.isNotEmpty) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 32,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: races.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    final isLatest = index == 0;
                    final roundEvent = isLatest ? null : races[index - 1];
                    final roundNum = roundEvent?.order;
                    final isSelected = _selectedF1Round == roundNum;
                    final isSprintRound = roundEvent != null &&
                        _isF1SprintWeekend(roundEvent.name);
                    final label = isLatest
                        ? 'Latest'
                        : 'R${roundNum.toString().padLeft(2, '0')} • ${roundEvent!.name.replaceAll(' Grand Prix', '')}${isSprintRound ? ' ⚡' : ''}';
                    return GestureDetector(
                      onTap: () => _selectF1Round(
                        roundNum,
                        raceName: roundEvent?.name,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.f1Red
                              : palette.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.f1Red
                                : palette.border,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          label,
                          style: AppTextStyles.labelSm(
                            color: isSelected
                                ? Colors.white
                                : palette.textSecondary,
                            fontWeight: FontWeight.w600,
                          ).copyWith(fontSize: 10.5),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 10),
            _SessionTypeSwitcher(
              isSprintSelected: _f1SprintSelected && hasSprintWeekend,
              hasSprint: hasSprintWeekend,
              sprintLabel: 'Sprint',
              accentColor: AppColors.f1Red,
              noSprintHint: 'No Sprint on this weekend',
              onChanged: (isSprint) {
                if (!hasSprintWeekend && isSprint) return;
                setState(() {
                  _f1SprintSelected = isSprint;
                  _showAllTiming = false;
                  if (isSprint) {
                    _f1SprintFuture =
                        JolpicaF1Service.instance.getSprintResultsByRound(
                      round: _selectedF1Round,
                      raceNameHint: activeRaceName,
                    );
                  }
                });
              },
            ),
          ],
        );
      },
    );
  }

  void _showRoundPickerSheet({
    required String title,
    required Color accentColor,
    required List<({int round, String label, String subtitle, String status})>
        items,
    required int? selectedRound,
    required ValueChanged<int> onSelected,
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
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.9,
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
                  Text(
                    title,
                    style: AppTextStyles.headlineSm(
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final active = selectedRound == item.round;
                        return Material(
                          color: active
                              ? accentColor.withValues(alpha: 0.16)
                              : palette.surfaceLow,
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: active ? accentColor : palette.border,
                            ),
                          ),
                          child: ListTile(
                            dense: true,
                            onTap: () {
                              Navigator.of(ctx).pop();
                              onSelected(item.round);
                            },
                            title: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleSm(
                                color: palette.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              item.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySm(
                                color: palette.textSecondary,
                              ),
                            ),
                            trailing: Text(
                              item.status,
                              style: AppTextStyles.telemetrySm(
                                color: item.status == 'COMPLETED'
                                    ? AppColors.success
                                    : (item.status == 'NEXT'
                                        ? accentColor
                                        : palette.textMuted),
                              ).copyWith(fontSize: 10),
                            ),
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

  Widget _buildJolpicaClassificationCard() {
    final palette = PitWallPalette.of(context);
    final isSprint = _f1SprintSelected;
    final activeFuture = isSprint ? _f1SprintFuture : _f1ClassificationFuture;

    return FutureBuilder<JolpicaRaceClassification?>(
      future: activeFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.f1Red,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  isSprint
                      ? 'Memuat klasemen F1 Sprint...'
                      : 'Memuat klasemen & gap dari Jolpica F1...',
                  style: AppTextStyles.bodySm(color: palette.textSecondary),
                ),
              ],
            ),
          );
        }

        final classification = snapshot.data;
        if (classification == null || classification.rows.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.border),
            ),
            child: Text(
              isSprint
                  ? 'Tidak ada sesi F1 Sprint pada akhir pekan ronde ini.'
                  : 'Hasil balapan untuk ronde ini belum tersedia.',
              style: AppTextStyles.bodySm(color: palette.textSecondary),
            ),
          );
        }

        final rows = classification.rows;
        final visible =
            _showAllTiming || rows.length <= 10 ? rows : rows.sublist(0, 10);

        // Gabungkan OpenF1 Race Control (jika sedang melihat sesi terbaru) + Jolpica incidents
        final combinedIncidents = isSprint
            ? const <RaceIncidentEvent>[]
            : <RaceIncidentEvent>[
                if (_selectedF1Round == null && _openF1Data != null)
                  ..._openF1Data!.raceControl.take(3).map(
                        (rc) => RaceIncidentEvent(
                          badge: rc.flag.isNotEmpty ? rc.flag : 'RACE CONTROL',
                          title: 'FIA Race Control',
                          detail: rc.message,
                          severity: rc.flag.contains('YELLOW') ||
                                  rc.message.toUpperCase().contains('SAFETY')
                              ? 'safety_car'
                              : (rc.flag.contains('RED') ? 'dnf' : 'vsc'),
                        ),
                      ),
                ...classification.incidents,
              ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Material(
              color: palette.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: palette.border),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.f1Red.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.f1Red.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            isSprint ? 'SPRINT' : 'RACE',
                            style: AppTextStyles.telemetrySm(
                              color: AppColors.f1Red,
                            ).copyWith(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'R${classification.round.toString().padLeft(2, '0')} • ${classification.raceName.toUpperCase()}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelSm(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (rows.length > 10) ...[
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () =>
                                setState(() => _showAllTiming = !_showAllTiming),
                            child: Text(
                              _showAllTiming
                                  ? 'Top 10'
                                  : 'See All (${rows.length})',
                              style: AppTextStyles.labelSm(
                                color: palette.linkAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Divider(height: 1, color: palette.border),
                  ...List.generate(visible.length, (i) {
                    final row = visible[i];
                    final isLast = i == visible.length - 1;
                    final tires = _f1TiresForRow(
                      roundNumber: classification.round,
                      raceName: classification.raceName,
                      position: row.position,
                      isSprint: isSprint,
                    );
                    final showPts =
                        row.points.isNotEmpty && row.points != '+0';

                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        border: isLast
                            ? null
                            : Border(
                                bottom: BorderSide(
                                  color: palette.border,
                                ),
                              ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 24,
                            child: Text(
                              row.position.toString().padLeft(2, '0'),
                              style: AppTextStyles.titleSm(
                                color: row.position == 1
                                    ? (palette.isLight
                                        ? const Color(0xFFB45309)
                                        : AppColors.metallicGold)
                                    : palette.textSecondary,
                              ).copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 3,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Color(row.teamColorValue),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          const SizedBox(width: 9),
                          SizedBox(
                            width: 40,
                            child: Text(
                              row.code,
                              style: AppTextStyles.titleMd(
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  row.teamName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodySm(
                                    color: palette.textSecondary,
                                  ).copyWith(fontSize: 11.5),
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    _F1ClassificationTires(compounds: tires),
                                    if (row.isDnf &&
                                        row.statusReason.isNotEmpty) ...[
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          row.statusReason,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.telemetrySm(
                                            color: AppColors.error,
                                          ).copyWith(fontSize: 9.5),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _GapOrStatusBadge(
                                gap: row.gap,
                                isLeader: row.position == 1,
                                isDnf: row.isDnf,
                                isLapped: row.isLapped,
                              ),
                              if (showPts) ...[
                                const SizedBox(height: 2),
                                Text(
                                  '${row.points} PTS',
                                  style: AppTextStyles.telemetrySm(
                                    color: isSprint
                                        ? AppColors.f1Red
                                        : palette.textMuted,
                                  ).copyWith(
                                    fontSize: 9.5,
                                    fontWeight: isSprint
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                  const _TireMiniLegendBar(isF1: true),
                  if (rows.length > 10)
                    InkWell(
                      onTap: () =>
                          setState(() => _showAllTiming = !_showAllTiming),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: palette.border),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _showAllTiming
                              ? 'Show Top 10'
                              : 'See All ${rows.length} Drivers',
                          style: AppTextStyles.labelSm(
                            color: palette.linkAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (combinedIncidents.isNotEmpty) ...[
              const SizedBox(height: 14),
              _RaceIncidentsCard(
                events: combinedIncidents,
              ),
            ],
          ],
        );
      },
    );
  }

  // ==================== F1 LIVE PITWALL TELEMETRY ====================

  Widget _buildF1TelemetrySection() {
    final palette = PitWallPalette.of(context);
    // Jika user memilih ronde tertentu atau tab Sprint, tampilkan klasemen & gap Jolpica
    if (_selectedF1Round != null || _f1SprintSelected) {
      return _buildJolpicaClassificationCard();
    }

    if (_isLoadingTelemetry) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.f1Red,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Loading OpenF1 telemetry...',
              style: AppTextStyles.bodySm(color: palette.textSecondary),
            ),
          ],
        ),
      );
    }

    final data = _openF1Data;
    if (data == null) {
      return _buildJolpicaClassificationCard();
    }

    final session = data.session;
    final weather = data.weather;
    final rows = data.timingRows;
    final hasRealOpenF1Gap =
        rows.any((r) => r.position > 1 && r.gapLabel.trim() != '—');
    final visibleRows =
        _showAllTiming || rows.length <= 10 ? rows : rows.sublist(0, 10);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Session Header Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: session.isLive
                  ? AppColors.f1Red.withValues(alpha: 0.6)
                  : palette.border,
            ),
            boxShadow: palette.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _buildSessionStatusBadge(session.isLive),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                session.sessionName.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.labelSm(
                                  color: palette.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          session.displayTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.rajdhani(
                            color: palette.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                          ),
                        ),
                        if (session.circuitShortName.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            session.circuitShortName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySm(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Material(
                    color: palette.surfaceElevated,
                    shape: CircleBorder(
                      side: BorderSide(color: palette.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _isRefreshingTelemetry
                          ? null
                          : () => _loadOpenF1Telemetry(forceRefresh: true),
                      child: SizedBox(
                        width: 38,
                        height: 38,
                        child: _isRefreshingTelemetry
                            ? const Padding(
                                padding: EdgeInsets.all(10),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.f1Red,
                                ),
                              )
                            : Icon(
                                Icons.refresh_rounded,
                                color: palette.textPrimary,
                                size: 20,
                              ),
                      ),
                    ),
                  ),
                ],
              ),

              // Track Weather Row
              if (weather != null) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _WeatherTile(
                        icon: Icons.air_rounded,
                        label: 'AIR',
                        value: '${weather.airTemp.toStringAsFixed(1)}°C',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _WeatherTile(
                        icon: Icons.thermostat_rounded,
                        label: 'TRACK',
                        value: '${weather.trackTemp.toStringAsFixed(1)}°C',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _WeatherTile(
                        icon: weather.isRaining
                            ? Icons.water_drop_rounded
                            : Icons.wb_sunny_outlined,
                        label: weather.isRaining ? 'RAIN' : 'DRY',
                        value: '${weather.humidity.round()}% RH',
                        accent: weather.isRaining
                            ? AppColors.primary
                            : AppColors.success,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        // Race Control Feed
        if (data.raceControl.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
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
                    const Icon(
                      Icons.campaign_outlined,
                      color: AppColors.metallicGold,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'RACE CONTROL',
                      style: AppTextStyles.labelSm(
                        color: palette.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...List.generate(
                  data.raceControl.length.clamp(0, 3),
                  (i) {
                    final msg = data.raceControl[i];
                    final isLast =
                        i == data.raceControl.length.clamp(0, 3) - 1;
                    return Padding(
                      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FlagDot(flag: msg.flag),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              msg.message,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySm(
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],

        // Timing Tower: jika OpenF1 punya gap asli tampilkan OpenF1,
        // jika tidak (semua '—'), tampilkan klasemen & gap asli dari Jolpica API!
        if (visibleRows.isNotEmpty && hasRealOpenF1Gap) ...[
          const SizedBox(height: 12),
          Material(
            color: palette.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: palette.border),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 30,
                        child: Text(
                          'POS',
                          style: AppTextStyles.labelSm(
                            color: palette.textMuted,
                          ).copyWith(fontSize: 10),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'DRIVER',
                          style: AppTextStyles.labelSm(
                            color: palette.textMuted,
                          ).copyWith(fontSize: 10),
                        ),
                      ),
                      Text(
                        'GAP / INT',
                        style: AppTextStyles.labelSm(
                          color: palette.textMuted,
                        ).copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: palette.border),
                ...List.generate(visibleRows.length, (i) {
                  final row = visibleRows[i];
                  final isLast = i == visibleRows.length - 1;
                  final isSessionSprint =
                      session.sessionName.toLowerCase().contains('sprint');
                  final tires = _f1TiresForRow(
                    roundNumber: 24,
                    raceName: session.displayTitle,
                    position: row.position,
                    isSprint: isSessionSprint,
                  );
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      border: isLast
                          ? null
                          : Border(
                              bottom: BorderSide(
                                color: palette.border,
                              ),
                            ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          child: Text(
                            row.position.toString().padLeft(2, '0'),
                            style: AppTextStyles.titleSm(
                              color: row.position == 1
                                  ? (palette.isLight
                                      ? const Color(0xFFB45309)
                                      : AppColors.metallicGold)
                                  : palette.textSecondary,
                            ).copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 3,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Color(row.teamColorValue),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        const SizedBox(width: 9),
                        SizedBox(
                          width: 40,
                          child: Text(
                            row.code,
                            style: AppTextStyles.titleMd(
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                row.teamName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySm(
                                  color: palette.textSecondary,
                                ).copyWith(fontSize: 11.5),
                              ),
                              const SizedBox(height: 3),
                              _F1ClassificationTires(compounds: tires),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          row.gapLabel,
                          style: AppTextStyles.telemetrySm(
                            color: row.position == 1
                                ? AppColors.success
                                : palette.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const _TireMiniLegendBar(isF1: true),
                if (rows.length > 10)
                  InkWell(
                    onTap: () =>
                        setState(() => _showAllTiming = !_showAllTiming),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: palette.border),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _showAllTiming
                            ? 'Show Top 10'
                            : 'Show All ${rows.length} Drivers',
                        style: AppTextStyles.labelSm(
                          color: palette.linkAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ] else ...[
          const SizedBox(height: 12),
          _buildJolpicaClassificationCard(),
        ],
      ],
    );
  }

  Widget _buildSessionStatusBadge(bool isLive) {
    final palette = PitWallPalette.of(context);
    if (isLive) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.f1Red.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.f1Red.withValues(alpha: 0.55)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FadeTransition(
              opacity: _pulseController,
              child: Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.f1Red,
                ),
              ),
            ),
            const SizedBox(width: 5),
            Text(
              'LIVE',
              style: AppTextStyles.labelSm(
                color: AppColors.f1Red,
                fontWeight: FontWeight.w700,
              ).copyWith(fontSize: 10),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.border),
      ),
      child: Text(
        'LAST SESSION',
        style: AppTextStyles.labelSm(
          color: palette.textSecondary,
          fontWeight: FontWeight.w600,
        ).copyWith(fontSize: 10),
      ),
    );
  }

  // ==================== MOTOGP RACE HUB (100% DYNAMIC SINGLE SOURCE OF TRUTH) ====================

  Widget _buildMotoGpHubSection() {
    final palette = PitWallPalette.of(context);
    final now = DateTime.now();
    final strings =
        AppStrings.of(UserPreferencesService.instance.current.language);
    final isSeasonDone = MotoGpSchedule.isSeasonCompleted(now);
    final activeRound = MotoGpSchedule.nextOrLatestRound(now);
    final selectedRound = MotoGpSchedule.allRounds.firstWhere(
      (r) => r.roundNumber == _selectedMotoRound,
      orElse: () => activeRound,
    );

    final roundStatus = MotoGpSchedule.statusForRound(activeRound, now);
    final isLive = roundStatus == 'LIVE';
    final targetUtc = MotoGpSchedule.nextSessionUtc(activeRound, now);
    final (days, hours, mins) = MotoGpSchedule.countdownParts(targetUtc, now);
    final displayRound = isSeasonDone ? selectedRound : activeRound;
    final activeCircuit = CircuitCatalog.resolve(
      displayRound.circuitName,
      circuitId: displayRound.circuitId,
    );

    final sessions = [
      _WeekendSession(
        name: 'Free Practice 1',
        dayTime: MotoGpSchedule.formatDayAndWib(activeRound.fp1Utc),
        status: MotoGpSchedule.sessionStatus(activeRound.fp1Utc, now),
      ),
      _WeekendSession(
        name: 'Practice (Q2 Cutoff)',
        dayTime: MotoGpSchedule.formatDayAndWib(activeRound.practiceUtc),
        status: MotoGpSchedule.sessionStatus(activeRound.practiceUtc, now),
      ),
      _WeekendSession(
        name: 'Qualifying (Q1 & Q2)',
        dayTime: MotoGpSchedule.formatDayAndWib(activeRound.qualifyingUtc),
        status: MotoGpSchedule.sessionStatus(activeRound.qualifyingUtc, now),
      ),
      _WeekendSession(
        name: 'Tissot Sprint',
        dayTime: MotoGpSchedule.formatDayAndWib(activeRound.sprintUtc),
        status: MotoGpSchedule.sessionStatus(activeRound.sprintUtc, now),
      ),
      _WeekendSession(
        name: 'MotoGP Main Race',
        dayTime: MotoGpSchedule.formatDayAndWib(activeRound.raceUtc),
        status: MotoGpSchedule.sessionStatus(activeRound.raceUtc, now),
        isMainRace: true,
      ),
    ];

    final motoRows = _motoSprintSelected
        ? MotoGpSchedule.sprintClassificationForRound(
            selectedRound.roundNumber,
            now,
          )
        : MotoGpSchedule.classificationForRound(
            selectedRound.roundNumber,
            now,
          );
    final motoIncidents =
        MotoGpSchedule.incidentsForRound(selectedRound.roundNumber, now)
            .map(
              (e) => RaceIncidentEvent(
                badge: e.badge,
                title: e.title,
                detail: e.detail,
                severity: e.severity,
              ),
            )
            .toList();
    final visibleMotoRows = _showAllMotoTiming || motoRows.length <= 10
        ? motoRows
        : motoRows.sublist(0, 10);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isSeasonDone)
          _OffSeasonHeroCard(
            seriesLabel: 'MOTOGP',
            badgeText: strings.offSeasonBadge,
            title: strings.seeYouIn2027,
            subtitle: strings.offSeasonSubtitle,
            primaryLabel: strings.finalStandings2026,
            secondaryLabel: 'Open MotoGP Live Timing',
            accentColor: AppColors.motoGpOrange,
            onPrimaryTap: widget.onOpenStandings,
            onSecondaryTap: () =>
                _openExternalUrl('https://www.motogp.com/en/live-timing'),
          )
        else
          _ActiveEventHeaderCard(
            seriesLabel: 'MOTOGP',
            round: activeRound.roundLabel,
            raceName: activeRound.grandPrixName,
            circuitName: activeRound.circuitName,
            location: activeRound.city,
            flagQuery: activeRound.countryCode,
            statusLabel: isLive ? 'LIVE' : 'NEXT RACE',
            isLive: isLive,
            pulseController: _pulseController,
            days: days,
            hours: hours,
            mins: mins,
            accentColor: AppColors.motoGpOrange,
            badgeBg: AppColors.motoGpOrangeContainer,
            badgeText: AppColors.onMotoGpOrangeContainer,
            actionButton: SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton.icon(
                onPressed: () =>
                    _openExternalUrl('https://www.motogp.com/en/live-timing'),
                icon: const Icon(Icons.timer_outlined, size: 17),
                label: Text(
                  'Open MotoGP Live Timing',
                  style: AppTextStyles.labelMd(
                    color: AppColors.onMotoGpOrange,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.motoGpOrange,
                  foregroundColor: AppColors.onMotoGpOrange,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 14),
        if (isSeasonDone)
          _SeasonArchiveCard(
            title: '2026 SEASON ARCHIVE',
            subtitle:
                '${selectedRound.roundLabel} • ${selectedRound.formattedWeekendDate}',
            raceName: selectedRound.grandPrixName,
            circuitLocation:
                '${selectedRound.circuitName} • ${selectedRound.city}',
            flagQuery: selectedRound.countryCode,
            accentColor: AppColors.motoGpOrange,
            onBrowseCalendar: widget.onOpenCalendar,
          )
        else
          _WeekendScheduleCard(
            title: 'WEEKEND SCHEDULE',
            subtitle: '${activeRound.formattedWeekendDate} • WIB',
            sessions: sessions,
            accentColor: AppColors.motoGpOrange,
          ),
        const SizedBox(height: 14),
        _TrackSnapshotCard(
          circuit: activeCircuit,
          accentColor: AppColors.motoGpOrange,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CircuitDetailScreen(
                  circuit: activeCircuit,
                  seriesLabel: 'MOTOGP',
                  accentColor: AppColors.motoGpOrange,
                  round: displayRound.roundLabel,
                  raceName: displayRound.grandPrixName,
                  raceDate: displayRound.formattedWeekendDate,
                  raceTime: displayRound.raceTimeWib,
                  sprintTime: displayRound.sprintTimeWib,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 18),

        // MotoGP Round Selector + Race Classification & Gap
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _SectionTitle(title: 'RACE CLASSIFICATION & GAP'),
            GestureDetector(
              onTap: () => _showRoundPickerSheet(
                title: 'Select MotoGP Round / Circuit',
                accentColor: AppColors.motoGpOrange,
                items: MotoGpSchedule.allRounds
                    .map(
                      (r) => (
                        round: r.roundNumber,
                        label: '${r.roundLabel} • ${r.grandPrixName}',
                        subtitle: '${r.circuitName} • ${r.formattedWeekendDate}',
                        status: MotoGpSchedule.statusForRound(r, now),
                      ),
                    )
                    .toList(),
                selectedRound: _selectedMotoRound,
                onSelected: (round) {
                  setState(() {
                    _selectedMotoRound = round;
                    _showAllMotoTiming = false;
                  });
                },
              ),
              child: Text(
                'See All (${MotoGpSchedule.allRounds.length}) →',
                style: AppTextStyles.labelSm(
                  color: palette.linkAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 32,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: MotoGpSchedule.allRounds.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              final r = MotoGpSchedule.allRounds[index];
              final isSelected = r.roundNumber == selectedRound.roundNumber;
              return GestureDetector(
                onTap: () => setState(() {
                  _selectedMotoRound = r.roundNumber;
                  _showAllMotoTiming = false;
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.motoGpOrange
                        : palette.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.motoGpOrange
                          : palette.border,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'R${r.roundNumber.toString().padLeft(2, '0')} • ${r.grandPrixName.replaceAll(' Grand Prix', '').replaceAll('Grand Prix of the ', '')}',
                    style: AppTextStyles.labelSm(
                      color: isSelected
                          ? Colors.white
                          : palette.textSecondary,
                      fontWeight: FontWeight.w600,
                    ).copyWith(fontSize: 10.5),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        _SessionTypeSwitcher(
          isSprintSelected: _motoSprintSelected,
          hasSprint: true,
          sprintLabel: 'Sprint',
          accentColor: AppColors.motoGpOrange,
          onChanged: (isSprint) {
            setState(() {
              _motoSprintSelected = isSprint;
              _showAllMotoTiming = false;
            });
          },
        ),
        const SizedBox(height: 10),
        if (motoRows.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.border),
            ),
            child: Text(
              'Belum ada klasemen hasil untuk ${selectedRound.grandPrixName} (${selectedRound.formattedWeekendDate}).',
              style: AppTextStyles.bodySm(color: palette.textSecondary),
            ),
          )
        else
          Material(
            color: palette.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: palette.border),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.motoGpOrange.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color:
                                AppColors.motoGpOrange.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          _motoSprintSelected ? 'SPRINT' : 'RACE',
                          style: AppTextStyles.telemetrySm(
                            color: AppColors.motoGpOrange,
                          ).copyWith(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${selectedRound.roundLabel} • ${selectedRound.grandPrixName.toUpperCase()}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSm(
                            color: palette.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (motoRows.length > 10) ...[
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () => setState(
                            () => _showAllMotoTiming = !_showAllMotoTiming,
                          ),
                          child: Text(
                            _showAllMotoTiming
                                ? 'Top 10'
                                : 'See All (${motoRows.length})',
                            style: AppTextStyles.labelSm(
                              color: palette.linkAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Divider(height: 1, color: palette.border),
                ...List.generate(visibleMotoRows.length, (i) {
                  final row = visibleMotoRows[i];
                  final isLast = i == visibleMotoRows.length - 1;
                  final (frontTire, rearTire) = MotoGpSchedule.tirePairForRound(
                    roundNumber: selectedRound.roundNumber,
                    position: row.position,
                    isSprint: _motoSprintSelected,
                  );
                  final showPts =
                      row.points.isNotEmpty && row.points != '+0';

                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      border: isLast
                          ? null
                          : Border(
                              bottom: BorderSide(
                                color: palette.border,
                              ),
                            ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          child: Text(
                            row.position.toString().padLeft(2, '0'),
                            style: AppTextStyles.titleSm(
                              color: row.position == 1
                                  ? (palette.isLight
                                      ? const Color(0xFFB45309)
                                      : AppColors.metallicGold)
                                  : palette.textSecondary,
                            ).copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 3,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Color(row.teamColorValue),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                row.riderName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleSm(
                                  color: palette.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  _MotoClassificationTires(
                                    front: frontTire,
                                    rear: rearTire,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      row.isDnf && row.statusReason.isNotEmpty
                                          ? '${row.teamName} • ${row.statusReason}'
                                          : row.teamName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.bodySm(
                                        color: row.isDnf
                                            ? AppColors.error
                                            : palette.textSecondary,
                                      ).copyWith(fontSize: 10.8),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _GapOrStatusBadge(
                              gap: row.gap,
                              isLeader: row.position == 1,
                              isDnf: row.isDnf,
                              isLapped: false,
                            ),
                            if (showPts) ...[
                              const SizedBox(height: 2),
                              Text(
                                '${row.points} PTS',
                                style: AppTextStyles.telemetrySm(
                                  color: _motoSprintSelected
                                      ? AppColors.motoGpOrange
                                      : palette.textMuted,
                                ).copyWith(
                                  fontSize: 9.5,
                                  fontWeight: _motoSprintSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  );
                }),
                const _TireMiniLegendBar(isF1: false),
                if (motoRows.length > 10)
                  InkWell(
                    onTap: () => setState(
                      () => _showAllMotoTiming = !_showAllMotoTiming,
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: palette.border),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _showAllMotoTiming
                            ? 'Show Top 10'
                            : 'See All ${motoRows.length} Riders',
                        style: AppTextStyles.labelSm(
                          color: palette.linkAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (motoIncidents.isNotEmpty) ...[
          const SizedBox(height: 14),
          _RaceIncidentsCard(events: motoIncidents),
        ],
      ],
    );
  }

  // ==================== YOUTUBE OFFICIAL HIGHLIGHTS ====================

  Widget _buildHighlightsSection(Color activeAccent) {
    final future = _isF1Selected ? _f1HighlightsFuture : _motoHighlightsFuture;
    final channelUrl = _isF1Selected
        ? YouTubeHighlightsService.f1ChannelUrl
        : YouTubeHighlightsService.motoGpChannelUrl;

    return FutureBuilder<List<HighlightVideo>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            height: 196,
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: activeAccent,
              ),
            ),
          );
        }

        final videos = snapshot.data;
        if (videos == null || videos.isEmpty) {
          final palette = PitWallPalette.of(context);
          return Material(
            color: palette.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: palette.border),
            ),
            child: InkWell(
              onTap: () => _openExternalUrl(channelUrl),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: activeAccent.withValues(alpha: 0.16),
                      ),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        color: activeAccent,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isF1Selected
                                ? 'Watch Official Formula 1 Highlights'
                                : 'Watch Official MotoGP Highlights',
                            style: AppTextStyles.titleSm(
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Open official YouTube channel',
                            style: AppTextStyles.bodySm(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.open_in_new_rounded,
                      color: palette.textSecondary,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return SizedBox(
          height: 204,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: videos.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final video = videos[index];
              return _HighlightVideoCard(
                video: video,
                accentColor: activeAccent,
                onTap: () => _openExternalUrl(video.videoUrl),
              );
            },
          ),
        );
      },
    );
  }
}

class _OffSeasonHeroCard extends StatelessWidget {
  final String seriesLabel;
  final String badgeText;
  final String title;
  final String subtitle;
  final String primaryLabel;
  final String secondaryLabel;
  final Color accentColor;
  final VoidCallback? onPrimaryTap;
  final VoidCallback? onSecondaryTap;

  const _OffSeasonHeroCard({
    required this.seriesLabel,
    required this.badgeText,
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.accentColor,
    this.onPrimaryTap,
    this.onSecondaryTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentColor.withValues(alpha: 0.45)),
        boxShadow: palette.cardShadow,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accentColor.withValues(alpha: palette.isLight ? 0.12 : 0.2),
            palette.surface,
            palette.surface,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  '$seriesLabel • $badgeText',
                  style: AppTextStyles.labelSm(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: 9.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.rajdhani(
              color: palette.textPrimary,
              fontSize: 30,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: AppTextStyles.bodySm(color: palette.textSecondary)
                .copyWith(height: 1.45),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: onPrimaryTap,
                    icon: const Icon(Icons.emoji_events_rounded, size: 17),
                    label: Text(
                      primaryLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelMd(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 38,
            child: OutlinedButton.icon(
              onPressed: onSecondaryTap,
              icon: const Icon(Icons.timer_outlined, size: 15),
              label: Text(
                secondaryLabel,
                style: AppTextStyles.labelSm(
                  color: palette.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.textPrimary,
                side: BorderSide(color: palette.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SeasonArchiveCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String raceName;
  final String circuitLocation;
  final String flagQuery;
  final Color accentColor;
  final VoidCallback? onBrowseCalendar;

  const _SeasonArchiveCard({
    required this.title,
    required this.subtitle,
    required this.raceName,
    required this.circuitLocation,
    required this.flagQuery,
    required this.accentColor,
    this.onBrowseCalendar,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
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
              Text(
                title,
                style: AppTextStyles.labelSm(
                  color: palette.textPrimary,
                  fontWeight: FontWeight.w700,
                ).copyWith(letterSpacing: 0.7),
              ),
              GestureDetector(
                onTap: onBrowseCalendar,
                child: Text(
                  'All Rounds →',
                  style: AppTextStyles.labelSm(
                    color: palette.linkAccent,
                    fontWeight: FontWeight.w600,
                  ).copyWith(fontSize: 10.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              CountryFlag(
                countryOrQuery: flagQuery,
                width: 26,
                height: 18,
                borderRadius: 4,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      raceName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSm(
                        color: palette.textPrimary,
                      ),
                    ),
                    Text(
                      '$circuitLocation • $subtitle',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySm(
                        color: palette.textSecondary,
                      ).copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  'DONE',
                  style: AppTextStyles.labelSm(
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: 9.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekendSession {
  final String name;
  final String dayTime;
  final String status; // 'DONE' | 'LIVE' | 'UPCOMING'
  final bool isMainRace;

  const _WeekendSession({
    required this.name,
    required this.dayTime,
    required this.status,
    this.isMainRace = false,
  });
}

class _ActiveEventHeaderCard extends StatelessWidget {
  final String seriesLabel;
  final String round;
  final String raceName;
  final String circuitName;
  final String location;
  final String flagQuery;
  final String statusLabel;
  final bool isLive;
  final Animation<double> pulseController;
  final String days;
  final String hours;
  final String mins;
  final Color accentColor;
  final Color badgeBg;
  final Color badgeText;
  final Widget? actionButton;

  const _ActiveEventHeaderCard({
    required this.seriesLabel,
    required this.round,
    required this.raceName,
    required this.circuitName,
    required this.location,
    required this.flagQuery,
    required this.statusLabel,
    required this.isLive,
    required this.pulseController,
    required this.days,
    required this.hours,
    required this.mins,
    required this.accentColor,
    required this.badgeBg,
    required this.badgeText,
    this.actionButton,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.45),
        ),
        boxShadow: palette.cardShadow,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accentColor.withValues(alpha: palette.isLight ? 0.1 : 0.14),
            palette.surface,
            palette.surface,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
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
                  '$seriesLabel • $round',
                  style: AppTextStyles.labelSm(
                    color: accentColor,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: 10),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: isLive
                      ? AppColors.f1Red.withValues(alpha: 0.16)
                      : palette.surfaceElevated,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isLive
                        ? AppColors.f1Red.withValues(alpha: 0.6)
                        : palette.border,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isLive) ...[
                      FadeTransition(
                        opacity: pulseController,
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.f1Red,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                    ],
                    Text(
                      statusLabel,
                      style: AppTextStyles.labelSm(
                        color: isLive ? AppColors.f1Red : palette.textPrimary,
                        fontWeight: FontWeight.w700,
                      ).copyWith(fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CountryFlag(
                countryOrQuery: flagQuery,
                width: 30,
                height: 20,
                borderRadius: 4,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  raceName.toUpperCase(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.rajdhani(
                    color: palette.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$circuitName • $location',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySm(color: palette.textSecondary),
          ),
          const SizedBox(height: 14),
          // Countdown Row
          Row(
            children: [
              Expanded(
                child: _CountdownUnitBox(
                  value: days,
                  label: 'DAYS',
                  accentColor: accentColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CountdownUnitBox(
                  value: hours,
                  label: 'HOURS',
                  accentColor: accentColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CountdownUnitBox(
                  value: mins,
                  label: 'MINS',
                  accentColor: accentColor,
                ),
              ),
            ],
          ),
          if (actionButton != null) ...[
            const SizedBox(height: 14),
            actionButton!,
          ],
        ],
      ),
    );
  }
}

class _CountdownUnitBox extends StatelessWidget {
  final String value;
  final String label;
  final Color accentColor;

  const _CountdownUnitBox({
    required this.value,
    required this.label,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.rajdhani(
              color: palette.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.0,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.labelSm(
              color: accentColor,
              fontWeight: FontWeight.w600,
            ).copyWith(fontSize: 9.5),
          ),
        ],
      ),
    );
  }
}

class _WeekendScheduleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<_WeekendSession> sessions;
  final Color accentColor;

  const _WeekendScheduleCard({
    required this.title,
    required this.subtitle,
    required this.sessions,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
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
              Text(
                title,
                style: AppTextStyles.labelSm(
                  color: palette.textPrimary,
                  fontWeight: FontWeight.w700,
                ).copyWith(letterSpacing: 0.7),
              ),
              Text(
                subtitle,
                style: AppTextStyles.telemetrySm(
                  color: palette.textSecondary,
                ).copyWith(fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...List.generate(sessions.length, (i) {
            final s = sessions[i];
            final isLast = i == sessions.length - 1;
            final isDone = s.status == 'DONE';
            final isLive = s.status == 'LIVE';

            final Color badgeColor;
            final Color badgeTextColor;
            if (isLive) {
              badgeColor = accentColor;
              badgeTextColor = Colors.white;
            } else if (isDone) {
              badgeColor = AppColors.success.withValues(alpha: 0.14);
              badgeTextColor = AppColors.success;
            } else {
              badgeColor = palette.surfaceLow;
              badgeTextColor = palette.textSecondary;
            }

            return Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                border: isLast
                    ? null
                    : Border(
                        bottom: BorderSide(
                          color: palette.border,
                        ),
                      ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: s.isMainRace
                          ? accentColor
                          : (isDone ? AppColors.success : palette.textMuted),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyMd(
                            color: s.isMainRace
                                ? palette.textPrimary
                                : palette.textPrimary.withValues(alpha: 0.9),
                          ).copyWith(
                            fontWeight: s.isMainRace
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          s.dayTime,
                          style: AppTextStyles.telemetrySm(
                            color: palette.textSecondary,
                          ).copyWith(fontSize: 10.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(999),
                      border: isLive
                          ? null
                          : Border.all(
                              color: isDone
                                  ? AppColors.success.withValues(alpha: 0.4)
                                  : palette.border,
                            ),
                    ),
                    child: Text(
                      s.status,
                      style: AppTextStyles.labelSm(
                        color: badgeTextColor,
                        fontWeight: FontWeight.w700,
                      ).copyWith(fontSize: 9.5),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _TrackSnapshotCard extends StatelessWidget {
  final CircuitInfo circuit;
  final Color accentColor;
  final VoidCallback onTap;

  const _TrackSnapshotCard({
    required this.circuit,
    required this.accentColor,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'TRACK SNAPSHOT',
                    style: AppTextStyles.labelSm(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.w700,
                    ).copyWith(letterSpacing: 0.7),
                  ),
                  Text(
                    'Track Guide →',
                    style: AppTextStyles.labelSm(
                      color: palette.linkAccent,
                      fontWeight: FontWeight.w600,
                    ).copyWith(fontSize: 10.5),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 106,
                    child: CircuitVisual(
                      circuit: circuit,
                      accentColor: accentColor,
                      height: 76,
                      borderRadius: 12,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          circuit.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleSm(
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniTrackStat(
                                label: 'LENGTH',
                                value: circuit.lengthKm,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _MiniTrackStat(
                                label: 'TURNS',
                                value: '${circuit.turns}',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniTrackStat(
                                label: 'LAPS',
                                value: '${circuit.laps}',
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _MiniTrackStat(
                                label: 'RECORD',
                                value: circuit.lapRecord,
                                valueColor: AppColors.metallicGold,
                              ),
                            ),
                          ],
                        ),
                      ],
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

class _MiniTrackStat extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _MiniTrackStat({
    required this.label,
    required this.value,
    this.valueColor = AppColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final resolvedValueColor =
        valueColor == AppColors.textPrimary ? palette.textPrimary : valueColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.labelSm(
              color: palette.textMuted,
            ).copyWith(fontSize: 8.5),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.telemetrySm(color: resolvedValueColor)
                .copyWith(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Text(
      title,
      style: AppTextStyles.headlineSm(color: palette.textPrimary),
    );
  }
}

class _WeatherTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  const _WeatherTile({
    required this.icon,
    required this.label,
    required this.value,
    this.accent = AppColors.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final resolvedAccent =
        accent == AppColors.textSecondary ? palette.textSecondary : accent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: resolvedAccent),
              const SizedBox(width: 4),
              Text(
                label,
                style: AppTextStyles.labelSm(
                  color: palette.textMuted,
                ).copyWith(fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.telemetrySm(color: palette.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _FlagDot extends StatelessWidget {
  final String flag;
  const _FlagDot({required this.flag});

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    Color color = palette.textSecondary;
    if (flag.contains('GREEN')) {
      color = AppColors.success;
    } else if (flag.contains('YELLOW')) {
      color = AppColors.metallicGold;
    } else if (flag.contains('RED')) {
      color = AppColors.f1Red;
    } else if (flag.contains('BLUE')) {
      color = AppColors.primary;
    } else if (flag.contains('CHEQUERED')) {
      color = palette.textPrimary;
    }

    return Container(
      margin: const EdgeInsets.only(top: 5),
      width: 8,
      height: 8,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _BroadcastChannel {
  final String name;
  final String subtitle;
  final String url;
  final Color accent;

  const _BroadcastChannel({
    required this.name,
    required this.subtitle,
    required this.url,
    required this.accent,
  });
}

class _BroadcastCard extends StatelessWidget {
  final _BroadcastChannel channel;
  final VoidCallback onTap;

  const _BroadcastCard({
    required this.channel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Material(
      color: palette.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: palette.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: channel.accent,
                    ),
                  ),
                  Icon(
                    Icons.open_in_new_rounded,
                    color: palette.textMuted,
                    size: 14,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                channel.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleSm(color: palette.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                channel.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelSm(
                  color: palette.textSecondary,
                  fontWeight: FontWeight.w400,
                ).copyWith(fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightVideoCard extends StatelessWidget {
  final HighlightVideo video;
  final Color accentColor;
  final VoidCallback onTap;

  const _HighlightVideoCard({
    required this.video,
    required this.accentColor,
    required this.onTap,
  });

  Widget _fallbackThumb(PitWallPalette palette) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accentColor.withValues(alpha: 0.35),
            palette.surfaceElevated,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.ondemand_video_rounded,
          color: accentColor,
          size: 36,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return SizedBox(
      width: 236,
      child: Material(
        color: palette.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.border),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 120,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (video.thumbnailUrl.isNotEmpty)
                      Image.network(
                        video.thumbnailUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _fallbackThumb(palette),
                      )
                    else
                      _fallbackThumb(palette),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.65),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withValues(alpha: 0.72),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          video.timeAgo,
                          style: AppTextStyles.telemetrySm(
                            color: Colors.white,
                          ).copyWith(fontSize: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Text(
                    video.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleSm(color: palette.textPrimary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GapOrStatusBadge extends StatelessWidget {
  final String gap;
  final bool isLeader;
  final bool isDnf;
  final bool isLapped;

  const _GapOrStatusBadge({
    required this.gap,
    required this.isLeader,
    required this.isDnf,
    required this.isLapped,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    if (isDnf) {
      final isYellow = gap == 'DNS';
      final color = isYellow ? AppColors.metallicGold : AppColors.error;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Text(
          gap,
          style: AppTextStyles.telemetrySm(color: color)
              .copyWith(fontSize: 10.5, fontWeight: FontWeight.w700),
        ),
      );
    }

    if (isLapped) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: palette.surfaceElevated,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: palette.border),
        ),
        child: Text(
          gap,
          style: AppTextStyles.telemetrySm(color: palette.textSecondary)
              .copyWith(fontSize: 10.5),
        ),
      );
    }

    return Text(
      gap,
      style: AppTextStyles.telemetrySm(
        color: isLeader ? AppColors.success : palette.textPrimary,
      ).copyWith(fontWeight: isLeader ? FontWeight.w700 : FontWeight.w500),
    );
  }
}

class _RaceIncidentsCard extends StatelessWidget {
  final List<RaceIncidentEvent> events;

  const _RaceIncidentsCard({required this.events});

  Color _badgeColor(String severity) {
    switch (severity) {
      case 'safety_car':
      case 'vsc':
      case 'penalty':
        return AppColors.metallicGold;
      case 'dnf':
        return AppColors.error;
      case 'fastest_lap':
        return const Color(0xFFA855F7);
      default:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final visible = events.take(6).toList();
    return Container(
      padding: const EdgeInsets.all(14),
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
              const Icon(
                Icons.timeline_rounded,
                color: AppColors.metallicGold,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                'RACE INCIDENTS & KEY EVENTS',
                style: AppTextStyles.labelSm(
                  color: palette.textPrimary,
                  fontWeight: FontWeight.w700,
                ).copyWith(letterSpacing: 0.7),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(visible.length, (i) {
            final ev = visible[i];
            final isLast = i == visible.length - 1;
            final color = _badgeColor(ev.severity);
            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: palette.surfaceLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: color.withValues(alpha: 0.5)),
                      ),
                      child: Text(
                        ev.badge,
                        style: AppTextStyles.telemetrySm(color: color)
                            .copyWith(fontSize: 9.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ev.title,
                      style: AppTextStyles.titleSm(
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ev.detail,
                      style: AppTextStyles.bodySm(
                        color: palette.textSecondary,
                      ).copyWith(height: 1.4),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Pill segmented switcher untuk berpindah antara Main Race dan Sprint.
class _SessionTypeSwitcher extends StatelessWidget {
  final bool isSprintSelected;
  final bool hasSprint;
  final String sprintLabel;
  final Color accentColor;
  final String? noSprintHint;
  final ValueChanged<bool> onChanged;

  const _SessionTypeSwitcher({
    required this.isSprintSelected,
    required this.hasSprint,
    required this.sprintLabel,
    required this.accentColor,
    this.noSprintHint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);

    if (!hasSprint) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Main Race',
                style: AppTextStyles.labelSm(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ).copyWith(fontSize: 11),
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              Icons.info_outline_rounded,
              size: 13,
              color: palette.textMuted,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                noSprintHint ?? 'No Sprint on this weekend',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySm(
                  color: palette.textMuted,
                ).copyWith(fontSize: 11),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(false),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 7.5),
                decoration: BoxDecoration(
                  color: !isSprintSelected ? accentColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Main Race',
                  style: AppTextStyles.labelSm(
                    color: !isSprintSelected
                        ? Colors.white
                        : palette.textSecondary,
                    fontWeight:
                        !isSprintSelected ? FontWeight.w700 : FontWeight.w500,
                  ).copyWith(fontSize: 11.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(true),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 7.5),
                decoration: BoxDecoration(
                  color: isSprintSelected ? accentColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bolt_rounded,
                      size: 13,
                      color: isSprintSelected
                          ? Colors.white
                          : accentColor,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      sprintLabel,
                      style: AppTextStyles.labelSm(
                        color: isSprintSelected
                            ? Colors.white
                            : palette.textSecondary,
                        fontWeight: isSprintSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ).copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Color _tireSidewallColor(
  String code, {
  required bool isF1,
  required bool isLight,
}) {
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

class _MiniTireSidewall extends StatelessWidget {
  final String code;
  final bool isF1;

  const _MiniTireSidewall({
    required this.code,
    required this.isF1,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final ring = _tireSidewallColor(
      code,
      isF1: isF1,
      isLight: palette.isLight,
    );
    final textColor =
        (code.toUpperCase() == 'H' && isF1) ? Colors.white : ring;

    return Container(
      width: 17,
      height: 17,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF111827),
        border: Border.all(color: ring, width: 1.9),
      ),
      child: Text(
        code.toUpperCase(),
        style: GoogleFonts.rajdhani(
          color: textColor,
          fontSize: 9.8,
          fontWeight: FontWeight.w800,
          height: 1.0,
        ),
      ),
    );
  }
}

class _F1ClassificationTires extends StatelessWidget {
  final List<String> compounds;

  const _F1ClassificationTires({required this.compounds});

  @override
  Widget build(BuildContext context) {
    if (compounds.isEmpty) return const SizedBox.shrink();
    final palette = PitWallPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < compounds.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.5),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 9,
                  color: palette.textMuted,
                ),
              ),
            _MiniTireSidewall(code: compounds[i], isF1: true),
          ],
        ],
      ),
    );
  }
}

class _MotoClassificationTires extends StatelessWidget {
  final String front;
  final String rear;

  const _MotoClassificationTires({
    required this.front,
    required this.rear,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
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
            ).copyWith(fontSize: 8.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 2.5),
          _MiniTireSidewall(code: front, isF1: false),
          const SizedBox(width: 4),
          Text(
            'R',
            style: AppTextStyles.telemetrySm(
              color: palette.textMuted,
            ).copyWith(fontSize: 8.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 2.5),
          _MiniTireSidewall(code: rear, isF1: false),
        ],
      ),
    );
  }
}

/// Legenda mini 1 baris di footer tabel klasifikasi agar arti huruf ban jelas.
class _TireMiniLegendBar extends StatelessWidget {
  final bool isF1;

  const _TireMiniLegendBar({required this.isF1});

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final legend = isF1
        ? 'Pirelli: S Soft • M Med • H Hard • I Inter • W Wet'
        : 'Michelin (F/R): S Soft • M Med • H Hard • W Wet';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.tire_repair_rounded,
            size: 12,
            color: palette.textMuted,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              legend,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.telemetrySm(
                color: palette.textMuted,
              ).copyWith(fontSize: 9.5),
            ),
          ),
        ],
      ),
    );
  }
}
