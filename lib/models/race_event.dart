import 'package:cloud_firestore/cloud_firestore.dart';

class RaceEvent {
  final String id;
  final String series; // 'f1' or 'motogp'
  final int order;
  final String round;
  final String name;
  final String circuit;
  final String city;
  final String date;
  final String time;
  final String status; // 'NEXT', 'UPCOMING', 'COMPLETED'

  const RaceEvent({
    required this.id,
    required this.series,
    required this.order,
    required this.round,
    required this.name,
    required this.circuit,
    this.city = '',
    required this.date,
    required this.time,
    required this.status,
  });

  bool get isNext => status.toUpperCase() == 'NEXT';

  factory RaceEvent.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return RaceEvent(
      id: doc.id,
      series: (data['series'] as String?) ?? 'f1',
      order: (data['order'] as num?)?.toInt() ?? 0,
      round: (data['round'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      circuit: (data['circuit'] as String?) ?? '',
      city: (data['city'] as String?) ?? '',
      date: (data['date'] as String?) ?? '',
      time: (data['time'] as String?) ?? '',
      status: (data['status'] as String?) ?? 'UPCOMING',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'series': series,
      'order': order,
      'round': round,
      'name': name,
      'circuit': circuit,
      'city': city,
      'date': date,
      'time': time,
      'status': status,
    };
  }
}
