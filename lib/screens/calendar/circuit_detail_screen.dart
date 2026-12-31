import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../../core/theme/app_theme.dart';
import '../../data/circuit_catalog.dart';
import '../../data/circuit_videos.dart';
import '../../data/motogp_schedule.dart';
import '../../services/jolpica_f1_service.dart';
import '../../widgets/circuit_image_card.dart';
import '../../widgets/country_flag.dart';

class CircuitDetailScreen extends StatefulWidget {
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
  State<CircuitDetailScreen> createState() => _CircuitDetailScreenState();
}

class _CircuitDetailScreenState extends State<CircuitDetailScreen> {
  Future<JolpicaRaceClassification?>? _f1ResultsFuture;
  Future<JolpicaRaceClassification?>? _f1SprintFuture;
  bool _sprintSelected = false;
  bool _showAllResults = false;

  late final List<CircuitVideo> _circuitVideos;
  int _selectedVideoIndex = 0;
  bool _isPlayingInApp = false;
  YoutubePlayerController? _ytController;

  int? _extractRoundNumber(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final match = RegExp(r'\d+').firstMatch(raw);
    return match != null ? int.tryParse(match.group(0)!) : null;
  }

  String get _f1SprintLookupHint =>
      '${widget.raceName ?? ''} ${widget.circuit.name} ${widget.circuit.location} ${widget.circuit.id}';

  @override
  void initState() {
    super.initState();
    final isF1 = widget.seriesLabel.toUpperCase() == 'F1';
    _circuitVideos = CircuitVideoCatalog.videosForCircuit(
      widget.circuit,
      isF1: isF1,
    );
    if (isF1) {
      final roundNum = _extractRoundNumber(widget.round);
      _f1ResultsFuture = JolpicaF1Service.instance.getRaceResultsByRound(
        round: roundNum,
      );
      if (JolpicaF1Service.isF1SprintWeekend(_f1SprintLookupHint)) {
        _f1SprintFuture = JolpicaF1Service.instance.getSprintResultsByRound(
          round: roundNum,
          raceNameHint: widget.raceName ?? widget.circuit.name,
        );
      }
    }
  }

  @override
  void dispose() {
    _ytController?.close();
    _ytController = null;
    super.dispose();
  }

  void _stopInAppPlayer() {
    _ytController?.close();
    _ytController = null;
    if (mounted) {
      setState(() => _isPlayingInApp = false);
    }
  }

  Future<void> _playVideo(CircuitVideo video) async {
    // Jangan pernah buka iframe error untuk video resmi yang membatasi embed
    if (!video.canEmbedInApp) {
      await _openExternalUrl(video.watchUrl);
      return;
    }

    if (_ytController == null) {
      _ytController = YoutubePlayerController.fromVideoId(
        videoId: video.youtubeId,
        autoPlay: true,
        params: const YoutubePlayerParams(
          showControls: true,
          mute: false,
          showFullscreenButton: true,
          strictRelatedVideos: true,
          playsInline: true,
        ),
      );
    } else {
      await _ytController!.loadVideoById(videoId: video.youtubeId);
    }

    if (mounted) {
      setState(() => _isPlayingInApp = true);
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
            content: Text('Tidak dapat membuka tautan YouTube.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka tautan YouTube.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final circuit = widget.circuit;
    final seriesLabel = widget.seriesLabel;
    final accentColor = widget.accentColor;
    final isF1 = seriesLabel.toUpperCase() == 'F1';
    final badgeBg =
        isF1 ? AppColors.f1RedContainer : AppColors.motoGpOrangeContainer;
    final badgeText =
        isF1 ? AppColors.onF1RedContainer : AppColors.onMotoGpOrangeContainer;

    final motoRound = !isF1
        ? (MotoGpSchedule.findByCircuitId(circuit.id) ??
            (_extractRoundNumber(widget.round) != null
                ? MotoGpSchedule.allRounds.firstWhere(
                    (r) => r.roundNumber == _extractRoundNumber(widget.round),
                    orElse: () => MotoGpSchedule.allRounds.first,
                  )
                : null))
        : null;
    final motoResults = motoRound != null
        ? (_sprintSelected
            ? MotoGpSchedule.sprintClassificationForRound(motoRound.roundNumber)
            : MotoGpSchedule.classificationForRound(motoRound.roundNumber))
        : const <MotoGpClassificationRow>[];

    final palette = PitWallPalette.of(context);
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
                          color: palette.surfaceLow,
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
                            'CIRCUIT DETAIL',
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
                                  accentColor.withValues(
                                    alpha: palette.isLight ? 0.08 : 0.14,
                                  ),
                                  palette.surface,
                                  palette.surface,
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
                                        widget.round != null
                                            ? '$seriesLabel • ${widget.round}'
                                            : seriesLabel,
                                        style: AppTextStyles.labelSm(
                                          color: badgeText,
                                          fontWeight: FontWeight.w600,
                                        ).copyWith(fontSize: 10),
                                      ),
                                    ),
                                    if (widget.raceDate != null &&
                                        widget.raceTime != null)
                                      Text(
                                        '${widget.raceDate} • ${widget.raceTime}',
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
                                  widget.raceName ?? circuit.name,
                                  style: GoogleFonts.rajdhani(
                                    color: palette.textPrimary,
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
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (widget.sprintTime != null &&
                                    widget.sprintTime!.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'Sprint: ${widget.sprintTime} • Main Race: ${widget.raceTime ?? '-'}',
                                    style: AppTextStyles.telemetrySm(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    if (circuit.nickname.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.metallicGold
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: AppColors.metallicGold
                                                .withValues(alpha: 0.45),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.auto_awesome_rounded,
                                              size: 12,
                                              color: AppColors.metallicGold,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              '"${circuit.nickname}"',
                                              style: AppTextStyles.labelSm(
                                                color: AppColors.metallicGold,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.surfaceElevated,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color: palette.border,
                                        ),
                                      ),
                                      child: Text(
                                        circuit.characterTag,
                                        style: AppTextStyles.labelSm(
                                          color: palette.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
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

                          const SizedBox(height: 14),

                          // TRACK TIRE ALLOCATION CARD (F1 Pirelli / MotoGP Michelin)
                          _TrackTireAllocationCard(
                            circuit: circuit,
                            isF1: isF1,
                            accentColor: accentColor,
                          ),

                          const SizedBox(height: 16),

                          // Track Overview & History
                          Container(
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
                                      height: 14,
                                      decoration: BoxDecoration(
                                        color: accentColor,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'TRACK OVERVIEW & HISTORY',
                                      style: AppTextStyles.labelSm(
                                        color: palette.textSecondary,
                                        fontWeight: FontWeight.w700,
                                      ).copyWith(letterSpacing: 0.7),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  circuit.description,
                                  style: AppTextStyles.bodyMd(
                                    color: palette.textPrimary
                                        .withValues(alpha: 0.92),
                                  ).copyWith(height: 1.62),
                                ),
                              ],
                            ),
                          ),

                          if (circuit.philosophy.isNotEmpty ||
                              circuit.iconicCorners.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: palette.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: accentColor.withValues(alpha: 0.35),
                                ),
                                boxShadow: palette.cardShadow,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 3,
                                        height: 14,
                                        decoration: BoxDecoration(
                                          color: accentColor,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'TRACK PHILOSOPHY & ICONIC CORNERS',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.labelSm(
                                            color: palette.textSecondary,
                                            fontWeight: FontWeight.w700,
                                          ).copyWith(letterSpacing: 0.7),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (circuit.philosophy.isNotEmpty) ...[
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
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border(
                                          left: BorderSide(
                                            color: accentColor,
                                            width: 3,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        circuit.philosophy,
                                        style: AppTextStyles.bodyMd(
                                          color: palette.textPrimary
                                              .withValues(alpha: 0.92),
                                        ).copyWith(height: 1.58),
                                      ),
                                    ),
                                  ],
                                  if (circuit.iconicCorners.isNotEmpty) ...[
                                    const SizedBox(height: 14),
                                    Text(
                                      'ICONIC CORNERS & OVERTAKING ZONES',
                                      style: AppTextStyles.telemetrySm(
                                        color: palette.textMuted,
                                      ).copyWith(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.7,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 7,
                                      runSpacing: 7,
                                      children: circuit.iconicCorners
                                          .map(
                                            (corner) => Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: accentColor.withValues(
                                                  alpha: 0.12,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                                border: Border.all(
                                                  color: accentColor.withValues(
                                                    alpha: 0.35,
                                                  ),
                                                ),
                                              ),
                                              child: Text(
                                                corner,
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
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 18),

                          // CIRCUIT REPLAY & ONBOARD VIDEO SECTION
                          _buildCircuitVideoSection(
                            circuit: circuit,
                            accentColor: accentColor,
                            isF1: isF1,
                          ),

                          const SizedBox(height: 18),

                          // RACE RESULTS & GAP FOR THIS CIRCUIT
                          if (isF1)
                            _buildF1ResultsSection(accentColor)
                          else
                            _buildMotoResultsSection(
                              motoResults,
                              accentColor,
                              motoRound: motoRound,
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

  Widget _buildCircuitVideoSection({
    required CircuitInfo circuit,
    required Color accentColor,
    required bool isF1,
  }) {
    if (_circuitVideos.isEmpty) return const SizedBox.shrink();
    final palette = PitWallPalette.of(context);
    final activeVideo = _circuitVideos[_selectedVideoIndex];

    return Container(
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
          // Section Header
          Row(
            children: [
              Container(
                width: 3,
                height: 14,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'CIRCUIT REPLAY & ONBOARD',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSm(
                    color: palette.textSecondary,
                    fontWeight: FontWeight.w700,
                  ).copyWith(letterSpacing: 0.7),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  activeVideo.isOnboard ? 'ONBOARD HD' : 'HD REPLAY',
                  style: AppTextStyles.telemetrySm(
                    color: accentColor,
                  ).copyWith(fontSize: 9.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 16:9 Video Player or Motorsport Thumbnail Preview
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: (_isPlayingInApp && _ytController != null)
                  ? YoutubePlayer(
                      controller: _ytController!,
                      aspectRatio: 16 / 9,
                    )
                  : GestureDetector(
                      onTap: () => _playVideo(activeVideo),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Background: HD YouTube Thumbnail or CircuitVisual fallback
                          if (activeVideo.hasYoutubeId)
                            Image.network(
                              activeVideo.thumbnailUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => _buildVideoFallbackBg(
                                circuit: circuit,
                                accentColor: accentColor,
                              ),
                            )
                          else
                            _buildVideoFallbackBg(
                              circuit: circuit,
                              accentColor: accentColor,
                            ),

                          // Dark Motorsport Gradient Overlay
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.35),
                                  Colors.black.withValues(alpha: 0.25),
                                  Colors.black.withValues(alpha: 0.88),
                                ],
                              ),
                            ),
                          ),

                          // Top Badges: Type + Duration
                          Positioned(
                            top: 10,
                            left: 10,
                            right: 10,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.65),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: accentColor.withValues(alpha: 0.7),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: accentColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        activeVideo.isOnboard
                                            ? 'ONBOARD LAP'
                                            : 'OFFICIAL YOUTUBE REPLAY',
                                        style: AppTextStyles.telemetrySm(
                                          color: Colors.white,
                                        ).copyWith(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.7),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    activeVideo.duration,
                                    style: AppTextStyles.telemetrySm(
                                      color: Colors.white,
                                    ).copyWith(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Center Motorsport Play Button
                          Center(
                            child: Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: accentColor.withValues(alpha: 0.92),
                                boxShadow: [
                                  BoxShadow(
                                    color: accentColor.withValues(alpha: 0.45),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 34,
                              ),
                            ),
                          ),

                          // Bottom Video Title & Channel
                          Positioned(
                            left: 12,
                            right: 12,
                            bottom: 10,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  activeVideo.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.titleSm(
                                    color: Colors.white,
                                  ).copyWith(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  activeVideo.canEmbedInApp
                                      ? (isF1
                                          ? 'Formula 1 Official • Tap to play'
                                          : 'MotoGP Official • Tap to play')
                                      : (isF1
                                          ? 'Formula 1 Official • Opens in YouTube'
                                          : 'MotoGP Official • Opens in YouTube'),
                                  style: AppTextStyles.bodySm(
                                    color: Colors.white.withValues(alpha: 0.78),
                                  ).copyWith(fontSize: 10.5),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),

          // Active Player Controls & Search All Clips Bar
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openExternalUrl(activeVideo.watchUrl),
                  icon: const Icon(Icons.play_circle_outline_rounded, size: 15),
                  label: const Text(
                    'Watch on YouTube',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.textPrimary,
                    side: BorderSide(
                      color: palette.border,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: AppTextStyles.labelSm(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.w600,
                    ).copyWith(fontSize: 11),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (_isPlayingInApp)
                TextButton.icon(
                  onPressed: _stopInAppPlayer,
                  icon: const Icon(Icons.close_rounded, size: 16),
                  label: const Text('Close'),
                  style: TextButton.styleFrom(
                    foregroundColor: palette.textSecondary,
                    backgroundColor: palette.surfaceLow,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                )
              else
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _openExternalUrl(
                      CircuitVideoCatalog.allClipsSearchUrl(
                        circuit,
                        isF1: isF1,
                      ),
                    ),
                    icon: const Icon(Icons.search_rounded, size: 15),
                    label: const Text(
                      'Search All Clips',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: palette.textSecondary,
                      backgroundColor: palette.surfaceLow,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 9,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: palette.border,
                        ),
                      ),
                      textStyle: AppTextStyles.labelSm(
                        color: palette.textSecondary,
                        fontWeight: FontWeight.w600,
                      ).copyWith(fontSize: 11),
                    ),
                  ),
                ),
            ],
          ),

          // 2-Video Selector Cards (Race Replay vs Onboard Lap)
          if (_circuitVideos.length > 1) ...[
            const SizedBox(height: 10),
            Row(
              children: List.generate(_circuitVideos.length, (i) {
                final v = _circuitVideos[i];
                final isSelected = i == _selectedVideoIndex;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: i == _circuitVideos.length - 1 ? 0 : 8,
                    ),
                    child: Material(
                      color: isSelected
                          ? accentColor.withValues(alpha: 0.14)
                          : palette.surfaceLow,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected
                              ? accentColor.withValues(alpha: 0.65)
                              : palette.border,
                        ),
                      ),
                      child: InkWell(
                        onTap: () {
                          if (_selectedVideoIndex == i) return;
                          setState(() => _selectedVideoIndex = i);
                          if (_isPlayingInApp) {
                            if (v.canEmbedInApp) {
                              _playVideo(v);
                            } else {
                              _stopInAppPlayer();
                            }
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 9,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                v.isOnboard
                                    ? Icons.videocam_rounded
                                    : Icons.replay_rounded,
                                size: 16,
                                color: isSelected
                                    ? accentColor
                                    : palette.textSecondary,
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      v.type,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.labelSm(
                                        color: isSelected
                                            ? palette.textPrimary
                                            : palette.textSecondary,
                                        fontWeight: FontWeight.w700,
                                      ).copyWith(fontSize: 11),
                                    ),
                                    Text(
                                      v.duration,
                                      style: AppTextStyles.telemetrySm(
                                        color: palette.textMuted,
                                      ).copyWith(fontSize: 9.5),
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
                );
              }),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVideoFallbackBg({
    required CircuitInfo circuit,
    required Color accentColor,
  }) {
    return Container(
      color: AppColors.surfaceLow,
      child: Center(
        child: CircuitVisual(
          circuit: circuit,
          accentColor: accentColor,
          height: 180,
          borderRadius: 0,
        ),
      ),
    );
  }

  Widget _buildF1ResultsSection(Color accentColor) {
    final palette = PitWallPalette.of(context);
    final hasSprint = JolpicaF1Service.isF1SprintWeekend(_f1SprintLookupHint);
    final isSprint = _sprintSelected && hasSprint;
    final activeFuture = isSprint ? _f1SprintFuture : _f1ResultsFuture;
    final goldColor =
        palette.isLight ? const Color(0xFFB45309) : AppColors.metallicGold;

    return FutureBuilder<JolpicaRaceClassification?>(
      future: activeFuture,
      builder: (context, snapshot) {
        final isLoading = snapshot.connectionState == ConnectionState.waiting;
        final classification = snapshot.data;
        final rows = classification?.rows ?? const <JolpicaClassificationRow>[];
        final visible =
            _showAllResults || rows.length <= 10 ? rows : rows.sublist(0, 10);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'RACE RESULTS & GAP',
                  style: AppTextStyles.headlineSm(
                    color: palette.textSecondary,
                  ).copyWith(fontSize: 15, letterSpacing: 0.8),
                ),
                if (rows.length > 10)
                  GestureDetector(
                    onTap: () =>
                        setState(() => _showAllResults = !_showAllResults),
                    child: Text(
                      _showAllResults
                          ? 'Show Top 10'
                          : 'See All (${rows.length}) →',
                      style: AppTextStyles.labelSm(
                        color: palette.linkAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            _CircuitSessionSwitcher(
              isSprintSelected: isSprint,
              hasSprint: hasSprint,
              sprintLabel: 'Sprint',
              accentColor: accentColor,
              noSprintHint: 'No Sprint on this circuit',
              onChanged: (val) {
                if (!hasSprint && val) return;
                setState(() {
                  _sprintSelected = val;
                  _showAllResults = false;
                  if (val && _f1SprintFuture == null) {
                    _f1SprintFuture =
                        JolpicaF1Service.instance.getSprintResultsByRound(
                      round: _extractRoundNumber(widget.round),
                      raceNameHint: widget.raceName ?? widget.circuit.name,
                    );
                  }
                });
              },
            ),
            const SizedBox(height: 10),
            if (isLoading)
              Container(
                padding: const EdgeInsets.all(20),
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
                      isSprint
                          ? 'Memuat hasil F1 Sprint...'
                          : 'Memuat klasemen & gap sirkuit...',
                      style: AppTextStyles.bodySm(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              )
            else if (rows.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: palette.border),
                ),
                child: Text(
                  isSprint
                      ? 'Belum ada hasil sesi F1 Sprint untuk sirkuit ini.'
                      : 'Belum ada hasil balapan tercatat untuk sirkuit ini pada musim berjalan.',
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
                      padding: const EdgeInsets.fromLTRB(14, 11, 14, 8),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: accentColor.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              isSprint ? 'SPRINT' : 'RACE',
                              style: AppTextStyles.telemetrySm(
                                color: accentColor,
                              ).copyWith(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'R${classification!.round.toString().padLeft(2, '0')} • ${classification.raceName.toUpperCase()}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelSm(
                                color: palette.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: palette.border),
                    ...List.generate(visible.length, (i) {
                      final r = visible[i];
                      final isLast = i == visible.length - 1;
                      final tires = JolpicaF1Service.f1TiresForRow(
                        roundNumber: classification.round,
                        raceName:
                            '${classification.raceName} ${widget.circuit.name}',
                        position: r.position,
                        isSprint: isSprint,
                      );
                      final showPts = r.points.isNotEmpty && r.points != '+0';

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
                                r.position.toString().padLeft(2, '0'),
                                style: AppTextStyles.titleSm(
                                  color: r.position == 1
                                      ? goldColor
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
                                color: Color(r.teamColorValue),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            const SizedBox(width: 9),
                            SizedBox(
                              width: 40,
                              child: Text(
                                r.code,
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
                                    r.teamName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodySm(
                                      color: palette.textSecondary,
                                    ).copyWith(fontSize: 11.5),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      _CircuitF1Tires(compounds: tires),
                                      if (r.isDnf &&
                                          r.statusReason.isNotEmpty) ...[
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            r.statusReason,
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
                                _CircuitGapBadge(
                                  gap: r.gap,
                                  isLeader: r.position == 1,
                                  isDnf: r.isDnf,
                                  isLapped: r.isLapped,
                                ),
                                if (showPts) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    '${r.points} PTS',
                                    style: AppTextStyles.telemetrySm(
                                      color: isSprint
                                          ? accentColor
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
                    const _CircuitTireLegendBar(isF1: true),
                    if (rows.length > 10)
                      InkWell(
                        onTap: () =>
                            setState(() => _showAllResults = !_showAllResults),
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
                            _showAllResults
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
          ],
        );
      },
    );
  }

  Widget _buildMotoResultsSection(
    List<MotoGpClassificationRow> rows,
    Color accentColor, {
    MotoGpRound? motoRound,
  }) {
    final palette = PitWallPalette.of(context);
    final goldColor =
        palette.isLight ? const Color(0xFFB45309) : AppColors.metallicGold;
    final visible =
        _showAllResults || rows.length <= 10 ? rows : rows.sublist(0, 10);
    final roundNum = motoRound?.roundNumber ??
        _extractRoundNumber(widget.round) ??
        1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'RACE RESULTS & GAP',
              style: AppTextStyles.headlineSm(
                color: palette.textSecondary,
              ).copyWith(fontSize: 15, letterSpacing: 0.8),
            ),
            if (rows.length > 10)
              GestureDetector(
                onTap: () =>
                    setState(() => _showAllResults = !_showAllResults),
                child: Text(
                  _showAllResults
                      ? 'Show Top 10'
                      : 'See All (${rows.length}) →',
                  style: AppTextStyles.labelSm(
                    color: palette.linkAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        _CircuitSessionSwitcher(
          isSprintSelected: _sprintSelected,
          hasSprint: true,
          sprintLabel: 'Sprint',
          accentColor: accentColor,
          onChanged: (val) {
            setState(() {
              _sprintSelected = val;
              _showAllResults = false;
            });
          },
        ),
        const SizedBox(height: 10),
        if (rows.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.border),
            ),
            child: Text(
              'Balapan di sirkuit ini belum berlangsung pada musim ini.',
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
                  padding: const EdgeInsets.fromLTRB(14, 11, 14, 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          _sprintSelected ? 'SPRINT' : 'RACE',
                          style: AppTextStyles.telemetrySm(
                            color: accentColor,
                          ).copyWith(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          motoRound != null
                              ? '${motoRound.roundLabel} • ${motoRound.grandPrixName.toUpperCase()}'
                              : widget.circuit.name.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSm(
                            color: palette.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: palette.border),
                ...List.generate(visible.length, (i) {
                  final r = visible[i];
                  final isLast = i == visible.length - 1;
                  final (frontTire, rearTire) = MotoGpSchedule.tirePairForRound(
                    roundNumber: roundNum,
                    position: r.position,
                    isSprint: _sprintSelected,
                  );
                  final showPts = r.points.isNotEmpty && r.points != '+0';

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
                            r.position.toString().padLeft(2, '0'),
                            style: AppTextStyles.titleSm(
                              color: r.position == 1
                                  ? goldColor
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
                            color: Color(r.teamColorValue),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.riderName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleSm(
                                  color: palette.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  _CircuitMotoTires(
                                    front: frontTire,
                                    rear: rearTire,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      r.isDnf && r.statusReason.isNotEmpty
                                          ? '${r.teamName} • ${r.statusReason}'
                                          : r.teamName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.bodySm(
                                        color: r.isDnf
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
                            _CircuitGapBadge(
                              gap: r.gap,
                              isLeader: r.position == 1,
                              isDnf: r.isDnf,
                              isLapped: false,
                            ),
                            if (showPts) ...[
                              const SizedBox(height: 2),
                              Text(
                                '${r.points} PTS',
                                style: AppTextStyles.telemetrySm(
                                  color: _sprintSelected
                                      ? accentColor
                                      : palette.textMuted,
                                ).copyWith(
                                  fontSize: 9.5,
                                  fontWeight: _sprintSelected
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
                const _CircuitTireLegendBar(isF1: false),
                if (rows.length > 10)
                  InkWell(
                    onTap: () =>
                        setState(() => _showAllResults = !_showAllResults),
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
                        _showAllResults
                            ? 'Show Top 10'
                            : 'See All ${rows.length} Riders',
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
      ],
    );
  }
}

class _TrackTireAllocationCard extends StatelessWidget {
  final CircuitInfo circuit;
  final bool isF1;
  final Color accentColor;

  const _TrackTireAllocationCard({
    required this.circuit,
    required this.isF1,
    required this.accentColor,
  });

  (String label, Color color, String note) _tireWearProfile() {
    final id = circuit.id.toLowerCase();
    final charLower = circuit.characterTag.toLowerCase();
    const highWear = {
      'bahrain',
      'barcelona',
      'suzuka',
      'silverstone',
      'lusail',
      'cota',
      'zandvoort',
      'phillip_island',
      'sepang',
      'mandalika',
      'buriram',
      'aragon',
      'red_bull_ring',
      'mugello',
      'spa',
    };
    const lowWear = {
      'monaco',
      'singapore',
      'baku',
      'las_vegas',
      'montreal',
      'miami',
      'albert_park',
      'sachsenring',
      'valencia',
      'termas',
    };

    if (highWear.contains(id) || charLower.contains('high-speed')) {
      return (
        'High Tire Wear',
        AppColors.f1Red,
        isF1
            ? 'Abrasive asphalt & high lateral load • Pirelli C1–C3 range'
            : 'High edge temperature & thermal load • Michelin symmetric/asymmetric',
      );
    }
    if (lowWear.contains(id) || charLower.contains('street')) {
      return (
        'Low Tire Wear',
        AppColors.success,
        isF1
            ? 'Smooth street/grip-limited tarmac • Pirelli softer C3–C5 range'
            : 'Cooler grip-focused layout • Michelin softer rear bias',
      );
    }
    return (
      'Medium Tire Wear',
      AppColors.motoGpOrange,
      isF1
          ? 'Balanced traction & braking demands • Pirelli mid C2–C4 range'
          : 'Balanced braking & corner-exit stress • Michelin standard allocation',
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final (wearLabel, wearColor, wearNote) = _tireWearProfile();
    final supplier = isF1 ? 'Pirelli P Zero' : 'Michelin Power';
    final items = isF1
        ? const [
            ('S', 'Soft'),
            ('M', 'Medium'),
            ('H', 'Hard'),
            ('I', 'Inter'),
            ('W', 'Wet'),
          ]
        : const [
            ('S', 'Soft'),
            ('M', 'Medium'),
            ('H', 'Hard'),
            ('W', 'Wet'),
          ];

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
                height: 14,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'TRACK TIRE ALLOCATION',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSm(
                    color: palette.textSecondary,
                    fontWeight: FontWeight.w700,
                  ).copyWith(letterSpacing: 0.7),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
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
                    const SizedBox(width: 4),
                    Text(
                      supplier,
                      style: AppTextStyles.telemetrySm(
                        color: palette.textPrimary,
                      ).copyWith(fontSize: 10, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                decoration: BoxDecoration(
                  color: wearColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: wearColor.withValues(alpha: 0.45)),
                ),
                child: Text(
                  wearLabel,
                  style: AppTextStyles.labelSm(
                    color: wearColor,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: 10),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  wearNote,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySm(
                    color: palette.textSecondary,
                  ).copyWith(fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: items.map((entry) {
              final ring = _circuitTireColor(
                entry.$1,
                isF1: isF1,
                isLight: palette.isLight,
              );
              return Container(
                padding: const EdgeInsets.fromLTRB(5, 4, 10, 4),
                decoration: BoxDecoration(
                  color: palette.surfaceLow,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: ring.withValues(alpha: palette.isLight ? 0.55 : 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _CircuitTireDot(code: entry.$1, isF1: isF1, size: 22),
                    const SizedBox(width: 6),
                    Text(
                      entry.$2,
                      style: AppTextStyles.labelSm(
                        color: palette.textPrimary,
                        fontWeight: FontWeight.w600,
                      ).copyWith(fontSize: 11),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _CircuitSessionSwitcher extends StatelessWidget {
  final bool isSprintSelected;
  final bool hasSprint;
  final String sprintLabel;
  final Color accentColor;
  final String? noSprintHint;
  final ValueChanged<bool> onChanged;

  const _CircuitSessionSwitcher({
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
                noSprintHint ?? 'No Sprint on this circuit',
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
                      color: isSprintSelected ? Colors.white : accentColor,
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

Color _circuitTireColor(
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

class _CircuitTireDot extends StatelessWidget {
  final String code;
  final bool isF1;
  final double size;

  const _CircuitTireDot({
    required this.code,
    required this.isF1,
    this.size = 17,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final ring = _circuitTireColor(
      code,
      isF1: isF1,
      isLight: palette.isLight,
    );
    final textColor =
        (code.toUpperCase() == 'H' && isF1) ? Colors.white : ring;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF111827),
        border: Border.all(color: ring, width: size > 19 ? 2.3 : 1.9),
      ),
      child: Text(
        code.toUpperCase(),
        style: GoogleFonts.rajdhani(
          color: textColor,
          fontSize: size > 19 ? 11.5 : 9.8,
          fontWeight: FontWeight.w800,
          height: 1.0,
        ),
      ),
    );
  }
}

class _CircuitF1Tires extends StatelessWidget {
  final List<String> compounds;

  const _CircuitF1Tires({required this.compounds});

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
            _CircuitTireDot(code: compounds[i], isF1: true),
          ],
        ],
      ),
    );
  }
}

class _CircuitMotoTires extends StatelessWidget {
  final String front;
  final String rear;

  const _CircuitMotoTires({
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
          _CircuitTireDot(code: front, isF1: false),
          const SizedBox(width: 4),
          Text(
            'R',
            style: AppTextStyles.telemetrySm(
              color: palette.textMuted,
            ).copyWith(fontSize: 8.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 2.5),
          _CircuitTireDot(code: rear, isF1: false),
        ],
      ),
    );
  }
}

class _CircuitGapBadge extends StatelessWidget {
  final String gap;
  final bool isLeader;
  final bool isDnf;
  final bool isLapped;

  const _CircuitGapBadge({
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
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Text(
          gap,
          style: AppTextStyles.telemetrySm(color: color)
              .copyWith(fontSize: 10, fontWeight: FontWeight.w700),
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
              .copyWith(fontSize: 10),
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

class _CircuitTireLegendBar extends StatelessWidget {
  final bool isF1;

  const _CircuitTireLegendBar({required this.isF1});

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
    final palette = PitWallPalette.of(context);
    final resolvedAccent =
        accentValue == AppColors.textPrimary ? palette.textPrimary : accentValue;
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
              color: resolvedAccent,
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
                color: palette.textSecondary,
              ).copyWith(fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }
}
