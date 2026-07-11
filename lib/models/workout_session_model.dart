class SetRecord {
  final String exerciseName;
  final int setNumber;
  final int reps;
  final double weight;
  final DateTime completedAt;

  SetRecord({
    required this.exerciseName,
    required this.setNumber,
    required this.reps,
    required this.weight,
    required this.completedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'exerciseName': exerciseName,
      'setNumber': setNumber,
      'reps': reps,
      'weight': weight,
      'completedAt': completedAt.toIso8601String(),
    };
  }

  factory SetRecord.fromJson(Map<String, dynamic> json) {
    return SetRecord(
      exerciseName: json['exerciseName'] ?? '',
      setNumber: json['setNumber'] ?? 0,
      reps: json['reps'] ?? 0,
      weight: json['weight'] ?? 0.0,
      completedAt: DateTime.parse(json['completedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class WorkoutSession {
  String id;
  String workoutPlanId;
  String dayName;
  DateTime startTime;
  DateTime? endTime;
  int totalDuration;
  List<SetRecord> setRecords;

  WorkoutSession({
    required this.id,
    required this.workoutPlanId,
    required this.dayName,
    required this.startTime,
    this.endTime,
    this.totalDuration = 0,
    this.setRecords = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workoutPlanId': workoutPlanId,
      'dayName': dayName,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'totalDuration': totalDuration,
      'setRecords': setRecords.map((s) => s.toJson()).toList(),
    };
  }

  factory WorkoutSession.fromJson(Map<String, dynamic> json) {
    return WorkoutSession(
      id: json['id'] ?? '',
      workoutPlanId: json['workoutPlanId'] ?? '',
      dayName: json['dayName'] ?? '',
      startTime: DateTime.parse(json['startTime'] ?? DateTime.now().toIso8601String()),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      totalDuration: json['totalDuration'] ?? 0,
      setRecords: (json['setRecords'] as List? ?? [])
          .map((s) => SetRecord.fromJson(s))
          .toList(),
    );
  }
}