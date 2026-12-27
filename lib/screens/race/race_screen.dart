import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../models/race_event.dart';
import '../../models/standing_entry.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/firestore_service.dart';
import '../../services/jolpica_f1_service.dart';
import '../../services/openf1_service.dart';
import '../../services/youtube_highlights_service.dart';
import '../../widgets/series_toggle.dart';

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
  bool _showAllTiming = false;
  bool _isLoadingTelemetry = true;
  bool _isRefreshingTelemetry = false;
  OpenF1RaceCenterData? _openF1Data;
  Timer? _liveRefreshTimer;

  late final AnimationController _pulseController;
  late final Future<List<RaceEvent>> _f1ScheduleFuture;
  late final Future<List<StandingEntry>> _f1DriversFuture;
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
      name: 'SPOTV',
      subtitle: 'Asia Live',
      url: 'https://www.spotvnow.com/',
      accent: Color(0xFF1D63FF),
    ),
    _BroadcastChannel(
      name: 'VideoPass',
      subtitle: 'Official MotoGP',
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

    _f1ScheduleFuture = JolpicaF1Service.instance.getCurrentSchedule();
    _f1DriversFuture = JolpicaF1Service.instance.getDriverStandings();
    _f1HighlightsFuture = YouTubeHighlightsService.instance.getHighlights(
      isF1: true,
    );
    _motoHighlightsFuture = YouTubeHighlightsService.instance.getHighlights(
      isF1: false,
    );

    _loadOpenF1Telemetry();
  }

  @override
  void dispose() {
    _liveRefreshTimer?.cancel();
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
    final activeAccent =
        _isF1Selected ? AppColors.f1Red : AppColors.motoGpOrange;
    final broadcasts = _isF1Selected ? _f1Broadcasts : _motoBroadcasts;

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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'RACE CENTER',
                            style: GoogleFonts.rajdhani(
                              color: AppColors.textPrimary,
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
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Material(
                        color: AppColors.surfaceElevated,
                        shape: CircleBorder(
                          side: BorderSide(
                            color: activeAccent.withValues(alpha: 0.65),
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

                        // SECTION 1: Live PitWall Telemetry (F1) / MotoGP Race Hub
                        if (_isF1Selected)
                          _buildF1TelemetrySection()
                        else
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
                                  color: AppColors.onPrimaryContainer,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _buildHighlightsSection(activeAccent),

                        const SizedBox(height: 22),

                        // SECTION 4: Quick Series Hub Navigation
                        const _SectionTitle(title: 'SERIES HUB'),
                        const SizedBox(height: 10),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _isF1Selected
                                    ? FutureBuilder<List<RaceEvent>>(
                                        future: _f1ScheduleFuture,
                                        builder: (context, snapshot) {
                                          final count = snapshot.data?.length;
                                          final subtitle =
                                              (count != null && count > 0)
                                                  ? '$count Grands Prix'
                                                  : '24 Grands Prix';
                                          return _HubGridCard(
                                            icon: Icons.flag_outlined,
                                            title: 'Races & Results',
                                            subtitle: subtitle,
                                            accentColor: activeAccent,
                                            onTap: widget.onOpenCalendar,
                                          );
                                        },
                                      )
                                    : _HubGridCard(
                                        icon: Icons.flag_outlined,
                                        title: 'Races & Results',
                                        subtitle: '22 Grands Prix',
                                        accentColor: activeAccent,
                                        onTap: widget.onOpenCalendar,
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _HubGridCard(
                                  icon: Icons.leaderboard_outlined,
                                  title: 'Standings',
                                  subtitle: _isF1Selected
                                      ? 'Drivers & Teams'
                                      : 'Riders & Teams',
                                  accentColor: activeAccent,
                                  onTap: widget.onOpenStandings,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _isF1Selected
                                    ? FutureBuilder<List<StandingEntry>>(
                                        future: _f1DriversFuture,
                                        builder: (context, snapshot) {
                                          final count = snapshot.data?.length;
                                          final subtitle =
                                              (count != null && count > 0)
                                                  ? '$count Grid Profiles'
                                                  : '20 Grid Profiles';
                                          return _HubGridCard(
                                            icon: Icons
                                                .sports_motorsports_outlined,
                                            title: 'Active Drivers',
                                            subtitle: subtitle,
                                            accentColor: activeAccent,
                                            onTap: widget.onOpenStandings,
                                          );
                                        },
                                      )
                                    : _HubGridCard(
                                        icon:
                                            Icons.sports_motorsports_outlined,
                                        title: 'Active Riders',
                                        subtitle: '22 Grid Riders',
                                        accentColor: activeAccent,
                                        onTap: widget.onOpenStandings,
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _HubGridCard(
                                  icon: Icons.emoji_events_outlined,
                                  title: 'Legends',
                                  subtitle: 'Hall of Champions',
                                  accentColor: activeAccent,
                                  onTap: widget.onOpenStandings,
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
            ),
          ),
        ],
      ),
    );
  }

  // ==================== F1 LIVE PITWALL TELEMETRY ====================

  Widget _buildF1TelemetrySection() {
    if (_isLoadingTelemetry) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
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
              style: AppTextStyles.bodySm(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    final data = _openF1Data;
    if (data == null) {
      return _buildF1TelemetryFallback();
    }

    final session = data.session;
    final weather = data.weather;
    final rows = data.timingRows;
    final visibleRows =
        _showAllTiming || rows.length <= 10 ? rows : rows.sublist(0, 10);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Session Header Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: session.isLive
                  ? AppColors.f1Red.withValues(alpha: 0.6)
                  : AppColors.border,
            ),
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
                                  color: AppColors.textSecondary,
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
                            color: AppColors.textPrimary,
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
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Material(
                    color: AppColors.surfaceElevated,
                    shape: const CircleBorder(
                      side: BorderSide(color: AppColors.border),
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
                            : const Icon(
                                Icons.refresh_rounded,
                                color: AppColors.textPrimary,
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
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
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
                        color: AppColors.textSecondary,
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
                                color: AppColors.textPrimary,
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

        // Timing Tower
        if (visibleRows.isNotEmpty) ...[
          const SizedBox(height: 12),
          Material(
            color: AppColors.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.border),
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
                            color: AppColors.textMuted,
                          ).copyWith(fontSize: 10),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'DRIVER',
                          style: AppTextStyles.labelSm(
                            color: AppColors.textMuted,
                          ).copyWith(fontSize: 10),
                        ),
                      ),
                      Text(
                        'GAP / INT',
                        style: AppTextStyles.labelSm(
                          color: AppColors.textMuted,
                        ).copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                ...List.generate(visibleRows.length, (i) {
                  final row = visibleRows[i];
                  final isLast = i == visibleRows.length - 1;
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
                                color: AppColors.border.withValues(alpha: 0.6),
                              ),
                            ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 26,
                          child: Text(
                            row.position.toString().padLeft(2, '0'),
                            style: AppTextStyles.titleSm(
                              color: row.position == 1
                                  ? AppColors.metallicGold
                                  : AppColors.textSecondary,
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
                          height: 22,
                          decoration: BoxDecoration(
                            color: Color(row.teamColorValue),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 44,
                          child: Text(
                            row.code,
                            style: AppTextStyles.titleMd(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            row.teamName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySm(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          row.gapLabel,
                          style: AppTextStyles.telemetrySm(
                            color: row.position == 1
                                ? AppColors.success
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                if (rows.length > 10)
                  InkWell(
                    onTap: () =>
                        setState(() => _showAllTiming = !_showAllTiming),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: AppColors.border),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _showAllTiming
                            ? 'Show Top 10'
                            : 'Show All ${rows.length} Drivers',
                        style: AppTextStyles.labelSm(
                          color: AppColors.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSessionStatusBadge(bool isLive) {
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
                color: AppColors.onF1RedContainer,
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
        color: AppColors.surfaceHighest,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.outline),
      ),
      child: Text(
        'LAST SESSION',
        style: AppTextStyles.labelSm(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ).copyWith(fontSize: 10),
      ),
    );
  }

  Widget _buildF1TelemetryFallback() {
    const podiumData = [
      {'pos': 'P1', 'name': 'C. Leclerc', 'time': '1:28:42.1'},
      {'pos': 'P2', 'name': 'L. Norris', 'time': '+2.418s'},
      {'pos': 'P3', 'name': 'O. Piastri', 'time': '+6.105s'},
    ];

    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'LATEST PODIUM • DUTCH GP',
                style: AppTextStyles.labelMd(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton.icon(
                onPressed: () => _loadOpenF1Telemetry(forceRefresh: true),
                icon: const Icon(Icons.refresh_rounded, size: 15),
                label: Text(
                  'Retry Live',
                  style: AppTextStyles.labelSm(
                    color: AppColors.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(podiumData.length, (index) {
              final entry = podiumData[index];
              final isWinner = index == 0;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index == 2 ? 0 : 8),
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLow,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isWinner
                          ? AppColors.metallicGold.withValues(alpha: 0.7)
                          : AppColors.border,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry['pos']!,
                        style: AppTextStyles.titleSm(
                          color: isWinner
                              ? AppColors.metallicGold
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        entry['name']!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelMd(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        entry['time']!,
                        style: AppTextStyles.telemetrySm(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ==================== MOTOGP RACE HUB ====================

  Widget _buildMotoGpHubSection() {
    Widget buildCard(RaceEvent? nextRace) {
      final round = nextRace?.round ?? 'ROUND 01';
      final name = nextRace?.name ?? 'Thailand Grand Prix';
      final circuit = nextRace?.circuit ?? "Chang Int'l Circuit, Buriram";
      final date = nextRace?.date ?? '28 FEB–02 MAR';
      final time = nextRace?.time ?? '15:00 WIB';

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.motoGpOrange.withValues(alpha: 0.5),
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
                    color: AppColors.motoGpOrangeContainer,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.motoGpOrange.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    'MOTOGP • $round',
                    style: AppTextStyles.labelSm(
                      color: AppColors.onMotoGpOrangeContainer,
                      fontWeight: FontWeight.w600,
                    ).copyWith(fontSize: 10),
                  ),
                ),
                Text(
                  '$date • $time',
                  style: AppTextStyles.telemetrySm(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.rajdhani(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              circuit,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySm(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                onPressed: () =>
                    _openExternalUrl('https://www.motogp.com/en/live-timing'),
                icon: const Icon(Icons.timer_outlined, size: 18),
                label: Text(
                  'MotoGP Live Timing',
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
          ],
        ),
      );
    }

    if (!FirebaseBootstrap.isInitialized) return buildCard(null);

    return StreamBuilder<List<RaceEvent>>(
      stream: FirestoreService.instance.watchRaces('motogp'),
      builder: (context, snapshot) {
        if (kDebugMode && snapshot.hasError) {
          debugPrint('[RaceScreen.motogp] Firestore error: ${snapshot.error}');
        }
        final races = snapshot.data;
        RaceEvent? next;
        if (races != null && races.isNotEmpty) {
          next = races.firstWhere(
            (r) => r.isNext,
            orElse: () => races.first,
          );
        }
        return buildCard(next);
      },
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
          return Material(
            color: AppColors.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.border),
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
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Open official YouTube channel',
                            style: AppTextStyles.bodySm(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.open_in_new_rounded,
                      color: AppColors.textSecondary,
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

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTextStyles.headlineSm(color: AppColors.textPrimary),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: accent),
              const SizedBox(width: 4),
              Text(
                label,
                style: AppTextStyles.labelSm(
                  color: AppColors.textMuted,
                ).copyWith(fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.telemetrySm(color: AppColors.textPrimary),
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
    Color color = AppColors.textSecondary;
    if (flag.contains('GREEN')) {
      color = AppColors.success;
    } else if (flag.contains('YELLOW')) {
      color = AppColors.metallicGold;
    } else if (flag.contains('RED')) {
      color = AppColors.f1Red;
    } else if (flag.contains('BLUE')) {
      color = AppColors.primary;
    } else if (flag.contains('CHEQUERED')) {
      color = AppColors.textPrimary;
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
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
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
                  const Icon(
                    Icons.open_in_new_rounded,
                    color: AppColors.textMuted,
                    size: 14,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                channel.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleSm(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                channel.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelSm(
                  color: AppColors.textSecondary,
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

  Widget _fallbackThumb() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accentColor.withValues(alpha: 0.35),
            AppColors.surfaceElevated,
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
    return SizedBox(
      width: 236,
      child: Material(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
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
                        errorBuilder: (_, _, _) => _fallbackThumb(),
                      )
                    else
                      _fallbackThumb(),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              AppColors.background.withValues(alpha: 0.65),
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
                          color: AppColors.background.withValues(alpha: 0.8),
                          border: Border.all(
                            color: AppColors.textPrimary.withValues(alpha: 0.8),
                          ),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: AppColors.textPrimary,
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
                          color: AppColors.background.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          video.timeAgo,
                          style: AppTextStyles.telemetrySm(
                            color: AppColors.textPrimary,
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
                    style: AppTextStyles.titleSm(color: AppColors.textPrimary),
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

class _HubGridCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final VoidCallback? onTap;

  const _HubGridCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    this.onTap,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentColor.withValues(alpha: 0.14),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(icon, color: accentColor, size: 19),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleMd(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySm(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
