import 'exercise_model.dart';

class DayPlan {
  int dayIndex;
  String dayName;
  bool isRestDay;
  List<Exercise> exercises;

  DayPlan({
    required this.dayIndex,
    required this.dayName,
    this.isRestDay = false,
    this.exercises = const [],
  });

  DayPlan copyWith({
    int? dayIndex,
    String? dayName,
    bool? isRestDay,
    List<Exercise>? exercises,
  }) {
    return DayPlan(
      dayIndex: dayIndex ?? this.dayIndex,
      dayName: dayName ?? this.dayName,
      isRestDay: isRestDay ?? this.isRestDay,
      exercises: exercises ?? this.exercises,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dayIndex': dayIndex,
      'dayName': dayName,
      'isRestDay': isRestDay,
      'exercises': exercises.map((e) => e.toJson()).toList(),
    };
  }

  factory DayPlan.fromJson(Map<String, dynamic> json) {
    return DayPlan(
      dayIndex: json['dayIndex'] ?? 0,
      dayName: json['dayName'] ?? '',
      isRestDay: json['isRestDay'] ?? false,
      exercises: (json['exercises'] as List? ?? [])
          .map((e) => Exercise.fromJson(e))
          .toList(),
    );
  }
}