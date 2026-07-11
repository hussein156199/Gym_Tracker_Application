import 'day_plan_model.dart';

class WorkoutPlan {
  String id;
  String name;
  String? notes;
  DateTime createdAt;
  List<DayPlan> days;

  WorkoutPlan({
    required this.id,
    required this.name,
    this.notes,
    required this.createdAt,
    required this.days,
  });

  WorkoutPlan copyWith({
    String? id,
    String? name,
    String? notes,
    DateTime? createdAt,
    List<DayPlan>? days,
  }) {
    return WorkoutPlan(
      id: id ?? this.id,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      days: days ?? this.days,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'days': days.map((d) => d.toJson()).toList(),
    };
  }

  factory WorkoutPlan.fromJson(Map<String, dynamic> json) {
    return WorkoutPlan(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      days: (json['days'] as List? ?? [])
          .map((d) => DayPlan.fromJson(d))
          .toList(),
    );
  }
}