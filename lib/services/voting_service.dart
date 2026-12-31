import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../data/motogp_schedule.dart';
import '../data/motorsport_profiles.dart';
import '../data/team_catalog.dart';
import 'firebase_bootstrap.dart';

/// Kategori poll di Fan Polls PitWall.
enum PollCategory {
  seasonFavorite,
  racePoll,
  bestTeam,
}

/// Representasi satu seri balapan 2026 untuk Race Poll (DOTD / ROTD).
class PollRaceOption {
  final String roundId; // mis. 'r01'
  final int roundNumber;
  final String shortLabel; // mis. 'R01 Australian GP'
  final String grandPrixName; // mis. 'Australian Grand Prix'
  final String countryCode; // ISO-2 lowercase

  const PollRaceOption({
    required this.roundId,
    required this.roundNumber,
    required this.shortLabel,
    required this.grandPrixName,
    required this.countryCode,
  });
}

/// Kandidat pilihan poll (pembalap/rider untuk Season & Race Poll, atau tim untuk Best Team).
class VotingRiderCandidate {
  final String riderId;
  final String riderName;
  final String teamName;
  final String series; // 'f1' | 'motogp'
  final String number;
  final String code;
  final int teamColorValue;
  final String? wikiTitle;
  final bool isTeam;

  const VotingRiderCandidate({
    required this.riderId,
    required this.riderName,
    required this.teamName,
    required this.series,
    required this.number,
    required this.code,
    required this.teamColorValue,
    this.wikiTitle,
    this.isTeam = false,
  });
}

/// Hasil agregasi per kandidat.
class RiderVoteTally {
  final VotingRiderCandidate candidate;
  final int votes;
  final double percentage; // 0.0 .. 100.0

  const RiderVoteTally({
    required this.candidate,
    required this.votes,
    required this.percentage,
  });
}

/// Snapshot hasil voting real-time untuk satu pollKey.
class SeriesVoteSnapshot {
  final String series;
  final String pollKey;
  final int totalVotes;
  final String? userVotedRiderId;
  final String? userVotedRiderName;
  final List<RiderVoteTally> rankings;

  const SeriesVoteSnapshot({
    required this.series,
    required this.pollKey,
    required this.totalVotes,
    required this.userVotedRiderId,
    required this.userVotedRiderName,
    required this.rankings,
  });
}

/// Service CRUD real-time untuk koleksi Firestore `rider_votes` (Multi-Kategori & Per-Race).
///
/// Skema dokumen (100% sesuai Firestore Rules):
/// - Koleksi: `rider_votes`
/// - Doc ID: `${pollKey}_${uid}`
///   - Season Favorite: `f1_<uid>` / `motogp_<uid>` (kompatibel penuh dengan vote lama)
///   - Race Poll (DOTD/ROTD): `f1_race_r01_<uid>` / `motogp_race_r01_<uid>`
///   - Best Team: `f1_team_<uid>` / `motogp_team_<uid>`
/// - Field wajib: `pollKey`, `uid`, `series`, `riderId`, `riderName`, `teamName`,
///   `voterName`, `createdAt`, `updatedAt`.
class VotingService {
  VotingService._();

  static final VotingService instance = VotingService._();

  static const String _collection = 'rider_votes';

  CollectionReference<Map<String, dynamic>> get _votesRef =>
      FirebaseFirestore.instance.collection(_collection);

  /// 24 Seri Formula 1 Musim 2026 (offline-first untuk Race Poll DOTD).
  static const List<PollRaceOption> f1Races2026 = [
    PollRaceOption(
      roundId: 'r01',
      roundNumber: 1,
      shortLabel: 'R01 Australian GP',
      grandPrixName: 'Australian Grand Prix',
      countryCode: 'au',
    ),
    PollRaceOption(
      roundId: 'r02',
      roundNumber: 2,
      shortLabel: 'R02 Chinese GP',
      grandPrixName: 'Chinese Grand Prix',
      countryCode: 'cn',
    ),
    PollRaceOption(
      roundId: 'r03',
      roundNumber: 3,
      shortLabel: 'R03 Japanese GP',
      grandPrixName: 'Japanese Grand Prix',
      countryCode: 'jp',
    ),
    PollRaceOption(
      roundId: 'r04',
      roundNumber: 4,
      shortLabel: 'R04 Bahrain GP',
      grandPrixName: 'Bahrain Grand Prix',
      countryCode: 'bh',
    ),
    PollRaceOption(
      roundId: 'r05',
      roundNumber: 5,
      shortLabel: 'R05 Saudi Arabian GP',
      grandPrixName: 'Saudi Arabian Grand Prix',
      countryCode: 'sa',
    ),
    PollRaceOption(
      roundId: 'r06',
      roundNumber: 6,
      shortLabel: 'R06 Miami GP',
      grandPrixName: 'Miami Grand Prix',
      countryCode: 'us',
    ),
    PollRaceOption(
      roundId: 'r07',
      roundNumber: 7,
      shortLabel: 'R07 Canadian GP',
      grandPrixName: 'Canadian Grand Prix',
      countryCode: 'ca',
    ),
    PollRaceOption(
      roundId: 'r08',
      roundNumber: 8,
      shortLabel: 'R08 Monaco GP',
      grandPrixName: 'Monaco Grand Prix',
      countryCode: 'mc',
    ),
    PollRaceOption(
      roundId: 'r09',
      roundNumber: 9,
      shortLabel: 'R09 Spanish GP',
      grandPrixName: 'Barcelona-Catalunya GP',
      countryCode: 'es',
    ),
    PollRaceOption(
      roundId: 'r10',
      roundNumber: 10,
      shortLabel: 'R10 Austrian GP',
      grandPrixName: 'Austrian Grand Prix',
      countryCode: 'at',
    ),
    PollRaceOption(
      roundId: 'r11',
      roundNumber: 11,
      shortLabel: 'R11 British GP',
      grandPrixName: 'British Grand Prix',
      countryCode: 'gb',
    ),
    PollRaceOption(
      roundId: 'r12',
      roundNumber: 12,
      shortLabel: 'R12 Belgian GP',
      grandPrixName: 'Belgian Grand Prix',
      countryCode: 'be',
    ),
    PollRaceOption(
      roundId: 'r13',
      roundNumber: 13,
      shortLabel: 'R13 Hungarian GP',
      grandPrixName: 'Hungarian Grand Prix',
      countryCode: 'hu',
    ),
    PollRaceOption(
      roundId: 'r14',
      roundNumber: 14,
      shortLabel: 'R14 Dutch GP',
      grandPrixName: 'Dutch Grand Prix',
      countryCode: 'nl',
    ),
    PollRaceOption(
      roundId: 'r15',
      roundNumber: 15,
      shortLabel: 'R15 Italian GP',
      grandPrixName: 'Italian Grand Prix',
      countryCode: 'it',
    ),
    PollRaceOption(
      roundId: 'r16',
      roundNumber: 16,
      shortLabel: 'R16 Madrid GP',
      grandPrixName: 'Spanish Grand Prix (Madrid)',
      countryCode: 'es',
    ),
    PollRaceOption(
      roundId: 'r17',
      roundNumber: 17,
      shortLabel: 'R17 Azerbaijan GP',
      grandPrixName: 'Azerbaijan Grand Prix',
      countryCode: 'az',
    ),
    PollRaceOption(
      roundId: 'r18',
      roundNumber: 18,
      shortLabel: 'R18 Singapore GP',
      grandPrixName: 'Singapore Grand Prix',
      countryCode: 'sg',
    ),
    PollRaceOption(
      roundId: 'r19',
      roundNumber: 19,
      shortLabel: 'R19 United States GP',
      grandPrixName: 'United States Grand Prix',
      countryCode: 'us',
    ),
    PollRaceOption(
      roundId: 'r20',
      roundNumber: 20,
      shortLabel: 'R20 Mexico City GP',
      grandPrixName: 'Mexico City Grand Prix',
      countryCode: 'mx',
    ),
    PollRaceOption(
      roundId: 'r21',
      roundNumber: 21,
      shortLabel: 'R21 São Paulo GP',
      grandPrixName: 'São Paulo Grand Prix',
      countryCode: 'br',
    ),
    PollRaceOption(
      roundId: 'r22',
      roundNumber: 22,
      shortLabel: 'R22 Las Vegas GP',
      grandPrixName: 'Las Vegas Grand Prix',
      countryCode: 'us',
    ),
    PollRaceOption(
      roundId: 'r23',
      roundNumber: 23,
      shortLabel: 'R23 Qatar GP',
      grandPrixName: 'Qatar Grand Prix',
      countryCode: 'qa',
    ),
    PollRaceOption(
      roundId: 'r24',
      roundNumber: 24,
      shortLabel: 'R24 Abu Dhabi GP',
      grandPrixName: 'Abu Dhabi Grand Prix',
      countryCode: 'ae',
    ),
  ];

  /// Daftar seri balapan 2026 untuk Race Poll sesuai seri aktif.
  List<PollRaceOption> racesForSeries(String series) {
    final norm = series.trim().toLowerCase();
    if (norm == 'f1') return f1Races2026;
    return MotoGpSchedule.allRounds.map((r) {
      final padded = r.roundNumber.toString().padLeft(2, '0');
      final shortGp = r.grandPrixName
          .replaceAll('Grand Prix of the Americas', 'Americas GP')
          .replaceAll('Grand Prix', 'GP');
      return PollRaceOption(
        roundId: 'r$padded',
        roundNumber: r.roundNumber,
        shortLabel: 'R$padded $shortGp',
        grandPrixName: r.grandPrixName,
        countryCode: r.countryCode,
      );
    }).toList();
  }

  /// Menghitung `pollKey` deterministik untuk kombinasi seri, kategori, dan roundId.
  static String buildPollKey({
    required String series,
    required PollCategory category,
    String? roundId,
  }) {
    final normSeries = series.trim().toLowerCase();
    switch (category) {
      case PollCategory.seasonFavorite:
        return normSeries; // kompatibel dengan vote lama f1_<uid> / motogp_<uid>
      case PollCategory.racePoll:
        final normRound = (roundId ?? 'r01').trim().toLowerCase();
        return '${normSeries}_race_$normRound';
      case PollCategory.bestTeam:
        return '${normSeries}_team';
    }
  }

  /// Normalisasi ID kandidat deterministik (contoh: `'f1_franco_colapinto'`).
  static String buildRiderId(String series, String riderName) {
    final normSeries = series.trim().toLowerCase();
    final slug = riderName
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('à', 'a')
        .replaceAll('ä', 'a')
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ı', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ö', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n')
        .replaceAll('ğ', 'g')
        .replaceAll('ş', 's')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return '${normSeries}_$slug';
  }

  /// Ambil seluruh kandidat pembalap/rider 2026 dari `TeamCatalog` + `MotorsportProfiles`.
  List<VotingRiderCandidate> candidatesForSeries(String series) {
    final normSeries = series.trim().toLowerCase();
    final teams = TeamCatalog.allTeams.where((t) => t.series == normSeries);
    final candidates = <VotingRiderCandidate>[];

    for (final team in teams) {
      for (final riderName in team.riders2026) {
        final profile = MotorsportProfiles.findDriver(riderName);
        final fallbackCode = riderName
            .replaceAll(RegExp(r'[^A-Za-z]'), '')
            .toUpperCase();
        candidates.add(
          VotingRiderCandidate(
            riderId: buildRiderId(normSeries, riderName),
            riderName: riderName,
            teamName: team.name,
            series: normSeries,
            number: profile?.number ?? '',
            code: profile?.code ??
                (fallbackCode.length >= 3
                    ? fallbackCode.substring(0, 3)
                    : fallbackCode),
            teamColorValue: team.colorValue,
            wikiTitle: profile?.wikiTitle,
          ),
        );
      }
    }
    return candidates;
  }

  /// Ambil seluruh kandidat Tim / Konstruktor 2026 untuk kategori Best Team.
  List<VotingRiderCandidate> teamCandidatesForSeries(String series) {
    final normSeries = series.trim().toLowerCase();
    final teams = TeamCatalog.allTeams.where((t) => t.series == normSeries);
    return teams.map((team) {
      return VotingRiderCandidate(
        riderId: team.id,
        riderName: team.name,
        teamName: team.riders2026.join(' · '),
        series: normSeries,
        number: '',
        code: team.code,
        teamColorValue: team.colorValue,
        isTeam: true,
      );
    }).toList();
  }

  /// Ambil daftar kandidat sesuai kategori poll aktif.
  List<VotingRiderCandidate> candidatesForCategory({
    required String series,
    required PollCategory category,
  }) {
    if (category == PollCategory.bestTeam) {
      return teamCandidatesForSeries(series);
    }
    return candidatesForSeries(series);
  }

  /// Stream real-time seluruh suara untuk [series] dan [pollKey].
  /// Query tetap menggunakan single-field `where('series', isEqualTo: normSeries)`
  /// agar tidak memerlukan composite index baru dan 100% kompatibel dengan vote lama.
  Stream<SeriesVoteSnapshot> streamVotes(
    String series, {
    String? pollKey,
    PollCategory category = PollCategory.seasonFavorite,
    String? currentUid,
  }) {
    final normSeries = series.trim().toLowerCase();
    final normPollKey = (pollKey != null && pollKey.trim().isNotEmpty)
        ? pollKey.trim().toLowerCase()
        : buildPollKey(series: normSeries, category: category);
    final candidates = candidatesForCategory(
      series: normSeries,
      category: category,
    );

    if (!FirebaseBootstrap.isInitialized) {
      return Stream.value(
        SeriesVoteSnapshot(
          series: normSeries,
          pollKey: normPollKey,
          totalVotes: 0,
          userVotedRiderId: null,
          userVotedRiderName: null,
          rankings: candidates
              .map(
                (c) => RiderVoteTally(
                  candidate: c,
                  votes: 0,
                  percentage: 0.0,
                ),
              )
              .toList(),
        ),
      );
    }

    return _votesRef
        .where('series', isEqualTo: normSeries)
        .snapshots()
        .map((snap) {
      final counts = <String, int>{};
      String? userVotedRiderId;
      String? userVotedRiderName;

      for (final doc in snap.docs) {
        final data = doc.data();
        final rawPollKey = ((data['pollKey'] as String?) ?? '').trim().toLowerCase();
        // Dokumen lama tanpa `pollKey` dianggap milik Season Favorite (`f1` / `motogp`)
        final effectivePollKey = rawPollKey.isNotEmpty ? rawPollKey : normSeries;
        if (effectivePollKey != normPollKey) continue;

        final riderId = ((data['riderId'] as String?) ?? '').trim();
        if (riderId.isEmpty) continue;
        counts[riderId] = (counts[riderId] ?? 0) + 1;

        final docUid = ((data['uid'] as String?) ?? '').trim();
        if (currentUid != null &&
            currentUid.isNotEmpty &&
            (docUid == currentUid || doc.id == '${normPollKey}_$currentUid')) {
          userVotedRiderId = riderId;
          userVotedRiderName = ((data['riderName'] as String?) ?? '').trim();
        }
      }

      final totalVotes = counts.values.fold<int>(0, (acc, v) => acc + v);
      final rankings = <RiderVoteTally>[];

      for (final c in candidates) {
        final v = counts[c.riderId] ?? 0;
        final pct = totalVotes > 0 ? (v / totalVotes) * 100.0 : 0.0;
        rankings.add(
          RiderVoteTally(
            candidate: c,
            votes: v,
            percentage: pct,
          ),
        );
      }

      // Urutkan dari suara terbanyak, lalu alfabetis bila seri
      rankings.sort((a, b) {
        final byVotes = b.votes.compareTo(a.votes);
        if (byVotes != 0) return byVotes;
        return a.candidate.riderName.compareTo(b.candidate.riderName);
      });

      if (userVotedRiderId != null &&
          (userVotedRiderName == null || userVotedRiderName.isEmpty)) {
        for (final c in candidates) {
          if (c.riderId == userVotedRiderId) {
            userVotedRiderName = c.riderName;
            break;
          }
        }
      }

      return SeriesVoteSnapshot(
        series: normSeries,
        pollKey: normPollKey,
        totalVotes: totalVotes,
        userVotedRiderId: userVotedRiderId,
        userVotedRiderName: userVotedRiderName,
        rankings: rankings,
      );
    });
  }

  /// Create atau Update pilihan vote user pada dokumen `rider_votes/${pollKey}_${uid}`.
  Future<void> submitOrChangeVote({
    required String series,
    String? pollKey,
    required String uid,
    required VotingRiderCandidate candidate,
    required String voterName,
  }) async {
    if (!FirebaseBootstrap.isInitialized) {
      throw Exception('Firebase belum aktif.');
    }
    final normSeries = series.trim().toLowerCase();
    final normPollKey = (pollKey != null && pollKey.trim().isNotEmpty)
        ? pollKey.trim().toLowerCase()
        : normSeries;
    final docId = '${normPollKey}_$uid';
    final docRef = _votesRef.doc(docId);

    try {
      final nowTs = FieldValue.serverTimestamp();
      await docRef.set(
        {
          'pollKey': normPollKey,
          'uid': uid,
          'series': normSeries,
          'riderId': candidate.riderId,
          'riderName': candidate.riderName,
          'teamName': candidate.teamName,
          'voterName':
              voterName.trim().isNotEmpty ? voterName.trim() : 'Paddock Member',
          'createdAt': nowTs,
          'updatedAt': nowTs,
        },
        SetOptions(merge: true),
      );
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('[VotingService.submitOrChangeVote] ${e.code}: ${e.message}');
      }
      throw Exception('${e.message ?? 'Gagal menyimpan vote.'} [${e.code}]');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[VotingService.submitOrChangeVote] $e');
      }
      rethrow;
    }
  }

  /// Delete / batalkan vote user untuk [pollKey] (`rider_votes/${pollKey}_${uid}`).
  Future<void> deleteVote(
    String series,
    String uid, {
    String? pollKey,
  }) async {
    if (!FirebaseBootstrap.isInitialized) {
      throw Exception('Firebase belum aktif.');
    }
    final normSeries = series.trim().toLowerCase();
    final normPollKey = (pollKey != null && pollKey.trim().isNotEmpty)
        ? pollKey.trim().toLowerCase()
        : normSeries;
    final docId = '${normPollKey}_$uid';

    try {
      await _votesRef.doc(docId).delete();
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('[VotingService.deleteVote] ${e.code}: ${e.message}');
      }
      throw Exception('${e.message ?? 'Gagal membatalkan vote.'} [${e.code}]');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[VotingService.deleteVote] $e');
      }
      rethrow;
    }
  }
}
