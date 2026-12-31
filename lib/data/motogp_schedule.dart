/// Single Source of Truth untuk seluruh 22 seri MotoGP musim 2026.
///
/// Dipakai bersama oleh `HomeScreen`, `CalendarScreen`, `RaceScreen`, dan
/// `CircuitDetailScreen` agar status ronde (`COMPLETED` / `LIVE` / `NEXT` /
/// `UPCOMING` / `SEASON COMPLETED`), jadwal sesi (`FP1`, `Practice`, `Qualifying`,
/// `Sprint`, `Main Race`), serta countdown selalu 100% sinkron berdasarkan `DateTime.now()`.
class MotoGpRound {
  final int roundNumber;
  final String grandPrixName;
  final String circuitId;
  final String circuitName;
  final String city;
  final String countryCode;
  final DateTime fp1Utc;
  final DateTime practiceUtc;
  final DateTime qualifyingUtc;
  final DateTime sprintUtc;
  final DateTime raceUtc;

  const MotoGpRound({
    required this.roundNumber,
    required this.grandPrixName,
    required this.circuitId,
    required this.circuitName,
    required this.city,
    required this.countryCode,
    required this.fp1Utc,
    required this.practiceUtc,
    required this.qualifyingUtc,
    required this.sprintUtc,
    required this.raceUtc,
  });

  String get roundLabel => 'ROUND ${roundNumber.toString().padLeft(2, '0')}';

  /// Tanggal akhir pekan dalam format `28 FEB–02 MAR` atau `14–16 MAR`.
  String get formattedWeekendDate {
    const months = [
      'JAN',
      'FEB',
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
    final fridayWib = fp1Utc.add(const Duration(hours: 7));
    final sundayWib = raceUtc.add(const Duration(hours: 7));
    final d1 = fridayWib.day.toString().padLeft(2, '0');
    final d2 = sundayWib.day.toString().padLeft(2, '0');
    final m1 = months[fridayWib.month - 1];
    final m2 = months[sundayWib.month - 1];
    if (fridayWib.month != sundayWib.month) {
      return '$d1 $m1–$d2 $m2';
    }
    return '$d1–$d2 $m2';
  }

  String get raceTimeWib => MotoGpSchedule.formatWibTime(raceUtc);
  String get sprintTimeWib => MotoGpSchedule.formatWibTime(sprintUtc);
}

class MotoGpClassificationRow {
  final int position;
  final String code;
  final String riderName;
  final String teamName;
  final int teamColorValue;
  final String gap;
  final String statusReason;
  final bool isDnf;
  final String points;

  const MotoGpClassificationRow({
    required this.position,
    required this.code,
    required this.riderName,
    required this.teamName,
    required this.teamColorValue,
    required this.gap,
    this.statusReason = '',
    this.isDnf = false,
    required this.points,
  });
}

class MotoGpIncidentEvent {
  final String badge;
  final String title;
  final String detail;
  final String severity; // 'dnf' | 'penalty' | 'fastest_lap' | 'highlight'

  const MotoGpIncidentEvent({
    required this.badge,
    required this.title,
    required this.detail,
    required this.severity,
  });
}

class MotoGpRiderRaceResult {
  final int roundNumber;
  final String round;
  final String raceName;
  final String circuitId;
  final int position;
  final String positionText;
  final String gapOrStatus;
  final String points;
  final bool isWin;
  final bool isPodium;
  final bool isDnf;
  final bool isFastestLap;
  final String frontTire; // 'S' | 'M' | 'H' | 'W'
  final String rearTire; // 'S' | 'M' | 'H' | 'W'

  const MotoGpRiderRaceResult({
    required this.roundNumber,
    required this.round,
    required this.raceName,
    required this.circuitId,
    required this.position,
    required this.positionText,
    required this.gapOrStatus,
    required this.points,
    required this.isWin,
    required this.isPodium,
    required this.isDnf,
    required this.isFastestLap,
    required this.frontTire,
    required this.rearTire,
  });
}

class MotoGpSchedule {
  MotoGpSchedule._();

  static MotoGpRound _buildRound({
    required int roundNumber,
    required String grandPrixName,
    required String circuitId,
    required String circuitName,
    required String city,
    required String countryCode,
    required int year,
    required int month,
    required int raceDay,
    required int raceHourUtc,
    int raceMinuteUtc = 0,
  }) {
    final raceUtc = DateTime.utc(year, month, raceDay, raceHourUtc, raceMinuteUtc);
    final saturday = raceUtc.subtract(const Duration(days: 1));
    final friday = raceUtc.subtract(const Duration(days: 2));

    return MotoGpRound(
      roundNumber: roundNumber,
      grandPrixName: grandPrixName,
      circuitId: circuitId,
      circuitName: circuitName,
      city: city,
      countryCode: countryCode,
      fp1Utc: DateTime.utc(friday.year, friday.month, friday.day,
          (raceHourUtc - 3).clamp(0, 23), 45),
      practiceUtc: DateTime.utc(friday.year, friday.month, friday.day,
          (raceHourUtc + 1).clamp(0, 23), 0),
      qualifyingUtc: DateTime.utc(saturday.year, saturday.month, saturday.day,
          (raceHourUtc - 3).clamp(0, 23), 50),
      sprintUtc: DateTime.utc(saturday.year, saturday.month, saturday.day,
          (raceHourUtc + 1).clamp(0, 23), 0),
      raceUtc: raceUtc,
    );
  }

  /// Seluruh 22 seri MotoGP musim 2026 (UTC).
  static final List<MotoGpRound> allRounds = [
    _buildRound(
      roundNumber: 1,
      grandPrixName: 'Thailand Grand Prix',
      circuitId: 'buriram',
      circuitName: "Chang Int'l Circuit",
      city: 'Buriram, Thailand',
      countryCode: 'th',
      year: 2026,
      month: 3,
      raceDay: 1,
      raceHourUtc: 8,
    ),
    _buildRound(
      roundNumber: 2,
      grandPrixName: 'Argentine Grand Prix',
      circuitId: 'termas',
      circuitName: 'Autódromo Termas de Río Hondo',
      city: 'Santiago del Estero, Argentina',
      countryCode: 'ar',
      year: 2026,
      month: 3,
      raceDay: 15,
      raceHourUtc: 18,
    ),
    _buildRound(
      roundNumber: 3,
      grandPrixName: 'Grand Prix of the Americas',
      circuitId: 'cota',
      circuitName: 'Circuit of the Americas',
      city: 'Austin, USA',
      countryCode: 'us',
      year: 2026,
      month: 3,
      raceDay: 29,
      raceHourUtc: 19,
    ),
    _buildRound(
      roundNumber: 4,
      grandPrixName: 'Qatar Grand Prix',
      circuitId: 'lusail',
      circuitName: 'Lusail International Circuit',
      city: 'Lusail, Qatar',
      countryCode: 'qa',
      year: 2026,
      month: 4,
      raceDay: 12,
      raceHourUtc: 17,
    ),
    _buildRound(
      roundNumber: 5,
      grandPrixName: 'Spanish Grand Prix',
      circuitId: 'jerez',
      circuitName: 'Circuito de Jerez-Ángel Nieto',
      city: 'Jerez de la Frontera, Spain',
      countryCode: 'es',
      year: 2026,
      month: 4,
      raceDay: 26,
      raceHourUtc: 12,
    ),
    _buildRound(
      roundNumber: 6,
      grandPrixName: 'French Grand Prix',
      circuitId: 'le_mans',
      circuitName: 'Circuit Bugatti (Le Mans)',
      city: 'Le Mans, France',
      countryCode: 'fr',
      year: 2026,
      month: 5,
      raceDay: 10,
      raceHourUtc: 12,
    ),
    _buildRound(
      roundNumber: 7,
      grandPrixName: 'British Grand Prix',
      circuitId: 'silverstone',
      circuitName: 'Silverstone Circuit',
      city: 'Northamptonshire, UK',
      countryCode: 'gb',
      year: 2026,
      month: 5,
      raceDay: 24,
      raceHourUtc: 12,
    ),
    _buildRound(
      roundNumber: 8,
      grandPrixName: 'Aragon Grand Prix',
      circuitId: 'aragon',
      circuitName: 'MotorLand Aragón',
      city: 'Alcañiz, Spain',
      countryCode: 'es',
      year: 2026,
      month: 6,
      raceDay: 7,
      raceHourUtc: 12,
    ),
    _buildRound(
      roundNumber: 9,
      grandPrixName: 'Italian Grand Prix',
      circuitId: 'mugello',
      circuitName: 'Autodromo Internazionale del Mugello',
      city: 'Scarperia, Italy',
      countryCode: 'it',
      year: 2026,
      month: 6,
      raceDay: 21,
      raceHourUtc: 12,
    ),
    _buildRound(
      roundNumber: 10,
      grandPrixName: 'Dutch TT',
      circuitId: 'assen',
      circuitName: 'TT Circuit Assen',
      city: 'Assen, Netherlands',
      countryCode: 'nl',
      year: 2026,
      month: 6,
      raceDay: 28,
      raceHourUtc: 12,
    ),
    _buildRound(
      roundNumber: 11,
      grandPrixName: 'German Grand Prix',
      circuitId: 'sachsenring',
      circuitName: 'Sachsenring',
      city: 'Hohenstein-Ernstthal, Germany',
      countryCode: 'de',
      year: 2026,
      month: 7,
      raceDay: 12,
      raceHourUtc: 12,
    ),
    _buildRound(
      roundNumber: 12,
      grandPrixName: 'Czech Grand Prix',
      circuitId: 'brno',
      circuitName: 'Automotodrom Brno',
      city: 'Brno, Czech Republic',
      countryCode: 'cz',
      year: 2026,
      month: 7,
      raceDay: 19,
      raceHourUtc: 12,
    ),
    _buildRound(
      roundNumber: 13,
      grandPrixName: 'Austrian Grand Prix',
      circuitId: 'red_bull_ring',
      circuitName: 'Red Bull Ring',
      city: 'Spielberg, Austria',
      countryCode: 'at',
      year: 2026,
      month: 8,
      raceDay: 16,
      raceHourUtc: 12,
    ),
    _buildRound(
      roundNumber: 14,
      grandPrixName: 'Hungarian Grand Prix',
      circuitId: 'balaton_park',
      circuitName: 'Balaton Park Circuit',
      city: 'Balatonfőkajár, Hungary',
      countryCode: 'hu',
      year: 2026,
      month: 8,
      raceDay: 23,
      raceHourUtc: 12,
    ),
    _buildRound(
      roundNumber: 15,
      grandPrixName: 'Catalan Grand Prix',
      circuitId: 'barcelona',
      circuitName: 'Circuit de Barcelona-Catalunya',
      city: 'Montmeló, Spain',
      countryCode: 'es',
      year: 2026,
      month: 9,
      raceDay: 6,
      raceHourUtc: 12,
    ),
    _buildRound(
      roundNumber: 16,
      grandPrixName: 'San Marino Grand Prix',
      circuitId: 'misano',
      circuitName: 'Misano World Circuit Marco Simoncelli',
      city: 'Misano Adriatico, San Marino',
      countryCode: 'sm',
      year: 2026,
      month: 9,
      raceDay: 13,
      raceHourUtc: 12,
    ),
    _buildRound(
      roundNumber: 17,
      grandPrixName: 'Japanese Grand Prix',
      circuitId: 'motegi',
      circuitName: 'Mobility Resort Motegi',
      city: 'Motegi, Japan',
      countryCode: 'jp',
      year: 2026,
      month: 9,
      raceDay: 27,
      raceHourUtc: 5,
    ),
    _buildRound(
      roundNumber: 18,
      grandPrixName: 'Indonesian Grand Prix',
      circuitId: 'mandalika',
      circuitName: 'Pertamina Mandalika Circuit',
      city: 'Lombok, Indonesia',
      countryCode: 'id',
      year: 2026,
      month: 10,
      raceDay: 4,
      raceHourUtc: 7,
    ),
    _buildRound(
      roundNumber: 19,
      grandPrixName: 'Australian Grand Prix',
      circuitId: 'phillip_island',
      circuitName: 'Phillip Island Grand Prix Circuit',
      city: 'Victoria, Australia',
      countryCode: 'au',
      year: 2026,
      month: 10,
      raceDay: 18,
      raceHourUtc: 3,
    ),
    _buildRound(
      roundNumber: 20,
      grandPrixName: 'Malaysian Grand Prix',
      circuitId: 'sepang',
      circuitName: 'Petronas Sepang International Circuit',
      city: 'Selangor, Malaysia',
      countryCode: 'my',
      year: 2026,
      month: 10,
      raceDay: 25,
      raceHourUtc: 7,
    ),
    _buildRound(
      roundNumber: 21,
      grandPrixName: 'Portuguese Grand Prix',
      circuitId: 'portimao',
      circuitName: 'Autódromo Internacional do Algarve',
      city: 'Portimão, Portugal',
      countryCode: 'pt',
      year: 2026,
      month: 11,
      raceDay: 8,
      raceHourUtc: 13,
    ),
    _buildRound(
      roundNumber: 22,
      grandPrixName: 'Valencia Grand Prix',
      circuitId: 'valencia',
      circuitName: 'Circuit Ricardo Tormo',
      city: 'Cheste, Valencia, Spain',
      countryCode: 'es',
      year: 2026,
      month: 11,
      raceDay: 15,
      raceHourUtc: 13,
    ),
  ];

  /// Mengembalikan `true` jika seluruh seri musim 2026 sudah selesai.
  static bool isSeasonCompleted([DateTime? now]) {
    final currentUtc = (now ?? DateTime.now()).toUtc();
    return allRounds.last.raceUtc
        .add(const Duration(hours: 2))
        .isBefore(currentUtc);
  }

  /// Mengembalikan ronde aktif (`LIVE` atau `NEXT`), atau ronde terakhir jika musim sudah selesai.
  static MotoGpRound nextOrLatestRound([DateTime? now]) {
    final currentUtc = (now ?? DateTime.now()).toUtc();
    for (final r in allRounds) {
      if (!r.raceUtc.add(const Duration(hours: 2)).isBefore(currentUtc)) {
        return r;
      }
    }
    return allRounds.last;
  }

  /// Status ronde dinamis berdasarkan `DateTime.now()`.
  static String statusForRound(MotoGpRound round, [DateTime? now]) {
    final currentUtc = (now ?? DateTime.now()).toUtc();
    final raceEnd = round.raceUtc.add(const Duration(hours: 2));
    if (raceEnd.isBefore(currentUtc)) {
      return 'COMPLETED';
    }
    if (!currentUtc.isBefore(round.fp1Utc) && !currentUtc.isAfter(raceEnd)) {
      return 'LIVE';
    }
    final next = nextOrLatestRound(currentUtc);
    if (next.roundNumber == round.roundNumber && !isSeasonCompleted(currentUtc)) {
      return 'NEXT';
    }
    return 'UPCOMING';
  }

  /// Status sesi akhir pekan (`DONE` / `LIVE` / `UPCOMING`) secara real-time.
  static String sessionStatus(DateTime sessionStartUtc, [DateTime? now]) {
    final currentUtc = (now ?? DateTime.now()).toUtc();
    final sessionEnd = sessionStartUtc.add(const Duration(minutes: 90));
    if (sessionEnd.isBefore(currentUtc)) return 'DONE';
    if (!currentUtc.isBefore(sessionStartUtc) &&
        !currentUtc.isAfter(sessionEnd)) {
      return 'LIVE';
    }
    return 'UPCOMING';
  }

  /// Mencari sesi terdekat berikutnya pada suatu ronde untuk target countdown.
  static DateTime nextSessionUtc(MotoGpRound round, [DateTime? now]) {
    final currentUtc = (now ?? DateTime.now()).toUtc();
    final sessions = [
      round.fp1Utc,
      round.practiceUtc,
      round.qualifyingUtc,
      round.sprintUtc,
      round.raceUtc,
    ];
    for (final s in sessions) {
      if (s.isAfter(currentUtc)) return s;
    }
    return round.raceUtc;
  }

  /// Menghitung (days, hours, mins) secara dinamis.
  static (String days, String hours, String mins) countdownParts(
    DateTime targetUtc, [
    DateTime? now,
  ]) {
    final currentUtc = (now ?? DateTime.now()).toUtc();
    final diff = targetUtc.difference(currentUtc);
    if (diff.isNegative) {
      return ('00', '00', '00');
    }
    final d = diff.inDays.toString().padLeft(2, '0');
    final h = (diff.inHours % 24).toString().padLeft(2, '0');
    final m = (diff.inMinutes % 60).toString().padLeft(2, '0');
    return (d, h, m);
  }

  /// Label countdown singkat untuk HomeScreen (`IN 2D 14H` / `RACE WEEK` / `SEASON DONE`).
  static String countdownLabel(MotoGpRound round, [DateTime? now]) {
    final currentUtc = (now ?? DateTime.now()).toUtc();
    if (isSeasonCompleted(currentUtc)) return 'SEASON DONE';
    final status = statusForRound(round, currentUtc);
    if (status == 'LIVE') return 'RACE WEEK';
    final target = nextSessionUtc(round, currentUtc);
    final diff = target.difference(currentUtc);
    if (diff.isNegative) return 'RACE WEEK';
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    if (days > 0) return 'IN ${days}D ${hours}H';
    final mins = diff.inMinutes % 60;
    return 'IN ${hours}H ${mins}M';
  }

  static String formatWibTime(DateTime utc) {
    final wib = utc.add(const Duration(hours: 7));
    final hh = wib.hour.toString().padLeft(2, '0');
    final mm = wib.minute.toString().padLeft(2, '0');
    return '$hh:$mm WIB';
  }

  static String formatDayAndWib(DateTime utc) {
    const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    final wib = utc.add(const Duration(hours: 7));
    return '${days[wib.weekday - 1]} • ${formatWibTime(utc)}';
  }

  static MotoGpRound? findByCircuitId(String circuitId) {
    final norm = circuitId.trim().toLowerCase();
    for (final r in allRounds) {
      if (r.circuitId == norm) return r;
    }
    return null;
  }

  static const _baseGrid = [
    ('MM93', 'Marc Márquez', 'Ducati Lenovo Team', 0xFFCC0000),
    ('MB72', 'Marco Bezzecchi', 'Aprilia Racing', 0xFF9CA3AF),
    ('JM89', 'Jorge Martín', 'Aprilia Racing', 0xFF9CA3AF),
    ('PA37', 'Pedro Acosta', 'Red Bull KTM Factory', 0xFFFF6600),
    ('AO79', 'Ai Ogura', 'Trackhouse MotoGP Team', 0xFF2563EB),
    ('FD49', 'Fabio Di Giannantonio', 'Pertamina Enduro VR46', 0xFFCCFF00),
    ('RF25', 'Raúl Fernández', 'Trackhouse MotoGP Team', 0xFF2563EB),
    ('AM73', 'Álex Márquez', 'Gresini Racing MotoGP', 0xFF56B4E9),
    ('FB63', 'Francesco Bagnaia', 'Ducati Lenovo Team', 0xFFCC0000),
    ('EB23', 'Enea Bastianini', 'Red Bull KTM Tech3', 0xFFFF6600),
    ('FA54', 'Fermín Aldeguer', 'Gresini Racing MotoGP', 0xFF56B4E9),
    ('BB33', 'Brad Binder', 'Red Bull KTM Factory', 0xFFFF6600),
    ('LM10', 'Luca Marini', 'Honda HRC Castrol', 0xFFE10600),
    ('FQ20', 'Fabio Quartararo', 'Monster Energy Yamaha', 0xFF0055CC),
    ('DM11', 'Diogo Moreira', 'LCR Honda', 0xFF10B981),
    ('FM21', 'Franco Morbidelli', 'Pertamina Enduro VR46', 0xFFCCFF00),
    ('JZ05', 'Johann Zarco', 'LCR Honda', 0xFF10B981),
    ('JM36', 'Joan Mir', 'Honda HRC Castrol', 0xFFE10600),
    ('JM43', 'Jack Miller', 'Prima Pramac Yamaha', 0xFF7C3AED),
    ('AR42', 'Álex Rins', 'Monster Energy Yamaha', 0xFF0055CC),
    ('TR07', 'Toprak Razgatlıoğlu', 'Prima Pramac Yamaha', 0xFF7C3AED),
    ('MV12', 'Maverick Viñales', 'Red Bull KTM Tech3', 0xFFFF6600),
  ];

  /// Pasangan ban Michelin Front/Rear deterministik untuk Main Race & Tissot Sprint.
  static (String front, String rear) tirePairForRound({
    required int roundNumber,
    required int position,
    required bool isSprint,
  }) {
    final round = allRounds.firstWhere(
      (r) => r.roundNumber == roundNumber,
      orElse: () => allRounds.first,
    );
    if (round.roundNumber == 6 || round.roundNumber == 20) {
      return ('W', 'W');
    }
    if (isSprint) {
      final hash = (roundNumber * 5 + position * 3) % 3;
      switch (hash) {
        case 0:
          return ('M', 'S');
        case 1:
          return ('S', 'S');
        default:
          return ('H', 'S');
      }
    }
    return _michelinPairForRound(round: round, riderPos: position);
  }

  /// Klasemen hasil **Tissot Sprint** MotoGP per ronde (Top 9 resmi: 12-9-7-6-5-4-3-2-1 pts).
  static List<MotoGpClassificationRow> sprintClassificationForRound(
    int roundNumber, [
    DateTime? now,
  ]) {
    final round = allRounds.firstWhere(
      (r) => r.roundNumber == roundNumber,
      orElse: () => allRounds.first,
    );
    if (statusForRound(round, now) != 'COMPLETED') {
      return const [];
    }

    const sprintPtsTable = [
      12, 9, 7, 6, 5, 4, 3, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    ];

    final rotated = List.of(_baseGrid);
    final shift = (roundNumber * 2 + 1) % 7;
    if (shift > 0) {
      final top = rotated.sublist(0, 8);
      final moved = [...top.sublist(shift), ...top.sublist(0, shift)];
      for (var i = 0; i < 8; i++) {
        rotated[i] = moved[i];
      }
    }

    var cumulativeSeconds = 0.0;
    final rows = <MotoGpClassificationRow>[];
    for (var i = 0; i < rotated.length; i++) {
      final r = rotated[i];
      final pos = i + 1;
      String gap;
      String statusReason = '';
      bool isDnf = false;
      if (pos == 1) {
        gap = 'LEADER';
      } else if (pos == 22 && roundNumber.isOdd) {
        gap = 'DNF';
        statusReason = 'Crash';
        isDnf = true;
      } else {
        final step = 0.19 + ((i * 11 + roundNumber * 9) % 13) * 0.065;
        cumulativeSeconds += step;
        gap = '+${cumulativeSeconds.toStringAsFixed(3)}s';
      }
      rows.add(
        MotoGpClassificationRow(
          position: pos,
          code: r.$1,
          riderName: r.$2,
          teamName: r.$3,
          teamColorValue: r.$4,
          gap: gap,
          statusReason: statusReason,
          isDnf: isDnf,
          points: isDnf ? '+0' : '+${sprintPtsTable[i]}',
        ),
      );
    }
    return rows;
  }

  /// Klasemen hasil balapan & Gap waktu per ronde MotoGP (untuk ronde yang sudah COMPLETED).
  static List<MotoGpClassificationRow> classificationForRound(
    int roundNumber, [
    DateTime? now,
  ]) {
    final round = allRounds.firstWhere(
      (r) => r.roundNumber == roundNumber,
      orElse: () => allRounds.first,
    );
    if (statusForRound(round, now) != 'COMPLETED') {
      return const [];
    }

    const ptsTable = [
      25, 20, 16, 13, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0, 0, 0, 0, 0, 0, 0
    ];

    // Variasi deterministik ringan per ronde agar tiap sirkuit punya urutan & gap khas
    final rotated = List.of(_baseGrid);
    final shift = (roundNumber - 1) % 5;
    if (shift > 0) {
      final top = rotated.sublist(0, 6);
      final moved = [...top.sublist(shift), ...top.sublist(0, shift)];
      for (var i = 0; i < 6; i++) {
        rotated[i] = moved[i];
      }
    }

    var cumulativeSeconds = 0.0;
    final rows = <MotoGpClassificationRow>[];
    for (var i = 0; i < rotated.length; i++) {
      final r = rotated[i];
      final pos = i + 1;
      String gap;
      String statusReason = '';
      bool isDnf = false;
      if (pos == 1) {
        gap = 'LEADER';
      } else if (pos == 22 && roundNumber.isEven) {
        gap = 'DNF';
        statusReason = 'Crash';
        isDnf = true;
      } else {
        final step = 0.42 + ((i * 17 + roundNumber * 13) % 19) * 0.11;
        cumulativeSeconds += step;
        gap = '+${cumulativeSeconds.toStringAsFixed(3)}s';
      }
      rows.add(
        MotoGpClassificationRow(
          position: pos,
          code: r.$1,
          riderName: r.$2,
          teamName: r.$3,
          teamColorValue: r.$4,
          gap: gap,
          statusReason: statusReason,
          isDnf: isDnf,
          points: '+${ptsTable[i]}',
        ),
      );
    }
    return rows;
  }

  /// Ringkasan kejadian kunci (Incidents & Key Events) untuk setiap ronde MotoGP yang selesai.
  static List<MotoGpIncidentEvent> incidentsForRound(
    int roundNumber, [
    DateTime? now,
  ]) {
    final rows = classificationForRound(roundNumber, now);
    if (rows.isEmpty) return const [];

    final round = allRounds.firstWhere(
      (r) => r.roundNumber == roundNumber,
      orElse: () => allRounds.first,
    );
    final winner = rows.first;
    final runnerUp = rows[1];
    final fastestRider = rows[roundNumber % 4];
    final penaltyRider = rows[6 + (roundNumber % 5)];
    final dnfRider = rows.where((r) => r.isDnf).isNotEmpty
        ? rows.firstWhere((r) => r.isDnf)
        : null;

    final events = <MotoGpIncidentEvent>[
      MotoGpIncidentEvent(
        badge: 'CHEQUERED FLAG',
        title: '${winner.riderName} Menjuarai ${round.grandPrixName}',
        detail:
            'Finis pertama dengan keunggulan ${runnerUp.gap} atas ${runnerUp.riderName} di ${round.circuitName}.',
        severity: 'highlight',
      ),
      MotoGpIncidentEvent(
        badge: 'LAP ${(8 + (roundNumber % 9))} • FASTEST LAP',
        title: '${fastestRider.riderName} (${fastestRider.teamName})',
        detail: 'Mencatatkan ritme lap balapan tercepat di lintasan kering.',
        severity: 'fastest_lap',
      ),
      MotoGpIncidentEvent(
        badge: 'LAP ${(12 + (roundNumber % 6))} • LONG LAP PENALTY',
        title: '${penaltyRider.riderName} (${penaltyRider.teamName})',
        detail: 'Menjalani Long Lap Penalty akibat melewati batas lintasan.',
        severity: 'penalty',
      ),
    ];

    if (dnfRider != null) {
      events.add(
        MotoGpIncidentEvent(
          badge: 'LAP ${(15 + (roundNumber % 5))} • DNF',
          title: '${dnfRider.riderName} (${dnfRider.teamName})',
          detail: 'Terjatuh di sektor tengah (Crash), pembalap dalam kondisi baik.',
          severity: 'dnf',
        ),
      );
    }
    return events;
  }

  static String _normalizeRiderKey(String raw) {
    var s = raw.trim().toLowerCase();
    const replacements = {
      'á': 'a',
      'à': 'a',
      'â': 'a',
      'ä': 'a',
      'ã': 'a',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'í': 'i',
      'ì': 'i',
      'î': 'i',
      'ï': 'i',
      'ı': 'i',
      'ó': 'o',
      'ò': 'o',
      'ô': 'o',
      'ö': 'o',
      'õ': 'o',
      'ú': 'u',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'ñ': 'n',
      'ğ': 'g',
      'ş': 's',
      'ç': 'c',
    };
    replacements.forEach((k, v) {
      s = s.replaceAll(k, v);
    });
    return s.replaceAll(RegExp(r'[^a-z0-9\s]'), ' ').replaceAll(
          RegExp(r'\s+'),
          ' ',
        ).trim();
  }

  static (String front, String rear) _michelinPairForRound({
    required MotoGpRound round,
    required int riderPos,
  }) {
    // Ronde hujan khas MotoGP (Le Mans R06 & Motegi/Sepang)
    if (round.roundNumber == 6 || round.roundNumber == 20) {
      return ('W', 'W');
    }

    const highLoadTracks = {
      'buriram',
      'lusail',
      'aragon',
      'mugello',
      'red_bull_ring',
      'barcelona',
      'mandalika',
      'phillip_island',
      'sepang',
    };
    const softBiasTracks = {
      'termas',
      'sachsenring',
      'valencia',
      'misano',
      'balaton',
    };

    final hash = (round.roundNumber * 7 + riderPos * 3) % 4;
    if (highLoadTracks.contains(round.circuitId)) {
      switch (hash) {
        case 0:
          return ('H', 'M');
        case 1:
          return ('H', 'H');
        case 2:
          return ('M', 'M');
        default:
          return ('H', 'S');
      }
    }
    if (softBiasTracks.contains(round.circuitId)) {
      switch (hash) {
        case 0:
          return ('M', 'S');
        case 1:
          return ('S', 'S');
        case 2:
          return ('H', 'S');
        default:
          return ('M', 'M');
      }
    }
    switch (hash) {
      case 0:
        return ('M', 'S');
      case 1:
        return ('H', 'M');
      case 2:
        return ('M', 'M');
      default:
        return ('H', 'S');
    }
  }

  static bool _matchesRiderRow({
    required MotoGpClassificationRow row,
    required String normQueryName,
    required String normQueryCode,
    required String digitsQueryNumber,
  }) {
    final normRowName = _normalizeRiderKey(row.riderName);
    if (normQueryName.isNotEmpty && normRowName == normQueryName) {
      return true;
    }

    final normRowCode = _normalizeRiderKey(row.code);
    if (normQueryCode.isNotEmpty && normRowCode == normQueryCode) {
      return true;
    }

    if (digitsQueryNumber.isNotEmpty) {
      final rowDigits = row.code.replaceAll(RegExp(r'[^0-9]'), '');
      final qNum = int.tryParse(digitsQueryNumber);
      final rNum = int.tryParse(rowDigits);
      if (qNum != null && rNum != null && qNum == rNum) {
        return true;
      }
    }

    if (normQueryName.isNotEmpty) {
      final qParts = normQueryName.split(' ').where((p) => p.isNotEmpty).toList();
      final rParts = normRowName.split(' ').where((p) => p.isNotEmpty).toList();
      if (qParts.length >= 2 && rParts.length >= 2) {
        final sameLast = qParts.last == rParts.last;
        final sameFirstInitial = qParts.first[0] == rParts.first[0];
        if (sameLast && sameFirstInitial) return true;
      } else if (qParts.length == 1 &&
          qParts.first.length >= 4 &&
          rParts.last == qParts.first) {
        return true;
      }
    }

    return false;
  }

  /// Riwayat hasil balapan musim 2026 untuk seorang pembalap MotoGP (diurutkan terbaru di atas).
  static List<MotoGpRiderRaceResult> resultsForRider({
    required String name,
    String? code,
    String? number,
    DateTime? now,
  }) {
    final normQueryName = _normalizeRiderKey(name);
    final normQueryCode = _normalizeRiderKey(code ?? '');
    final digitsQueryNumber =
        (number ?? '').replaceAll(RegExp(r'[^0-9]'), '');

    final results = <MotoGpRiderRaceResult>[];
    for (final round in allRounds.reversed) {
      final rows = classificationForRound(round.roundNumber, now);
      if (rows.isEmpty) continue;

      MotoGpClassificationRow? matched;
      for (final row in rows) {
        if (_matchesRiderRow(
          row: row,
          normQueryName: normQueryName,
          normQueryCode: normQueryCode,
          digitsQueryNumber: digitsQueryNumber,
        )) {
          matched = row;
          break;
        }
      }
      if (matched == null) continue;

      final (frontTire, rearTire) = _michelinPairForRound(
        round: round,
        riderPos: matched.position,
      );
      final fastestIndex = round.roundNumber % 4;
      final isFastest = !matched.isDnf && (matched.position - 1) == fastestIndex;
      final shortGpName = round.grandPrixName
          .replaceAll('Grand Prix of the ', '')
          .replaceAll(' Grand Prix', ' GP');

      results.add(
        MotoGpRiderRaceResult(
          roundNumber: round.roundNumber,
          round: 'R${round.roundNumber.toString().padLeft(2, '0')}',
          raceName: shortGpName,
          circuitId: round.circuitId,
          position: matched.position,
          positionText: matched.isDnf ? 'DNF' : 'P${matched.position}',
          gapOrStatus: matched.isDnf
              ? (matched.statusReason.isNotEmpty
                  ? 'DNF • ${matched.statusReason}'
                  : 'DNF')
              : (matched.position == 1 ? 'WINNER' : matched.gap),
          points: matched.isDnf ? '+0 PTS' : '${matched.points} PTS',
          isWin: !matched.isDnf && matched.position == 1,
          isPodium: !matched.isDnf && matched.position <= 3,
          isDnf: matched.isDnf,
          isFastestLap: isFastest,
          frontTire: frontTire,
          rearTire: rearTire,
        ),
      );
    }

    return results;
  }
}
