import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../data/motorsport_profiles.dart';
import '../data/team_catalog.dart';
import 'firebase_bootstrap.dart';

/// Kandidat rider/driver untuk Voting Rider (diambil langsung dari TeamCatalog & MotorsportProfiles).
class VotingRiderCandidate {
  final String riderId;
  final String riderName;
  final String teamName;
  final String series; // 'f1' | 'motogp'
  final String number;
  final String code;
  final int teamColorValue;
  final String? wikiTitle;

  const VotingRiderCandidate({
    required this.riderId,
    required this.riderName,
    required this.teamName,
    required this.series,
    required this.number,
    required this.code,
    required this.teamColorValue,
    this.wikiTitle,
  });
}

/// Hasil agregasi per rider.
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

/// Snapshot hasil voting real-time untuk satu seri ('f1' atau 'motogp').
class SeriesVoteSnapshot {
  final String series;
  final int totalVotes;
  final String? userVotedRiderId;
  final String? userVotedRiderName;
  final List<RiderVoteTally> rankings;

  const SeriesVoteSnapshot({
    required this.series,
    required this.totalVotes,
    required this.userVotedRiderId,
    required this.userVotedRiderName,
    required this.rankings,
  });
}

/// Service CRUD real-time untuk koleksi Firestore `rider_votes`.
///
/// Skema dokumen:
/// - Koleksi: `rider_votes`
/// - Doc ID: `${series}_${uid}` (`series` wajib huruf kecil: `'f1'` atau `'motogp'`)
/// - Field: `uid`, `series`, `riderId`, `riderName`, `teamName`, `voterName`, `createdAt`, `updatedAt`.
class VotingService {
  VotingService._();

  static final VotingService instance = VotingService._();

  static const String _collection = 'rider_votes';

  CollectionReference<Map<String, dynamic>> get _votesRef =>
      FirebaseFirestore.instance.collection(_collection);

  /// Normalisasi ID rider deterministik (contoh: `'f1_max_verstappen'`).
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

  /// Ambil seluruh kandidat rider 2026 dari `TeamCatalog` + `MotorsportProfiles` tanpa duplikasi data.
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

  /// Stream real-time seluruh suara untuk [series] (`'f1'` atau `'motogp'`).
  Stream<SeriesVoteSnapshot> streamVotes(
    String series, {
    String? currentUid,
  }) {
    final normSeries = series.trim().toLowerCase();
    final candidates = candidatesForSeries(normSeries);

    if (!FirebaseBootstrap.isInitialized) {
      return Stream.value(
        SeriesVoteSnapshot(
          series: normSeries,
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
        final riderId = ((data['riderId'] as String?) ?? '').trim();
        if (riderId.isEmpty) continue;
        counts[riderId] = (counts[riderId] ?? 0) + 1;

        final docUid = ((data['uid'] as String?) ?? '').trim();
        if (currentUid != null &&
            currentUid.isNotEmpty &&
            (docUid == currentUid || doc.id == '${normSeries}_$currentUid')) {
          userVotedRiderId = riderId;
          userVotedRiderName = ((data['riderName'] as String?) ?? '').trim();
        }
      }

      final totalVotes = counts.values.fold<int>(0, (acc, v) => acc + v);
      final knownIds = <String>{};
      final rankings = <RiderVoteTally>[];

      for (final c in candidates) {
        knownIds.add(c.riderId);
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
        totalVotes: totalVotes,
        userVotedRiderId: userVotedRiderId,
        userVotedRiderName: userVotedRiderName,
        rankings: rankings,
      );
    });
  }

  /// Create atau Update pilihan vote user pada dokumen `rider_votes/${series}_${uid}`.
  Future<void> submitOrChangeVote({
    required String series,
    required String uid,
    required VotingRiderCandidate candidate,
    required String voterName,
  }) async {
    if (!FirebaseBootstrap.isInitialized) {
      throw Exception('Firebase belum aktif.');
    }
    final normSeries = series.trim().toLowerCase();
    final docId = '${normSeries}_$uid';
    final docRef = _votesRef.doc(docId);

    try {
      final nowTs = FieldValue.serverTimestamp();
      await docRef.set(
        {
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

  /// Delete / batalkan vote user untuk [series] (`rider_votes/${series}_${uid}`).
  Future<void> deleteVote(String series, String uid) async {
    if (!FirebaseBootstrap.isInitialized) {
      throw Exception('Firebase belum aktif.');
    }
    final normSeries = series.trim().toLowerCase();
    final docId = '${normSeries}_$uid';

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
