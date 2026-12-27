import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/race_event.dart';
import '../models/standing_entry.dart';

class _CacheEntry<T> {
  final T data;
  final DateTime fetchedAt;

  const _CacheEntry({required this.data, required this.fetchedAt});

  bool isValid(Duration ttl) => DateTime.now().difference(fetchedAt) < ttl;
}

class JolpicaNextRace {
  final RaceEvent event;
  final DateTime? raceDateTimeUtc;

  const JolpicaNextRace({
    required this.event,
    required this.raceDateTimeUtc,
  });

  String get countdownLabel {
    final target = raceDateTimeUtc;
    if (target == null) return 'UPCOMING';
    final diff = target.difference(DateTime.now().toUtc());
    if (diff.isNegative) return 'RACE WEEK';
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    if (days > 0) return 'IN ${days}D ${hours}H';
    final mins = diff.inMinutes % 60;
    return 'IN ${hours}H ${mins}M';
  }
}

/// Service untuk mengambil data real Formula 1 dari Jolpica F1 API (Ergast-compatible).
///
/// Dilengkapi in-memory cache (10 menit) dan timeout (10 detik).
/// Jika terjadi error/timeout/kosong, method mengembalikan list kosong / null
/// agar UI otomatis fallback ke Firestore / dummy data.
class JolpicaF1Service {
  JolpicaF1Service._();

  static final JolpicaF1Service instance = JolpicaF1Service._();

  static const String _baseUrl = 'https://api.jolpi.ca/ergast/f1';
  static const Duration _timeout = Duration(seconds: 10);
  static const Duration _cacheTtl = Duration(minutes: 10);

  _CacheEntry<List<RaceEvent>>? _scheduleCache;
  _CacheEntry<JolpicaNextRace?>? _nextRaceCache;
  _CacheEntry<List<StandingEntry>>? _driverStandingsCache;
  _CacheEntry<List<StandingEntry>>? _constructorStandingsCache;

  /// Mengambil jadwal musim aktif F1 (`current.json`).
  Future<List<RaceEvent>> getCurrentSchedule({bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _scheduleCache != null &&
        _scheduleCache!.isValid(_cacheTtl)) {
      return _scheduleCache!.data;
    }

    final json = await _getJson('$_baseUrl/current.json');
    if (json == null) return const [];

    try {
      final mrData = json['MRData'] as Map<String, dynamic>?;
      final raceTable = mrData?['RaceTable'] as Map<String, dynamic>?;
      final rawRaces = raceTable?['Races'] as List<dynamic>?;
      if (rawRaces == null || rawRaces.isEmpty) return const [];

      final nowUtc = DateTime.now().toUtc();
      var foundNext = false;
      JolpicaNextRace? nextRace;
      final events = <RaceEvent>[];

      for (var i = 0; i < rawRaces.length; i++) {
        final raw = rawRaces[i] as Map<String, dynamic>;
        final roundStr = (raw['round']?.toString() ?? '${i + 1}').trim();
        final roundNum = int.tryParse(roundStr) ?? (i + 1);
        final raceName = (raw['raceName'] as String?)?.trim() ?? 'Grand Prix';

        final circuitMap = raw['Circuit'] as Map<String, dynamic>?;
        final circuitName =
            (circuitMap?['circuitName'] as String?)?.trim() ?? '';
        final location = circuitMap?['Location'] as Map<String, dynamic>?;
        final locality = (location?['locality'] as String?)?.trim() ?? '';
        final country = (location?['country'] as String?)?.trim() ?? '';

        final rawDate = (raw['date'] as String?)?.trim() ?? '';
        final rawTime = (raw['time'] as String?)?.trim() ?? '';
        final raceDateUtc = _parseUtcDateTime(rawDate, rawTime);

        String status;
        if (raceDateUtc != null && raceDateUtc.isBefore(nowUtc)) {
          status = 'COMPLETED';
        } else if (!foundNext) {
          status = 'NEXT';
          foundNext = true;
        } else {
          status = 'UPCOMING';
        }

        final cityText = _formatCity(locality, country);
        final circuitText = locality.isNotEmpty && circuitName.isNotEmpty
            ? '$circuitName, $locality'
            : (circuitName.isNotEmpty ? circuitName : cityText);

        final event = RaceEvent(
          id: 'f1_round_${roundNum.toString().padLeft(2, '0')}',
          series: 'f1',
          order: roundNum,
          round: 'ROUND ${roundNum.toString().padLeft(2, '0')}',
          name: raceName,
          circuit: circuitText,
          city: cityText,
          date: _formatWeekendDate(rawDate),
          time: _formatWibTime(rawDate, rawTime),
          status: status,
        );

        if (status == 'NEXT' && nextRace == null) {
          nextRace = JolpicaNextRace(
            event: event,
            raceDateTimeUtc: raceDateUtc,
          );
        }

        events.add(event);
      }

      if (nextRace == null && events.isNotEmpty) {
        final first = events.first;
        nextRace = JolpicaNextRace(event: first, raceDateTimeUtc: null);
      }

      final now = DateTime.now();
      _scheduleCache = _CacheEntry(data: events, fetchedAt: now);
      _nextRaceCache = _CacheEntry(data: nextRace, fetchedAt: now);
      return events;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[JolpicaF1Service] Failed parsing schedule: $e');
      }
      return const [];
    }
  }

  /// Mengambil balapan F1 berikutnya untuk kartu UP NEXT di HomeScreen.
  Future<JolpicaNextRace?> getNextRace({bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _nextRaceCache != null &&
        _nextRaceCache!.isValid(_cacheTtl)) {
      return _nextRaceCache!.data;
    }
    await getCurrentSchedule(forceRefresh: forceRefresh);
    return _nextRaceCache?.data;
  }

  /// Mengambil klasemen pembalap F1 (`current/driverStandings.json`).
  Future<List<StandingEntry>> getDriverStandings({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh &&
        _driverStandingsCache != null &&
        _driverStandingsCache!.isValid(_cacheTtl)) {
      return _driverStandingsCache!.data;
    }

    final json = await _getJson('$_baseUrl/current/driverStandings.json');
    if (json == null) return const [];

    try {
      final mrData = json['MRData'] as Map<String, dynamic>?;
      final standingsTable = mrData?['StandingsTable'] as Map<String, dynamic>?;
      final lists = standingsTable?['StandingsLists'] as List<dynamic>?;
      if (lists == null || lists.isEmpty) return const [];

      final firstList = lists.first as Map<String, dynamic>;
      final rawDrivers = firstList['DriverStandings'] as List<dynamic>?;
      if (rawDrivers == null || rawDrivers.isEmpty) return const [];

      final leaderPts = _parsePoints(
        (rawDrivers.first as Map<String, dynamic>)['points'],
      );

      final entries = <StandingEntry>[];
      for (var i = 0; i < rawDrivers.length; i++) {
        final item = rawDrivers[i] as Map<String, dynamic>;
        final posNum =
            int.tryParse(item['position']?.toString() ?? '') ?? (i + 1);
        final ptsVal = _parsePoints(item['points']);
        final winsNum = int.tryParse(item['wins']?.toString() ?? '') ?? 0;

        final driver = item['Driver'] as Map<String, dynamic>? ?? const {};
        final givenName = (driver['givenName'] as String?)?.trim() ?? '';
        final familyName = (driver['familyName'] as String?)?.trim() ?? '';
        final fullName = '$givenName $familyName'.trim().toUpperCase();
        final rawCode = (driver['code'] as String?)?.trim() ?? '';
        final code = rawCode.isNotEmpty
            ? rawCode.toUpperCase()
            : _fallbackCode(familyName.isNotEmpty ? familyName : fullName);

        final constructors = item['Constructors'] as List<dynamic>?;
        final teamName = (constructors != null && constructors.isNotEmpty)
            ? ((constructors.first as Map<String, dynamic>)['name']
                    as String?) ??
                'Formula 1 Team'
            : 'Formula 1 Team';

        final gapLabel =
            i == 0 ? 'LEADER' : '-${_formatPoints(leaderPts - ptsVal)} PTS';
        final winsLabel = winsNum == 1 ? '1 Win' : '$winsNum Wins';

        entries.add(
          StandingEntry(
            id: 'f1_driver_${posNum.toString().padLeft(2, '0')}',
            series: 'f1',
            category: 'drivers',
            order: posNum,
            pos: posNum.toString().padLeft(2, '0'),
            code: code,
            name: fullName.isNotEmpty ? fullName : code,
            subtitle: teamName,
            pts: _formatPoints(ptsVal),
            gap: gapLabel,
            stats: '$winsLabel · P${posNum.toString().padLeft(2, '0')}',
            colorValue: teamColorHex(teamName),
            wins: winsNum,
            podiums: 0,
          ),
        );
      }

      _driverStandingsCache = _CacheEntry(
        data: entries,
        fetchedAt: DateTime.now(),
      );
      return entries;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[JolpicaF1Service] Failed parsing driver standings: $e');
      }
      return const [];
    }
  }

  /// Mengambil klasemen konstruktor/tim F1 (`current/constructorStandings.json`).
  Future<List<StandingEntry>> getConstructorStandings({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh &&
        _constructorStandingsCache != null &&
        _constructorStandingsCache!.isValid(_cacheTtl)) {
      return _constructorStandingsCache!.data;
    }

    final json = await _getJson('$_baseUrl/current/constructorStandings.json');
    if (json == null) return const [];

    try {
      final mrData = json['MRData'] as Map<String, dynamic>?;
      final standingsTable = mrData?['StandingsTable'] as Map<String, dynamic>?;
      final lists = standingsTable?['StandingsLists'] as List<dynamic>?;
      if (lists == null || lists.isEmpty) return const [];

      final firstList = lists.first as Map<String, dynamic>;
      final rawTeams = firstList['ConstructorStandings'] as List<dynamic>?;
      if (rawTeams == null || rawTeams.isEmpty) return const [];

      final leaderPts = _parsePoints(
        (rawTeams.first as Map<String, dynamic>)['points'],
      );

      final entries = <StandingEntry>[];
      for (var i = 0; i < rawTeams.length; i++) {
        final item = rawTeams[i] as Map<String, dynamic>;
        final posNum =
            int.tryParse(item['position']?.toString() ?? '') ?? (i + 1);
        final ptsVal = _parsePoints(item['points']);
        final winsNum = int.tryParse(item['wins']?.toString() ?? '') ?? 0;

        final constructor =
            item['Constructor'] as Map<String, dynamic>? ?? const {};
        final teamName =
            (constructor['name'] as String?)?.trim() ?? 'Formula 1 Team';
        final nationality =
            (constructor['nationality'] as String?)?.trim() ?? 'Constructor';

        final gapLabel =
            i == 0 ? 'LEADER' : '-${_formatPoints(leaderPts - ptsVal)} PTS';
        final winsLabel = winsNum == 1 ? '1 Win' : '$winsNum Wins';

        entries.add(
          StandingEntry(
            id: 'f1_team_${posNum.toString().padLeft(2, '0')}',
            series: 'f1',
            category: 'teams',
            order: posNum,
            pos: posNum.toString().padLeft(2, '0'),
            code: _teamCode(teamName),
            name: teamName.toUpperCase(),
            subtitle: nationality,
            pts: _formatPoints(ptsVal),
            gap: gapLabel,
            stats: '$winsLabel · P${posNum.toString().padLeft(2, '0')}',
            colorValue: teamColorHex(teamName),
            wins: winsNum,
            podiums: 0,
          ),
        );
      }

      _constructorStandingsCache = _CacheEntry(
        data: entries,
        fetchedAt: DateTime.now(),
      );
      return entries;
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          '[JolpicaF1Service] Failed parsing constructor standings: $e',
        );
      }
      return const [];
    }
  }

  /// Mapping warna livery tim Formula 1 ke nilai ARGB integer.
  static int teamColorHex(String teamName) {
    final lower = teamName.toLowerCase();
    if (lower.contains('ferrari')) return 0xFFE10600;
    if (lower.contains('mclaren')) return 0xFFFF8000;
    if (lower.contains('red bull') &&
        !lower.contains('racing bulls') &&
        !lower.contains('rb f1')) {
      return 0xFF3671C6;
    }
    if (lower.contains('mercedes')) return 0xFF27F4D2;
    if (lower.contains('aston martin')) return 0xFF229971;
    if (lower.contains('alpine')) return 0xFFFF87BC;
    if (lower.contains('williams')) return 0xFF64C4FF;
    if (lower.contains('haas')) return 0xFFB6BABD;
    if (lower.contains('racing bulls') ||
        lower.contains('rb f1') ||
        lower == 'rb' ||
        lower.contains('alphatauri')) {
      return 0xFF6692FF;
    }
    if (lower.contains('audi')) return 0xFFE5002B;
    if (lower.contains('sauber') || lower.contains('kick')) return 0xFF52E252;
    if (lower.contains('cadillac')) return 0xFFF59E0B;
    return 0xFF94A3B8;
  }

  Future<Map<String, dynamic>?> _getJson(String url) async {
    try {
      final response = await http.get(Uri.parse(url)).timeout(_timeout);
      if (response.statusCode != 200) {
        if (kDebugMode) {
          debugPrint(
            '[JolpicaF1Service] HTTP ${response.statusCode} for $url',
          );
        }
        return null;
      }
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
      return null;
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('[JolpicaF1Service] Request timed out: $url');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[JolpicaF1Service] Request failed ($url): $e');
      }
      return null;
    }
  }

  static double _parsePoints(Object? raw) {
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw?.toString() ?? '') ?? 0;
  }

  static String _formatPoints(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  static String _fallbackCode(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^A-Za-z]'), '').toUpperCase();
    if (cleaned.length >= 3) return cleaned.substring(0, 3);
    return cleaned.isEmpty ? 'F1' : cleaned;
  }

  static String _teamCode(String teamName) {
    final lower = teamName.toLowerCase();
    if (lower.contains('ferrari')) return 'FER';
    if (lower.contains('mclaren')) return 'MCL';
    if (lower.contains('red bull') && !lower.contains('racing bulls')) {
      return 'RBR';
    }
    if (lower.contains('mercedes')) return 'MER';
    if (lower.contains('aston martin')) return 'AST';
    if (lower.contains('alpine')) return 'ALP';
    if (lower.contains('williams')) return 'WIL';
    if (lower.contains('haas')) return 'HAA';
    if (lower.contains('racing bulls') || lower.contains('rb f1')) return 'RB';
    if (lower.contains('audi')) return 'AUD';
    if (lower.contains('sauber') || lower.contains('kick')) return 'SAU';
    if (lower.contains('cadillac')) return 'CAD';
    return _fallbackCode(teamName);
  }

  static DateTime? _parseUtcDateTime(String date, String time) {
    if (date.isEmpty) return null;
    final iso = time.isNotEmpty ? '${date}T$time' : '${date}T12:00:00Z';
    return DateTime.tryParse(iso)?.toUtc();
  }

  static String _formatWeekendDate(String rawDate) {
    final raceDay = DateTime.tryParse(rawDate);
    if (raceDay == null) return rawDate;
    final friday = raceDay.subtract(const Duration(days: 2));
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
    final startDay = friday.day.toString().padLeft(2, '0');
    final endDay = raceDay.day.toString().padLeft(2, '0');
    final endMonth = months[raceDay.month - 1];
    if (friday.month != raceDay.month) {
      final startMonth = months[friday.month - 1];
      return '$startDay $startMonth–$endDay $endMonth';
    }
    return '$startDay–$endDay $endMonth';
  }

  static String _formatWibTime(String rawDate, String rawTime) {
    final utc = _parseUtcDateTime(rawDate, rawTime);
    if (utc == null) return 'TBA WIB';
    final wib = utc.add(const Duration(hours: 7));
    final hh = wib.hour.toString().padLeft(2, '0');
    final mm = wib.minute.toString().padLeft(2, '0');
    return '$hh:$mm WIB';
  }

  static String _formatCity(String locality, String country) {
    const countryCodes = {
      'Australia': 'AU',
      'China': 'CN',
      'Japan': 'JP',
      'Bahrain': 'BH',
      'Saudi Arabia': 'SA',
      'USA': 'US',
      'United States': 'US',
      'Italy': 'IT',
      'Monaco': 'MC',
      'Spain': 'ES',
      'Canada': 'CA',
      'Austria': 'AT',
      'UK': 'GB',
      'United Kingdom': 'GB',
      'Belgium': 'BE',
      'Hungary': 'HU',
      'Netherlands': 'NL',
      'Azerbaijan': 'AZ',
      'Singapore': 'SG',
      'Mexico': 'MX',
      'Brazil': 'BR',
      'Qatar': 'QA',
      'UAE': 'AE',
      'United Arab Emirates': 'AE',
    };
    final code = countryCodes[country];
    if (locality.isNotEmpty && code != null) return '$locality, $code';
    if (locality.isNotEmpty && country.isNotEmpty) return '$locality, $country';
    return locality.isNotEmpty ? locality : country;
  }
}
