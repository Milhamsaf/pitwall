import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/firebase_bootstrap.dart';
import '../../services/user_preferences_service.dart';
import '../../services/voting_service.dart';
import '../../widgets/series_toggle.dart';
import '../auth/login_screen.dart';

/// Tampilan Voting Rider real-time (F1 & MotoGP) yang tersambung ke Firestore `rider_votes`.
/// Mendukung CRUD penuh: Create vote, Read real-time, Update/ganti vote, dan Delete/batalkan vote.
class RiderVotingView extends StatefulWidget {
  const RiderVotingView({super.key});

  @override
  State<RiderVotingView> createState() => _RiderVotingViewState();
}

class _RiderVotingViewState extends State<RiderVotingView> {
  bool _isF1Selected = true;
  bool _isMutating = false;

  String get _seriesKey => _isF1Selected ? 'f1' : 'motogp';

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
              ? 'Login dulu untuk ikut voting rider'
              : 'Sign in first to vote for a rider',
        ),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Login',
          textColor: AppColors.f1Red,
          onPressed: () {
            if (!mounted) return;
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            );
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
      await VotingService.instance.deleteVote(_seriesKey, user.uid);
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

  @override
  Widget build(BuildContext context) {
    final activeAccent =
        _isF1Selected ? AppColors.f1Red : AppColors.motoGpOrange;

    return ValueListenableBuilder<PitWallPreferences>(
      valueListenable: UserPreferencesService.instance.notifier,
      builder: (context, prefs, _) {
        final isId = prefs.language == 'id';
        final currentUid = _currentUser?.uid;

        return StreamBuilder<SeriesVoteSnapshot>(
          stream: VotingService.instance.streamVotes(
            _seriesKey,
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

                    const SizedBox(height: 14),

                    // 2. Thin Summary Card: Total Votes + User Choice + Cancel Vote
                    _VotingSummaryCard(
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
                        Text(
                          isId ? 'KLASEMEN VOTING' : 'LIVE VOTE RANKINGS',
                          style: AppTextStyles.labelSm(
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w700,
                          ).copyWith(letterSpacing: 0.8),
                        ),
                        Text(
                          isId ? 'Ketuk rider untuk memilih' : 'Tap a rider to vote',
                          style: AppTextStyles.bodySm(
                            color: AppColors.textMuted,
                          ).copyWith(fontSize: 11),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // 3. Rider Ranking List (Sorted by Votes Descending)
                    if (snapshot.connectionState == ConnectionState.waiting &&
                        data == null)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 36),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.f1Red,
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

class _VotingSummaryCard extends StatelessWidget {
  final int totalVotes;
  final String? votedRiderName;
  final Color accentColor;
  final bool isId;
  final bool isMutating;
  final VoidCallback? onCancelVote;

  const _VotingSummaryCard({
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
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.65)),
      ),
      child: Row(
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
                isId ? 'Batalkan Vote' : 'Cancel Vote',
                style: AppTextStyles.labelSm(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ).copyWith(fontSize: 10.5),
              ),
            ),
          ],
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
    final teamColor = Color(tally.candidate.teamColorValue);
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

                  // Thin Team Color Line
                  Container(
                    width: 3,
                    height: 30,
                    decoration: BoxDecoration(
                      color: teamColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(width: 11),

                  // Rider Name + Team Name
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                tally.candidate.riderName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleMd(
                                  color: AppColors.textPrimary,
                                ).copyWith(fontSize: 14.5),
                              ),
                            ),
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
                          tally.candidate.teamName,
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
