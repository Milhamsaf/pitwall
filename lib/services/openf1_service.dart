import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'jolpica_f1_service.dart';

class OpenF1SessionInfo {
  final int sessionKey;
  final String sessionName;
  final String location;
  final String countryName;
  final String circuitShortName;
  final DateTime? dateStart;
  final DateTime? dateEnd;

  const OpenF1SessionInfo({
    required this.sessionKey,
    required this.sessionName,
    required this.location,
    required this.countryName,
    required this.circuitShortName,
    this.dateStart,
    this.dateEnd,
  });

  bool get isLive {
    final start = dateStart;
    final end = dateEnd;
    if (start == null || end == null) return false;
    final now = DateTime.now().toUtc();
    return now.isAfter(start) && now.isBefore(end);
  }

  String get displayTitle {
    if (countryName.isNotEmpty) return '$countryName GP';
    if (location.isNotEmpty) return '$location GP';
    return 'Formula 1 Session';
  }
}

class OpenF1Weather {
  final double airTemp;
  final double trackTemp;
  final double humidity;
  final bool isRaining;

  const OpenF1Weather({
    required this.airTemp,
    required this.trackTemp,
    required this.humidity,
    required this.isRaining,
  });
}

class OpenF1TimingRow {
  final int position;
  final int driverNumber;
  final String code;
  final String fullName;
  final String teamName;
  final int teamColorValue;
  final String gapLabel;
  final String? headshotUrl;

  const OpenF1TimingRow({
    required this.position,
    required this.driverNumber,
    required this.code,
    required this.fullName,
    required this.teamName,
    required this.teamColorValue,
    required this.gapLabel,
    this.headshotUrl,
  });
}

class OpenF1RaceControlMessage {
  final String message;
  final String flag;
  final String category;
  final DateTime? date;

  const OpenF1RaceControlMessage({
    required this.message,
    required this.flag,
    required this.category,
    this.date,
  });
}

class OpenF1RaceCenterData {
  final OpenF1SessionInfo session;
  final OpenF1Weather? weather;
  final List<OpenF1TimingRow> timingRows;
  final List<OpenF1RaceControlMessage> raceControl;
  final DateTime fetchedAt;

  const OpenF1RaceCenterData({
    required this.session,
    required this.weather,
    required this.timingRows,
    required this.raceControl,
    required this.fetchedAt,
  });
}

/// Service untuk menarik data telemetri Formula 1 dari OpenF1 API (`https://api.openf1.org/v1`).
///
/// Dilengkapi in-memory cache singkat (15 detik saat LIVE / 2 menit saat LAST SESSION)
/// dan timeout 10 detik, serta fallback aman bila API gagal/rate-limit.
class OpenF1Service {
  OpenF1Service._();

  static final OpenF1Service instance = OpenF1Service._();

  static const String _baseUrl = 'https://api.openf1.org/v1';
  static const Duration _timeout = Duration(seconds: 10);
  static const Duration _liveCacheTtl = Duration(seconds: 15);
  static const Duration _idleCacheTtl = Duration(minutes: 2);

  OpenF1RaceCenterData? _cache;

  /// Mengambil `headshot_url` pembalap F1 dari cache OpenF1 terbaru jika tersedia.
  String? getCachedHeadshotUrl(String name, {String? code}) {
    final rows = _cache?.timingRows;
    if (rows == null || rows.isEmpty) return null;
    final normCode = code?.trim().toUpperCase();
    final normName = name.trim().toLowerCase();
    for (final r in rows) {
      final url = r.headshotUrl;
      if (url == null || url.isEmpty) continue;
      if (normCode != null && normCode.isNotEmpty && r.code == normCode) {
        return url;
      }
      if (r.fullName.toLowerCase() == normName) {
        return url;
      }
    }
    return null;
  }

  Future<OpenF1RaceCenterData?> getLatestRaceCenter({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cache != null) {
      final ttl = _cache!.session.isLive ? _liveCacheTtl : _idleCacheTtl;
      if (DateTime.now().difference(_cache!.fetchedAt) < ttl) {
        return _cache;
      }
    }

    final results = await Future.wait([
      _getList('$_baseUrl/sessions?session_key=latest'),
      _getList('$_baseUrl/drivers?session_key=latest'),
      _getList('$_baseUrl/position?session_key=latest'),
      _getList('$_baseUrl/intervals?session_key=latest'),
      _getList('$_baseUrl/weather?session_key=latest'),
      _getList('$_baseUrl/race_control?session_key=latest'),
    ]);

    final rawSessions = results[0];
    if (rawSessions.isEmpty) {
      return _cache;
    }

    try {
      final session = _parseSession(rawSessions.last);
      final driversByNum = _parseDrivers(results[1]);
      final latestPositions = _parseLatestPositions(results[2]);
      final latestIntervals = _parseLatestIntervals(results[3]);
      final weather = _parseWeather(results[4]);
      final raceControl = _parseRaceControl(results[5]);

      final timingRows = <OpenF1TimingRow>[];
      for (final posEntry in latestPositions) {
        final driverNum = posEntry.$1;
        final pos = posEntry.$2;
        final driver = driversByNum[driverNum];
        final interval = latestIntervals[driverNum];

        final code = driver?.code ?? '#$driverNum';
        final fullName = driver?.fullName ?? 'Driver #$driverNum';
        final teamName = driver?.teamName ?? 'Formula 1';
        final colorValue =
            driver?.colorValue ?? JolpicaF1Service.teamColorHex(teamName);

        final gapLabel = pos == 1 ? 'LEADER' : _formatGap(interval);

        timingRows.add(
          OpenF1TimingRow(
            position: pos,
            driverNumber: driverNum,
            code: code,
            fullName: fullName,
            teamName: teamName,
            teamColorValue: colorValue,
            gapLabel: gapLabel,
            headshotUrl: driver?.headshotUrl,
          ),
        );
      }

      // Jika endpoint position kosong, tetap tampilkan grid dari daftar drivers
      if (timingRows.isEmpty && driversByNum.isNotEmpty) {
        var idx = 1;
        for (final entry in driversByNum.entries) {
          timingRows.add(
            OpenF1TimingRow(
              position: idx,
              driverNumber: entry.key,
              code: entry.value.code,
              fullName: entry.value.fullName,
              teamName: entry.value.teamName,
              teamColorValue: entry.value.colorValue,
              gapLabel: idx == 1 ? 'LEADER' : '—',
              headshotUrl: entry.value.headshotUrl,
            ),
          );
          idx++;
        }
      }

      final data = OpenF1RaceCenterData(
        session: session,
        weather: weather,
        timingRows: timingRows,
        raceControl: raceControl,
        fetchedAt: DateTime.now(),
      );
      _cache = data;
      return data;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[OpenF1Service] Failed parsing response: $e');
      }
      return _cache;
    }
  }

  Future<List<Map<String, dynamic>>> _getList(String url) async {
    try {
      final response = await http.get(Uri.parse(url)).timeout(_timeout);
      if (response.statusCode != 200) {
        if (kDebugMode) {
          debugPrint('[OpenF1Service] HTTP ${response.statusCode} for $url');
        }
        return const [];
      }
      final decoded = jsonDecode(response.body);
      if (decoded is List) {
        return decoded.whereType<Map<String, dynamic>>().toList();
      }
      return const [];
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('[OpenF1Service] Timeout: $url');
      }
      return const [];
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[OpenF1Service] Error ($url): $e');
      }
      return const [];
    }
  }

  OpenF1SessionInfo _parseSession(Map<String, dynamic> raw) {
    return OpenF1SessionInfo(
      sessionKey: (raw['session_key'] as num?)?.toInt() ?? 0,
      sessionName: (raw['session_name'] as String?)?.trim() ?? 'Session',
      location: (raw['location'] as String?)?.trim() ?? '',
      countryName: (raw['country_name'] as String?)?.trim() ?? '',
      circuitShortName: (raw['circuit_short_name'] as String?)?.trim() ?? '',
      dateStart: DateTime.tryParse((raw['date_start'] as String?) ?? '')?.toUtc(),
      dateEnd: DateTime.tryParse((raw['date_end'] as String?) ?? '')?.toUtc(),
    );
  }

  Map<int, _DriverMeta> _parseDrivers(List<Map<String, dynamic>> rawList) {
    final map = <int, _DriverMeta>{};
    for (final raw in rawList) {
      final numVal = (raw['driver_number'] as num?)?.toInt();
      if (numVal == null) continue;
      final acronym = (raw['name_acronym'] as String?)?.trim() ?? '#$numVal';
      final fullName = (raw['full_name'] as String?)?.trim() ?? acronym;
      final teamName = (raw['team_name'] as String?)?.trim() ?? 'Formula 1';
      final rawColor = (raw['team_colour'] as String?)?.trim();
      final colorValue = _parseHexColor(rawColor) ??
          JolpicaF1Service.teamColorHex(teamName);
      final rawHeadshot = (raw['headshot_url'] as String?)?.trim();

      map[numVal] = _DriverMeta(
        code: acronym.toUpperCase(),
        fullName: fullName,
        teamName: teamName,
        colorValue: colorValue,
        headshotUrl:
            (rawHeadshot != null && rawHeadshot.startsWith('http'))
                ? rawHeadshot
                : null,
      );
    }
    return map;
  }

  List<(int driverNumber, int position)> _parseLatestPositions(
    List<Map<String, dynamic>> rawList,
  ) {
    final latestByDriver = <int, (int pos, DateTime date)>{};
    for (final raw in rawList) {
      final driverNum = (raw['driver_number'] as num?)?.toInt();
      final pos = (raw['position'] as num?)?.toInt();
      if (driverNum == null || pos == null) continue;
      final date =
          DateTime.tryParse((raw['date'] as String?) ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);

      final existing = latestByDriver[driverNum];
      if (existing == null || !date.isBefore(existing.$2)) {
        latestByDriver[driverNum] = (pos, date);
      }
    }

    final sorted = latestByDriver.entries
        .map((e) => (e.key, e.value.$1))
        .toList()
      ..sort((a, b) => a.$2.compareTo(b.$2));
    return sorted;
  }

  Map<int, Object?> _parseLatestIntervals(List<Map<String, dynamic>> rawList) {
    final latestByDriver = <int, (Object? gap, DateTime date)>{};
    for (final raw in rawList) {
      final driverNum = (raw['driver_number'] as num?)?.toInt();
      if (driverNum == null) continue;
      final date =
          DateTime.tryParse((raw['date'] as String?) ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final gap = raw['gap_to_leader'] ?? raw['interval'];

      final existing = latestByDriver[driverNum];
      if (existing == null || !date.isBefore(existing.$2)) {
        latestByDriver[driverNum] = (gap, date);
      }
    }
    return latestByDriver.map((k, v) => MapEntry(k, v.$1));
  }

  OpenF1Weather? _parseWeather(List<Map<String, dynamic>> rawList) {
    if (rawList.isEmpty) return null;
    final last = rawList.last;
    return OpenF1Weather(
      airTemp: (last['air_temperature'] as num?)?.toDouble() ?? 0,
      trackTemp: (last['track_temperature'] as num?)?.toDouble() ?? 0,
      humidity: (last['humidity'] as num?)?.toDouble() ?? 0,
      isRaining: ((last['rainfall'] as num?)?.toDouble() ?? 0) > 0,
    );
  }

  List<OpenF1RaceControlMessage> _parseRaceControl(
    List<Map<String, dynamic>> rawList,
  ) {
    if (rawList.isEmpty) return const [];
    final messages = <OpenF1RaceControlMessage>[];
    for (final raw in rawList.reversed) {
      final msg = (raw['message'] as String?)?.trim() ?? '';
      if (msg.isEmpty) continue;
      messages.add(
        OpenF1RaceControlMessage(
          message: msg,
          flag: ((raw['flag'] as String?) ?? '').trim().toUpperCase(),
          category: ((raw['category'] as String?) ?? '').trim(),
          date: DateTime.tryParse((raw['date'] as String?) ?? '')?.toUtc(),
        ),
      );
      if (messages.length >= 5) break;
    }
    return messages;
  }

  static String _formatGap(Object? raw) {
    if (raw == null) return '—';
    if (raw is num) {
      if (raw == 0) return 'LEADER';
      return '+${raw.toStringAsFixed(3)}s';
    }
    final text = raw.toString().trim();
    if (text.isEmpty) return '—';
    final parsed = double.tryParse(text);
    if (parsed != null) {
      return parsed == 0 ? 'LEADER' : '+${parsed.toStringAsFixed(3)}s';
    }
    return text;
  }

  static int? _parseHexColor(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final cleaned = raw.replaceAll('#', '').trim();
    final hex = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
    return int.tryParse(hex, radix: 16);
  }
}

class _DriverMeta {
  final String code;
  final String fullName;
  final String teamName;
  final int colorValue;
  final String? headshotUrl;

  const _DriverMeta({
    required this.code,
    required this.fullName,
    required this.teamName,
    required this.colorValue,
    this.headshotUrl,
  });
}
