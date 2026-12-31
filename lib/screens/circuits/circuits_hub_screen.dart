import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/circuit_catalog.dart';
import '../../data/motogp_schedule.dart';
import '../../l10n/app_strings.dart';
import '../../services/user_preferences_service.dart';
import '../../widgets/circuit_image_card.dart';
import '../../widgets/country_flag.dart';
import '../calendar/circuit_detail_screen.dart';

/// Halaman utama tab Circuits di Bottom Navigation Bar.
/// Memisahkan Formula 1 (24 sirkuit) dan MotoGP (22 sirkuit) sebelum masuk ke daftar & detail sirkuit.
class CircuitsHubScreen extends StatelessWidget {
  final VoidCallback? onOpenProfile;

  const CircuitsHubScreen({
    super.key,
    this.onOpenProfile,
  });

  void _openSeriesList(BuildContext context, {required bool isMotoGP}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SeriesCircuitsListScreen(isMotoGP: isMotoGP),
      ),
    );
  }

  void _openQuickCircuit(
    BuildContext context, {
    required String circuitId,
    required bool isMotoGP,
  }) {
    final circuit = CircuitCatalog.findById(circuitId);
    if (circuit == null) return;
    final motoRound =
        isMotoGP ? MotoGpSchedule.findByCircuitId(circuit.id) : null;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CircuitDetailScreen(
          circuit: circuit,
          seriesLabel: isMotoGP ? 'MOTOGP' : 'F1',
          accentColor: isMotoGP ? AppColors.motoGpOrange : AppColors.f1Red,
          round: motoRound != null
              ? 'R${motoRound.roundNumber.toString().padLeft(2, '0')}'
              : null,
          raceName: motoRound?.grandPrixName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final f1Count = CircuitCatalog.forSeries('f1').length;
    final motoCount = MotoGpSchedule.allRounds.length;
    final suzuka = CircuitCatalog.findById('suzuka') ?? CircuitCatalog.defaultCircuit;
    final mandalika =
        CircuitCatalog.findById('mandalika') ?? CircuitCatalog.defaultCircuit;

    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final palette = PitWallPalette.of(context);
        final strings = AppStrings.of(prefs.language);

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
                                strings.circuitsTitle,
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
                                strings.circuitsSubtitle,
                                style: AppTextStyles.bodySm(
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          if (onOpenProfile != null)
                            Material(
                              color: palette.surfaceElevated,
                              shape: CircleBorder(
                                side: BorderSide(
                                  color: AppColors.f1Red.withValues(alpha: 0.65),
                                  width: 1.5,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: onOpenProfile,
                                child: SizedBox(
                                  width: 36,
                                  height: 36,
                                  child: Icon(
                                    Icons.person_rounded,
                                    color: palette.textPrimary,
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

              // 2. Scrollable Body
              Expanded(
                child: SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppTheme.maxContentWidth,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.circuitsSelectSeries,
                              style: AppTextStyles.labelSm(
                                color: palette.textSecondary,
                                fontWeight: FontWeight.w700,
                              ).copyWith(letterSpacing: 0.9),
                            ),
                            const SizedBox(height: 12),

                            // Card 1: Formula 1 Circuits
                            _SeriesSelectorCard(
                              seriesTitle: 'FORMULA 1',
                              countBadge: strings.f1CircuitsCount,
                              previewSubtitle: strings.f1CircuitsPreview,
                              accentColor: AppColors.f1Red,
                              icon: Icons.directions_car_filled_rounded,
                              previewCircuit: suzuka,
                              onTap: () =>
                                  _openSeriesList(context, isMotoGP: false),
                            ),

                            const SizedBox(height: 14),

                            // Card 2: MotoGP Circuits
                            _SeriesSelectorCard(
                              seriesTitle: 'MOTOGP',
                              countBadge: strings.motoCircuitsCount,
                              previewSubtitle: strings.motoCircuitsPreview,
                              accentColor: AppColors.motoGpOrange,
                              icon: Icons.two_wheeler_rounded,
                              previewCircuit: mandalika,
                              onTap: () =>
                                  _openSeriesList(context, isMotoGP: true),
                            ),

                            const SizedBox(height: 20),

                            // 3. Summary & Iconic Tracks Quick-Jump Strip
                            Container(
                              padding: const EdgeInsets.all(15),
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
                                      _StatMiniPill(
                                        value: '${f1Count + motoCount}',
                                        label: strings.isId
                                            ? 'TOTAL TREK'
                                            : 'TOTAL TRACKS',
                                        accent: palette.isLight
                                            ? const Color(0xFFB45309)
                                            : AppColors.metallicGold,
                                      ),
                                      const SizedBox(width: 8),
                                      _StatMiniPill(
                                        value: '$f1Count',
                                        label: 'F1 2026',
                                        accent: AppColors.f1Red,
                                      ),
                                      const SizedBox(width: 8),
                                      _StatMiniPill(
                                        value: '$motoCount',
                                        label: 'MOTOGP 2026',
                                        accent: AppColors.motoGpOrange,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    strings.circuitsInfoStrip,
                                    style: AppTextStyles.bodySm(
                                      color: palette.textSecondary,
                                    ).copyWith(height: 1.4),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _QuickTrackChip(
                                        label: 'Monaco',
                                        countryCode: 'mc',
                                        accentColor: AppColors.f1Red,
                                        onTap: () => _openQuickCircuit(
                                          context,
                                          circuitId: 'monaco',
                                          isMotoGP: false,
                                        ),
                                      ),
                                      _QuickTrackChip(
                                        label: 'Suzuka',
                                        countryCode: 'jp',
                                        accentColor: AppColors.f1Red,
                                        onTap: () => _openQuickCircuit(
                                          context,
                                          circuitId: 'suzuka',
                                          isMotoGP: false,
                                        ),
                                      ),
                                      _QuickTrackChip(
                                        label: 'Mandalika',
                                        countryCode: 'id',
                                        accentColor: AppColors.motoGpOrange,
                                        onTap: () => _openQuickCircuit(
                                          context,
                                          circuitId: 'mandalika',
                                          isMotoGP: true,
                                        ),
                                      ),
                                      _QuickTrackChip(
                                        label: 'Mugello',
                                        countryCode: 'it',
                                        accentColor: AppColors.motoGpOrange,
                                        onTap: () => _openQuickCircuit(
                                          context,
                                          circuitId: 'mugello',
                                          isMotoGP: true,
                                        ),
                                      ),
                                      _QuickTrackChip(
                                        label: 'Spa',
                                        countryCode: 'be',
                                        accentColor: AppColors.f1Red,
                                        onTap: () => _openQuickCircuit(
                                          context,
                                          circuitId: 'spa',
                                          isMotoGP: false,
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
        );
      },
    );
  }
}

class _SeriesSelectorCard extends StatelessWidget {
  final String seriesTitle;
  final String countBadge;
  final String previewSubtitle;
  final Color accentColor;
  final IconData icon;
  final CircuitInfo previewCircuit;
  final VoidCallback onTap;

  const _SeriesSelectorCard({
    required this.seriesTitle,
    required this.countBadge,
    required this.previewSubtitle,
    required this.accentColor,
    required this.icon,
    required this.previewCircuit,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.42),
              width: 1.2,
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                accentColor.withValues(alpha: palette.isLight ? 0.12 : 0.22),
                palette.surface,
                palette.surfaceLow,
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Accent top bar
              Container(
                height: 3.5,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      accentColor,
                      accentColor.withValues(alpha: 0.25),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 15, 14, 15),
                child: Row(
                  children: [
                    // Left content
                    Expanded(
                      flex: 60,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: accentColor.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: accentColor.withValues(alpha: 0.5),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(icon, size: 12, color: accentColor),
                                    const SizedBox(width: 5),
                                    Text(
                                      countBadge,
                                      style: AppTextStyles.telemetrySm(
                                        color: palette.textPrimary,
                                      ).copyWith(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            seriesTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.rajdhani(
                              color: palette.textPrimary,
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            previewSubtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySm(
                              color: palette.textSecondary,
                            ).copyWith(fontSize: 12, height: 1.35),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '2026 Track Guide',
                                style: AppTextStyles.labelSm(
                                  color: accentColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 15,
                                color: accentColor,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Right thumbnail visual
                    SizedBox(
                      width: 106,
                      child: CircuitVisual(
                        circuit: previewCircuit,
                        accentColor: accentColor,
                        height: 90,
                        borderRadius: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatMiniPill extends StatelessWidget {
  final String value;
  final String label;
  final Color accent;

  const _StatMiniPill({
    required this.value,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: palette.surfaceLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: GoogleFonts.rajdhani(
                color: accent,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.telemetrySm(
                color: palette.textSecondary,
              ).copyWith(fontSize: 8.5, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickTrackChip extends StatelessWidget {
  final String label;
  final String countryCode;
  final Color accentColor;
  final VoidCallback onTap;

  const _QuickTrackChip({
    required this.label,
    required this.countryCode,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Material(
      color: palette.surfaceLow,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CountryFlag(countryOrQuery: countryCode, width: 18, height: 12),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.labelSm(
                  color: palette.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.north_east_rounded, size: 12, color: accentColor),
            ],
          ),
        ),
      ),
    );
  }
}

/// Halaman daftar sirkuit khusus untuk seri yang dipilih (Formula 1 atau MotoGP).
/// 100% offline-first menggunakan katalog lokal 2026 + kotak pencarian cepat.
class SeriesCircuitsListScreen extends StatefulWidget {
  final bool isMotoGP;

  const SeriesCircuitsListScreen({
    super.key,
    required this.isMotoGP,
  });

  @override
  State<SeriesCircuitsListScreen> createState() =>
      _SeriesCircuitsListScreenState();
}

class _SeriesCircuitsListScreenState extends State<SeriesCircuitsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  late final List<_CircuitListItem> _allItems;

  @override
  void initState() {
    super.initState();
    if (widget.isMotoGP) {
      _allItems = MotoGpSchedule.allRounds.map((round) {
        final circuit =
            CircuitCatalog.findById(round.circuitId) ??
                CircuitCatalog.resolve(
                  round.circuitName,
                  circuitId: round.circuitId,
                );
        return _CircuitListItem(
          roundNumber: round.roundNumber,
          circuit: circuit,
          raceName: round.grandPrixName,
        );
      }).toList();
    } else {
      final f1Circuits = CircuitCatalog.forSeries('f1');
      _allItems = List.generate(f1Circuits.length, (index) {
        return _CircuitListItem(
          roundNumber: index + 1,
          circuit: f1Circuits[index],
        );
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_CircuitListItem> get _filteredItems {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _allItems;
    return _allItems.where((item) {
      final c = item.circuit;
      return c.name.toLowerCase().contains(q) ||
          c.location.toLowerCase().contains(q) ||
          c.id.toLowerCase().contains(q) ||
          (item.raceName?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  void _openDetail(_CircuitListItem item) {
    final accentColor =
        widget.isMotoGP ? AppColors.motoGpOrange : AppColors.f1Red;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CircuitDetailScreen(
          circuit: item.circuit,
          seriesLabel: widget.isMotoGP ? 'MOTOGP' : 'F1',
          accentColor: accentColor,
          round: 'R${item.roundNumber.toString().padLeft(2, '0')}',
          raceName: item.raceName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accentColor =
        widget.isMotoGP ? AppColors.motoGpOrange : AppColors.f1Red;
    final seriesName = widget.isMotoGP ? 'MOTOGP' : 'FORMULA 1';
    final filtered = _filteredItems;

    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final palette = PitWallPalette.of(context);
        final strings = AppStrings.of(prefs.language);

        return Scaffold(
          backgroundColor: palette.background,
          body: SafeArea(
            child: Column(
              children: [
                // Sticky Header with Back Button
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
                                    '$seriesName ${strings.circuitsTitle}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.rajdhani(
                                      color: palette.textPrimary,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                      height: 1.0,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '2026 Season • ${_allItems.length} ${strings.navCircuits}',
                                    style: AppTextStyles.bodySm(
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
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
                                '${filtered.length}/${_allItems.length}',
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

                // Search Bar
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppTheme.maxContentWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => setState(() => _query = val),
                        style: AppTextStyles.bodyMd(
                          color: palette.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: strings.circuitsSearchHint,
                          hintStyle: AppTextStyles.bodySm(
                            color: palette.textMuted,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: accentColor,
                            size: 20,
                          ),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color: palette.textSecondary,
                                    size: 18,
                                  ),
                                )
                              : null,
                          filled: true,
                          fillColor: palette.surface,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: palette.border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: accentColor,
                              width: 1.4,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Circuits List
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppTheme.maxContentWidth,
                      ),
                      child: filtered.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.route_rounded,
                                      size: 40,
                                      color: palette.textMuted,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      strings.circuitsEmptySearch,
                                      style: AppTextStyles.titleMd(
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final item = filtered[index];
                                return _CircuitListCard(
                                  item: item,
                                  accentColor: accentColor,
                                  turnsLabel: strings.circuitsTurnsLabel,
                                  onTap: () => _openDetail(item),
                                );
                              },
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

class _CircuitListItem {
  final int roundNumber;
  final CircuitInfo circuit;
  final String? raceName;

  const _CircuitListItem({
    required this.roundNumber,
    required this.circuit,
    this.raceName,
  });
}

class _CircuitListCard extends StatelessWidget {
  final _CircuitListItem item;
  final Color accentColor;
  final String turnsLabel;
  final VoidCallback onTap;

  const _CircuitListCard({
    required this.item,
    required this.accentColor,
    required this.turnsLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final circuit = item.circuit;
    final roundTag = 'R${item.roundNumber.toString().padLeft(2, '0')}';

    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              // Left info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            roundTag,
                            style: AppTextStyles.telemetrySm(
                              color: palette.textPrimary,
                            ).copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        CountryFlag(
                          countryOrQuery: circuit.countryCode,
                          width: 20,
                          height: 14,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            circuit.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySm(
                              color: palette.textSecondary,
                            ).copyWith(fontSize: 11.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      circuit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMd(
                        color: palette.textPrimary,
                      ).copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _MiniSpecBadge(
                          icon: Icons.straighten_rounded,
                          text: circuit.lengthKm,
                        ),
                        const SizedBox(width: 8),
                        _MiniSpecBadge(
                          icon: Icons.turn_right_rounded,
                          text: '${circuit.turns} $turnsLabel',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Right compact track visual
              SizedBox(
                width: 84,
                child: CircuitVisual(
                  circuit: circuit,
                  accentColor: accentColor,
                  height: 64,
                  borderRadius: 12,
                ),
              ),
              const SizedBox(width: 4),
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

class _MiniSpecBadge extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MiniSpecBadge({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: palette.textSecondary),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTextStyles.telemetrySm(
              color: palette.textSecondary,
            ).copyWith(fontSize: 9.5),
          ),
        ],
      ),
    );
  }
}
