import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StandingEntry {
  final String id;
  final String series; // 'f1' or 'motogp'
  final String category; // 'drivers' or 'teams'
  final int order;
  final String pos;
  final String code;
  final String name;
  final String subtitle;
  final String pts;
  final String gap;
  final String stats;
  final int colorValue;
  final int wins;
  final int podiums;

  const StandingEntry({
    required this.id,
    required this.series,
    required this.category,
    required this.order,
    required this.pos,
    this.code = '',
    required this.name,
    required this.subtitle,
    required this.pts,
    required this.gap,
    required this.stats,
    required this.colorValue,
    this.wins = 0,
    this.podiums = 0,
  });

  Color get color => Color(colorValue);

  factory StandingEntry.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return StandingEntry(
      id: doc.id,
      series: (data['series'] as String?) ?? 'f1',
      category: (data['category'] as String?) ?? 'drivers',
      order: (data['order'] as num?)?.toInt() ?? 0,
      pos: (data['pos'] as String?) ?? '01',
      code: (data['code'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      subtitle: (data['subtitle'] as String?) ?? '',
      pts: (data['pts']?.toString()) ?? '0',
      gap: (data['gap'] as String?) ?? '',
      stats: (data['stats'] as String?) ?? '',
      colorValue: _parseColor(data['colorHex']),
      wins: (data['wins'] as num?)?.toInt() ?? 0,
      podiums: (data['podiums'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'series': series,
      'category': category,
      'order': order,
      'pos': pos,
      'code': code,
      'name': name,
      'subtitle': subtitle,
      'pts': pts,
      'gap': gap,
      'stats': stats,
      'colorHex': '#${colorValue.toRadixString(16).padLeft(8, '0').toUpperCase()}',
      'wins': wins,
      'podiums': podiums,
    };
  }

  /// Format map kompatibel dengan `StandingsScreen` & `DriverDetailScreen`.
  Map<String, dynamic> toCardMap() {
    return {
      'pos': pos,
      'code': code,
      'name': name,
      'subtitle': subtitle,
      'pts': pts,
      'gap': gap,
      'stats': stats,
      'color': color,
      'wins': wins,
      'podiums': podiums,
    };
  }

  static int _parseColor(Object? raw) {
    if (raw is int) return raw;
    if (raw is String) {
      final cleaned = raw.replaceAll('#', '').trim();
      final hex = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
      return int.tryParse(hex, radix: 16) ?? 0xFFE10600;
    }
    return 0xFFE10600;
  }
}
