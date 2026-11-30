import 'package:flutter/material.dart';

const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
];

String formatDate(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

class Pet {
  final String id;
  String name;
  String species;
  int intervalDays;
  DateTime lastFed;
  String food;
  String notes;
  List<DateTime> history;

  Pet({
    required this.id,
    required this.name,
    required this.species,
    required this.intervalDays,
    required this.lastFed,
    this.food = '',
    this.notes = '',
    List<DateTime>? history,
  }) : history = history ?? [];

  DateTime get nextFeeding =>
      DateTime(lastFed.year, lastFed.month, lastFed.day + intervalDays);

  int get daysLeft {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return nextFeeding.difference(today).inDays;
  }

  String get statusText {
    if (daysLeft < 0) return 'Terlambat ${-daysLeft} hari';
    if (daysLeft == 0) return 'Beri makan hari ini!';
    return '$daysLeft hari lagi';
  }

  Color get statusColor {
    if (daysLeft < 0) return Colors.red.shade600;
    if (daysLeft == 0) return Colors.orange.shade700;
    return Colors.green.shade600;
  }

  /// Emoji otomatis berdasarkan jenis hewan.
  String get emoji {
    final s = species.toLowerCase();
    if (s.contains('ular') || s.contains('python') ||
        s.contains('snake') || s.contains('boa') || s.contains('corn')) {
      return '🐍';
    }
    if (s.contains('kura') || s.contains('turtle') || s.contains('tortoise')) {
      return '🐢';
    }
    if (s.contains('buaya') || s.contains('croc') || s.contains('alligator')) {
      return '🐊';
    }
    return '🦎';
  }

  /// 0.0 (baru makan) sampai 1.0 (waktunya makan / terlambat).
  double get progress {
    final elapsed = intervalDays - daysLeft;
    return (elapsed / intervalDays).clamp(0.0, 1.0).toDouble();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'species': species,
        'intervalDays': intervalDays,
        'lastFed': lastFed.toIso8601String(),
        'food': food,
        'notes': notes,
        'history': history.map((e) => e.toIso8601String()).toList(),
      };

  factory Pet.fromJson(Map<String, dynamic> json) => Pet(
        id: json['id'],
        name: json['name'],
        species: json['species'],
        intervalDays: json['intervalDays'],
        lastFed: DateTime.parse(json['lastFed']),
        food: json['food'] ?? '',
        notes: json['notes'] ?? '',
        history: (json['history'] as List? ?? [])
            .map((e) => DateTime.parse(e as String))
            .toList(),
      );
}