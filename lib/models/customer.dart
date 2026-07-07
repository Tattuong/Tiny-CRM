import 'package:uuid/uuid.dart';

class Customer {
  final String id;
  final String name;
  final String notes;
  final DateTime? lastContactAt;
  final DateTime? nextCallAt;
  final DateTime createdAt;
  final List<String> tags;

  const Customer({
    required this.id,
    required this.name,
    this.notes = '',
    this.lastContactAt,
    this.nextCallAt,
    required this.createdAt,
    this.tags = const [],
  });

  factory Customer.create({
    required String name,
    String notes = '',
    DateTime? lastContactAt,
    DateTime? nextCallAt,
    List<String> tags = const [],
  }) {
    return Customer(
      id: const Uuid().v4(),
      name: name.trim(),
      notes: notes.trim(),
      lastContactAt: lastContactAt,
      nextCallAt: nextCallAt,
      createdAt: DateTime.now(),
      tags: tags,
    );
  }

  bool get isOverdue {
    if (nextCallAt == null) return false;
    final today = DateTime.now();
    final due = DateTime(nextCallAt!.year, nextCallAt!.month, nextCallAt!.day);
    final now = DateTime(today.year, today.month, today.day);
    return due.isBefore(now);
  }

  bool get isDueToday {
    if (nextCallAt == null) return false;
    final today = DateTime.now();
    return nextCallAt!.year == today.year &&
        nextCallAt!.month == today.month &&
        nextCallAt!.day == today.day;
  }

  bool get isUpcoming {
    if (nextCallAt == null) return false;
    final today = DateTime.now();
    final due = DateTime(nextCallAt!.year, nextCallAt!.month, nextCallAt!.day);
    final now = DateTime(today.year, today.month, today.day);
    return due.isAfter(now);
  }

  Customer copyWith({
    String? name,
    String? notes,
    DateTime? lastContactAt,
    DateTime? nextCallAt,
    bool clearLastContact = false,
    bool clearNextCall = false,
    List<String>? tags,
  }) {
    return Customer(
      id: id,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      lastContactAt: clearLastContact ? null : (lastContactAt ?? this.lastContactAt),
      nextCallAt: clearNextCall ? null : (nextCallAt ?? this.nextCallAt),
      createdAt: createdAt,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'notes': notes,
        'lastContactAt': lastContactAt?.toIso8601String(),
        'nextCallAt': nextCallAt?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'tags': tags,
      };

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      lastContactAt: json['lastContactAt'] != null
          ? DateTime.tryParse(json['lastContactAt'] as String)
          : null,
      nextCallAt: json['nextCallAt'] != null
          ? DateTime.tryParse(json['nextCallAt'] as String)
          : null,
      createdAt: DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now(),
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }
}
