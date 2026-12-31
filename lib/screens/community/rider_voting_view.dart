import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/user_preferences_service.dart';
import '../../services/voting_service.dart';
import '../../widgets/country_flag.dart';
import '../../widgets/series_toggle.dart';
import '../../widgets/team_logo_badge.dart';
import '../auth/login_screen.dart';

/// Tampilan Fan Polls real-time (F1 & MotoGP) yang tersambung ke Firestore `rider_votes`.
/// Mendukung 3 kategori:
/// 1. Season Favorite (`f1` / `motogp`)
/// 2. Race Poll — DOTD / ROTD per balapan (`f1_race_r01`..`r24`, `motogp_race_r01`..`r22`)
/// 3. Best Team (`f1_team` / `motogp_team`)
///
/// CRUD penuh (Create, Read real-time, Update/ganti, Delete/batalkan) untuk user login;
/// Guest tetap bisa melihat hasil live ranking di semua kategori dan semua balapan.
class RiderVotingView extends StatefulWidget {
  const RiderVotingView({super.key});

  @override
  State<RiderVotingView> createState() => _RiderVotingViewState();
}

class _RiderVotingViewState extends State<RiderVotingView> {
  bool _isF1Selected = true;
  PollCategory _category = PollCategory.seasonFavorite;
  String _selectedF1RoundId = 'r01';
  String _selectedMotoRoundId = 'r01';
  bool _isMutating = false;

  String get _seriesKey => _isF1Selected ? 'f1' : 'motogp';

  String get _activeRoundId =>
      _isF1Selected ? _selectedF1RoundId : _selectedMotoRoundId;

  String get _activePollKey => VotingService.buildPollKey(
        series: _seriesKey,
        category: _category,
        roundId: _activeRoundId,
      );

  User? get _currentUser => FirebaseBootstrap.isInitialized
      ? FirebaseAuth.instance.currentUser
      : null;

  String _resolveVoterName(User user, PitWallPreferences prefs) {
    if (prefs.displayName.trim().isNotEmpty) return prefs.displayName.trim();
    final authName = (user.displayName ?? '').trim();
    if (authName.isNotEmpty) return authName;
    if (prefs.username.trim().isNotEmpty) return prefs.username.trim();
    final email = (user.email ?? '').trim();
    if (email.contains('@')) return email.split('@').first;
    return 'Paddock Member';
  }

  void _showLoginRequiredPrompt(bool isId) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isId
              ? 'Login dulu untuk ikut Fan Polls'
              : 'Sign in first to vote in Fan Polls',
        ),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Login',
          textColor: AppColors.f1Red,
          onPressed: () {
            if (!mounted) return;
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const LoginScreen()))
                .then((_) {
              if (mounted) setState(() {});
            });
          },
        ),
      ),
    );
  }

  Future<void> _handleVoteTap({
    required VotingRiderCandidate candidate,
    required String? currentVotedRiderId,
    required PitWallPreferences prefs,
  }) async {
    final isId = prefs.language == 'id';
    final user = _currentUser;
    if (user == null) {
      _showLoginRequiredPrompt(isId);
      return;
    }

    if (_isMutating) return;
    if (currentVotedRiderId == candidate.riderId) return;

    setState(() => _isMutating = true);
    try {
      await VotingService.instance.submitOrChangeVote(
        series: _seriesKey,
        pollKey: _activePollKey,
        uid: user.uid,
        candidate: candidate,
        voterName: _resolveVoterName(user, prefs),
      );
      if (!mounted) return;
      final isSwitch =
          currentVotedRiderId != null && currentVotedRiderId.isNotEmpty;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSwitch
                ? (isId
                    ? 'Pilihan diubah ke ${candidate.riderName}'
                    : 'Vote switched to ${candidate.riderName}')
                : (isId
                    ? 'Suara diberikan untuk ${candidate.riderName}'
                    : 'Voted for ${candidate.riderName}'),
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _handleCancelVote(bool isId) async {
    final user = _currentUser;
    if (user == null) {
      _showLoginRequiredPrompt(isId);
      return;
    }
    if (_isMutating) return;

    setState(() => _isMutating = true);
    try {
      await VotingService.instance.deleteVote(
        _seriesKey,
        user.uid,
        pollKey: _activePollKey,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isId ? 'Vote berhasil dibatalkan' : 'Vote removed',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _openRacePickerSheet({
    required List<PollRaceOption> races,
    required Color accentColor,
    required bool isId,
  }) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.72,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isId
                            ? (_isF1Selected
                                ? 'Pilih Seri F1 2026 (DOTD)'
                                : 'Pilih Seri MotoGP 2026 (ROTD)')
                            : (_isF1Selected
                                ? 'Select 2026 F1 Race (DOTD)'
                                : 'Select 2026 MotoGP Race (ROTD)'),
                        style: AppTextStyles.titleMd(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${races.length} Rounds',
                        style: AppTextStyles.labelSm(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
                    itemCount: races.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final race = races[index];
                      final isSelected = race.roundId == _activeRoundId;
                      return Material(
                        color: isSelected
                            ? accentColor.withValues(alpha: 0.12)
                            : AppColors.surfaceLow,
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: isSelected
                                ? accentColor.withValues(alpha: 0.7)
                                : AppColors.border.withValues(alpha: 0.55),
                          ),
                        ),
                        child: InkWell(
                          onTap: () => Navigator.of(ctx).pop(race.roundId),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 11,
                            ),
                            child: Row(
                              children: [
                                CountryFlag(
                                  countryOrQuery: race.countryCode,
                                  width: 24,
                                  height: 16,
                                  borderRadius: 3,
                                ),
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'ROUND ${race.roundNumber.toString().padLeft(2, '0')}',
                                        style: AppTextStyles.telemetrySm(
                                          color: isSelected
                                              ? accentColor
                                              : AppColors.textMuted,
                                        ).copyWith(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        race.grandPrixName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.titleSm(
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: accentColor,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null && mounted) {
      setState(() {
        if (_isF1Selected) {
          _selectedF1RoundId = selected;
        } else {
          _selectedMotoRoundId = selected;
        }
      });
    }
  }

  String _pollTitle(PollRaceOption? activeRace, bool isId) {
    switch (_category) {
      case PollCategory.seasonFavorite:
        return isId
            ? (_isF1Selected
                ? 'FAVORIT MUSIM F1 2026'
                : 'FAVORIT MUSIM MOTOGP 2026')
            : (_isF1Selected
                ? '2026 F1 SEASON FAVORITE'
                : '2026 MOTOGP SEASON FAVORITE');
      case PollCategory.racePoll:
        final tag = _isF1Selected ? 'DOTD' : 'ROTD';
        final label = activeRace?.shortLabel.toUpperCase() ?? 'RACE POLL';
        return '$label • $tag';
      case PollCategory.bestTeam:
        return isId
            ? (_isF1Selected
                ? 'TIM F1 TERBAIK 2026'
                : 'TIM MOTOGP TERBAIK 2026')
            : (_isF1Selected
                ? '2026 BEST F1 TEAM'
                : '2026 BEST MOTOGP TEAM');
    }
  }

  String _tapHint(bool isId) {
    if (_category == PollCategory.bestTeam) {
      return isId ? 'Ketuk tim untuk memilih' : 'Tap a team to vote';
    }
    return isId
        ? (_isF1Selected
            ? 'Ketuk pembalap untuk memilih'
            : 'Ketuk rider untuk memilih')
        : (_isF1Selected ? 'Tap a driver to vote' : 'Tap a rider to vote');
  }

  @override
  Widget build(BuildContext context) {
    final activeAccent =
        _isF1Selected ? AppColors.f1Red : AppColors.motoGpOrange;
    final races = VotingService.instance.racesForSeries(_seriesKey);
    final activeRace = races.where((r) => r.roundId == _activeRoundId).firstOrNull ??
        (races.isNotEmpty ? races.first : null);

    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final isId = prefs.language == 'id';
        final currentUid = _currentUser?.uid;

        return StreamBuilder<SeriesVoteSnapshot>(
          stream: VotingService.instance.streamVotes(
            _seriesKey,
            pollKey: _activePollKey,
            category: _category,
            currentUid: currentUid,
          ),
          builder: (context, snapshot) {
            final data = snapshot.data;
            final hasError = snapshot.hasError;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.maxContentWidth,
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
                  children: [
                    // 1. Segmented Switcher Formula 1 / MotoGP
                    SeriesToggle(
                      isF1Selected: _isF1Selected,
                      onChanged: (val) => setState(() => _isF1Selected = val),
                    ),

                    const SizedBox(height: 10),

                    // 2. Thin Segmented Category Selector (Season Favorite | Race Poll | Best Team)
                    _PollCategoryBar(
                      selected: _category,
                      isF1: _isF1Selected,
                      accentColor: activeAccent,
                      isId: isId,
                      onChanged: (cat) => setState(() => _category = cat),
                    ),

                    // 3. Per-Race Selector (only visible for Race Poll DOTD / ROTD)
                    if (_category == PollCategory.racePoll &&
                        races.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _RaceSelectorStrip(
                        races: races,
                        selectedRoundId: _activeRoundId,
                        accentColor: activeAccent,
                        isId: isId,
                        onSelectRound: (roundId) {
                          setState(() {
                            if (_isF1Selected) {
                              _selectedF1RoundId = roundId;
                            } else {
                              _selectedMotoRoundId = roundId;
                            }
                          });
                        },
                        onOpenPicker: () => _openRacePickerSheet(
                          races: races,
                          accentColor: activeAccent,
                          isId: isId,
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),

                    // 4. Thin Summary Card: Poll Context + Total Votes + User Choice + Cancel Vote
                    _VotingSummaryCard(
                      pollTitle: _pollTitle(activeRace, isId),
                      totalVotes: data?.totalVotes ?? 0,
                      votedRiderName: data?.userVotedRiderName,
                      accentColor: activeAccent,
                      isId: isId,
                      isMutating: _isMutating,
                      onCancelVote: (data?.userVotedRiderId != null)
                          ? () => _handleCancelVote(isId)
                          : null,
                    ),

                    if (hasError) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          'Firestore error: ${snapshot.error}',
                          style: AppTextStyles.bodySm(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Section Caption
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            isId ? 'KLASEMEN POLL' : 'LIVE POLL RANKINGS',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelSm(
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w700,
                            ).copyWith(letterSpacing: 0.8),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _tapHint(isId),
                          style: AppTextStyles.bodySm(
                            color: AppColors.textMuted,
                          ).copyWith(fontSize: 11),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // 5. Candidate Ranking List (Sorted by Votes Descending)
                    if (snapshot.connectionState == ConnectionState.waiting &&
                        data == null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 36),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: activeAccent,
                            ),
                          ),
                        ),
                      )
                    else
                      ...List.generate(data?.rankings.length ?? 0, (index) {
                        final item = data!.rankings[index];
                        final isSelected =
                            data.userVotedRiderId == item.candidate.riderId;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _RiderVoteCard(
                            rank: index + 1,
                            tally: item,
                            isSelected: isSelected,
                            accentColor: activeAccent,
                            isId: isId,
                            onTap: () => _handleVoteTap(
                              candidate: item.candidate,
                              currentVotedRiderId: data.userVotedRiderId,
                              prefs: prefs,
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _PollCategoryBar extends StatelessWidget {
  final PollCategory selected;
  final bool isF1;
  final Color accentColor;
  final bool isId;
  final ValueChanged<PollCategory> onChanged;

  const _PollCategoryBar({
    required this.selected,
    required this.isF1,
    required this.accentColor,
    required this.isId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        cat: PollCategory.seasonFavorite,
        label: isId ? 'Favorit Musim' : 'Season Favorite',
      ),
      (
        cat: PollCategory.racePoll,
        label: isF1 ? 'Race DOTD' : 'Race ROTD',
      ),
      (
        cat: PollCategory.bestTeam,
        label: isId ? 'Tim Terbaik' : 'Best Team',
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: items.map((item) {
          final isActive = item.cat == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(item.cat),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                decoration: BoxDecoration(
                  color: isActive
                      ? accentColor.withValues(alpha: 0.16)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: isActive
                        ? accentColor.withValues(alpha: 0.55)
                        : Colors.transparent,
                    width: 0.9,
                  ),
                ),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.labelSm(
                    color: isActive ? accentColor : AppColors.textSecondary,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  ).copyWith(fontSize: 11),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _RaceSelectorStrip extends StatelessWidget {
  final List<PollRaceOption> races;
  final String selectedRoundId;
  final Color accentColor;
  final bool isId;
  final ValueChanged<String> onSelectRound;
  final VoidCallback onOpenPicker;

  const _RaceSelectorStrip({
    required this.races,
    required this.selectedRoundId,
    required this.accentColor,
    required this.isId,
    required this.onSelectRound,
    required this.onOpenPicker,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: races.length,
              separatorBuilder: (_, _) => const SizedBox(width: 7),
              itemBuilder: (_, index) {
                final race = races[index];
                final isSelected = race.roundId == selectedRoundId;
                return Material(
                  color: isSelected
                      ? accentColor.withValues(alpha: 0.16)
                      : AppColors.surface,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                    side: BorderSide(
                      color: isSelected
                          ? accentColor.withValues(alpha: 0.75)
                          : AppColors.border.withValues(alpha: 0.6),
                    ),
                  ),
                  child: InkWell(
                    onTap: () => onSelectRound(race.roundId),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CountryFlag(
                            countryOrQuery: race.countryCode,
                            width: 16,
                            height: 11,
                            borderRadius: 2,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            race.shortLabel,
                            style: AppTextStyles.labelSm(
                              color: isSelected
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ).copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: AppColors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
            side: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
          ),
          child: InkWell(
            onTap: onOpenPicker,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.list_rounded,
                    size: 15,
                    color: accentColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isId ? 'Seri' : 'All',
                    style: AppTextStyles.labelSm(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ).copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _VotingSummaryCard extends StatelessWidget {
  final String pollTitle;
  final int totalVotes;
  final String? votedRiderName;
  final Color accentColor;
  final bool isId;
  final bool isMutating;
  final VoidCallback? onCancelVote;

  const _VotingSummaryCard({
    required this.pollTitle,
    required this.totalVotes,
    required this.votedRiderName,
    required this.accentColor,
    required this.isId,
    required this.isMutating,
    this.onCancelVote,
  });

  @override
  Widget build(BuildContext context) {
    final hasVoted = votedRiderName != null && votedRiderName!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(15, 11, 15, 13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Active Poll Context Tag
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  pollTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.telemetrySm(
                    color: accentColor,
                  ).copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // Total Votes Counter
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isId ? 'TOTAL SUARA' : 'TOTAL VOTES',
                    style: AppTextStyles.labelSm(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ).copyWith(fontSize: 9.5, letterSpacing: 0.7),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$totalVotes',
                    style: AppTextStyles.headlineSm(
                      color: AppColors.textPrimary,
                    ).copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),

              Container(
                width: 0.8,
                height: 32,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: AppColors.border.withValues(alpha: 0.6),
              ),

              // Active User Choice Status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isId ? 'PILIHAN ANDA' : 'YOUR PICK',
                      style: AppTextStyles.labelSm(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ).copyWith(fontSize: 9.5, letterSpacing: 0.7),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasVoted
                          ? votedRiderName!
                          : (isId ? 'Belum memilih' : 'No vote yet'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSm(
                        color: hasVoted ? accentColor : AppColors.textSecondary,
                      ).copyWith(fontSize: 13.5),
                    ),
                  ],
                ),
              ),

              if (hasVoted && onCancelVote != null) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: isMutating ? null : onCancelVote,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    backgroundColor: AppColors.surfaceLow,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                      side: BorderSide(
                        color: AppColors.border.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                  child: Text(
                    isId ? 'Batalkan' : 'Cancel',
                    style: AppTextStyles.labelSm(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ).copyWith(fontSize: 10.5),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _RiderVoteCard extends StatelessWidget {
  final int rank;
  final RiderVoteTally tally;
  final bool isSelected;
  final Color accentColor;
  final bool isId;
  final VoidCallback onTap;

  const _RiderVoteCard({
    required this.rank,
    required this.tally,
    required this.isSelected,
    required this.accentColor,
    required this.isId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final candidate = tally.candidate;
    final teamColor = Color(candidate.teamColorValue);
    final pctFactor = (tally.percentage / 100.0).clamp(0.0, 1.0);
    final pctLabel = '${tally.percentage.toStringAsFixed(1)}%';
    final isLeader = rank == 1 && tally.votes > 0;

    return Material(
      color: isSelected
          ? accentColor.withValues(alpha: 0.08)
          : AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isSelected
              ? accentColor.withValues(alpha: 0.7)
              : AppColors.border.withValues(alpha: 0.6),
          width: isSelected ? 1.2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Rank Number
                  SizedBox(
                    width: 24,
                    child: Text(
                      rank.toString().padLeft(2, '0'),
                      style: AppTextStyles.titleSm(
                        color: isLeader
                            ? AppColors.metallicGold
                            : AppColors.textSecondary,
                      ).copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Leading: Team Logo Badge (for Best Team) or Thin Team Color Line
                  if (candidate.isTeam) ...[
                    TeamLogoBadge(
                      teamName: candidate.riderName,
                      isMotoGP: candidate.series == 'motogp',
                      fallbackColor: teamColor,
                      size: 32,
                      borderRadius: 8,
                    ),
                    const SizedBox(width: 10),
                  ] else ...[
                    Container(
                      width: 3,
                      height: 30,
                      decoration: BoxDecoration(
                        color: teamColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(width: 11),
                  ],

                  // Candidate Name + Team / Lineup Subtitle
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                candidate.riderName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleMd(
                                  color: AppColors.textPrimary,
                                ).copyWith(fontSize: 14.5),
                              ),
                            ),
                            if (!candidate.isTeam &&
                                candidate.number.isNotEmpty) ...[
                              const SizedBox(width: 5),
                              Text(
                                '#${candidate.number}',
                                style: AppTextStyles.telemetrySm(
                                  color: AppColors.textMuted,
                                ).copyWith(fontSize: 10.5),
                              ),
                            ],
                            if (isSelected) ...[
                              const SizedBox(width: 6),
                              Icon(
                                Icons.check_circle_rounded,
                                size: 15,
                                color: accentColor,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 1),
                        Text(
                          candidate.teamName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySm(
                            color: AppColors.textSecondary,
                          ).copyWith(fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Vote Count + Percentage
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        pctLabel,
                        style: AppTextStyles.telemetryMd(
                          color: isSelected
                              ? accentColor
                              : AppColors.textPrimary,
                        ).copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        isId
                            ? '${tally.votes} suara'
                            : '${tally.votes} ${tally.votes == 1 ? 'vote' : 'votes'}',
                        style: AppTextStyles.telemetrySm(
                          color: AppColors.textMuted,
                        ).copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Thin Animated Percentage Progress Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  height: 4,
                  width: double.infinity,
                  color: AppColors.surfaceLow,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: pctFactor),
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    builder: (context, val, _) {
                      return FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: val,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected ? accentColor : teamColor,
                            borderRadius: BorderRadius.circular(999),
                          ),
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
    );
  }
}
