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
        ? MotoGpSchedule.classificationForRound(motoRound.roundNumber)
        : const <MotoGpClassificationRow>[];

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
                                        color: AppColors.surfaceElevated,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color: AppColors.border,
                                        ),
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

                          // Track Overview & History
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
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w700,
                                      ).copyWith(letterSpacing: 0.7),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  circuit.description,
                                  style: AppTextStyles.bodyMd(
                                    color: AppColors.textPrimary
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
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: accentColor.withValues(alpha: 0.35),
                                ),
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
                                            color: AppColors.textSecondary,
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
                                        color: AppColors.surfaceLow,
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
                                          color: AppColors.textPrimary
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
                                        color: AppColors.textMuted,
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
                                                  color: AppColors.textPrimary,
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
                            _buildMotoResultsSection(motoResults, accentColor),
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
    final activeVideo = _circuitVideos[_selectedVideoIndex];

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
                    color: AppColors.textSecondary,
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
                    foregroundColor: AppColors.textPrimary,
                    side: BorderSide(
                      color: AppColors.border.withValues(alpha: 0.85),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: AppTextStyles.labelSm(
                      color: AppColors.textPrimary,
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
                    foregroundColor: AppColors.textSecondary,
                    backgroundColor: AppColors.surfaceLow,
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
                      foregroundColor: AppColors.textSecondary,
                      backgroundColor: AppColors.surfaceLow,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 9,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: AppColors.border.withValues(alpha: 0.65),
                        ),
                      ),
                      textStyle: AppTextStyles.labelSm(
                        color: AppColors.textSecondary,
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
                          : AppColors.surfaceLow,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected
                              ? accentColor.withValues(alpha: 0.65)
                              : AppColors.border.withValues(alpha: 0.6),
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
                                    : AppColors.textSecondary,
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
                                            ? AppColors.textPrimary
                                            : AppColors.textSecondary,
                                        fontWeight: FontWeight.w700,
                                      ).copyWith(fontSize: 11),
                                    ),
                                    Text(
                                      v.duration,
                                      style: AppTextStyles.telemetrySm(
                                        color: AppColors.textMuted,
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
    return FutureBuilder<JolpicaRaceClassification?>(
      future: _f1ResultsFuture,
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
                    color: AppColors.textSecondary,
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
                        color: AppColors.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (isLoading)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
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
                      'Memuat klasemen & gap sirkuit...',
                      style: AppTextStyles.bodySm(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              )
            else if (rows.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'Belum ada hasil balapan tercatat untuk sirkuit ini pada musim berjalan.',
                  style: AppTextStyles.bodySm(color: AppColors.textSecondary),
                ),
              )
            else
              Material(
                color: AppColors.surface,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    ...List.generate(visible.length, (i) {
                      final r = visible[i];
                      final isLast = i == visible.length - 1;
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
                                    color: AppColors.border
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 26,
                              child: Text(
                                r.position.toString().padLeft(2, '0'),
                                style: AppTextStyles.titleSm(
                                  color: r.position == 1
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
                              height: 20,
                              decoration: BoxDecoration(
                                color: Color(r.teamColorValue),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 44,
                              child: Text(
                                r.code,
                                style: AppTextStyles.titleMd(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                r.teamName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySm(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              r.gap,
                              style: AppTextStyles.telemetrySm(
                                color: r.position == 1
                                    ? AppColors.success
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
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
    Color accentColor,
  ) {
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
                color: AppColors.textSecondary,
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
                    color: AppColors.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (rows.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              'Balapan di sirkuit ini belum berlangsung pada musim ini.',
              style: AppTextStyles.bodySm(color: AppColors.textSecondary),
            ),
          )
        else
          Material(
            color: AppColors.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Column(
              children: List.generate(visible.length, (i) {
                final r = visible[i];
                final isLast = i == visible.length - 1;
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
                          r.position.toString().padLeft(2, '0'),
                          style: AppTextStyles.titleSm(
                            color: r.position == 1
                                ? AppColors.metallicGold
                                : AppColors.textSecondary,
                          ).copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 3,
                        height: 20,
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
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              r.teamName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySm(
                                color: AppColors.textSecondary,
                              ).copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        r.gap,
                        style: AppTextStyles.telemetrySm(
                          color: r.position == 1
                              ? AppColors.success
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
      ],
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
