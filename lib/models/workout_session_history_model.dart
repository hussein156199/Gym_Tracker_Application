class WorkoutSessionHistory {
  String id;
  String workoutName;
  String dayName;
  DateTime date;
  int totalDuration;
  int totalExercises;
  int totalSets;
  double totalWeight;
  List<ExerciseHistory> exercises;

  WorkoutSessionHistory({
    required this.id,
    required this.workoutName,
    required this.dayName,
    required this.date,
    required this.totalDuration,
    required this.totalExercises,
    required this.totalSets,
    required this.totalWeight,
    required this.exercises,
  });

  String get formattedDuration {
    final minutes = totalDuration ~/ 60;
    final seconds = totalDuration % 60;
    if (minutes > 0) {
      return '$minutes دقيقة ${seconds > 0 ? '$seconds ثانية' : ''}';
    }
    return '$seconds ثانية';
  }

  String get formattedDate {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return 'اليوم';
    } else if (diff.inDays == 1) {
      return 'أمس';
    } else if (diff.inDays < 7) {
      return 'منذ ${diff.inDays} أيام';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  String get dayNameArabic {
    final days = ['السبت', 'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];
    return days[date.weekday % 7];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workoutName': workoutName,
      'dayName': dayName,
      'date': date.toIso8601String(),
      'totalDuration': totalDuration,
      'totalExercises': totalExercises,
      'totalSets': totalSets,
      'totalWeight': totalWeight,
      'exercises': exercises.map((e) => e.toJson()).toList(),
    };
  }

  factory WorkoutSessionHistory.fromJson(Map<String, dynamic> json) {
    return WorkoutSessionHistory(
      id: json['id'] ?? '',
      workoutName: json['workoutName'] ?? '',
      dayName: json['dayName'] ?? '',
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      totalDuration: json['totalDuration'] ?? 0,
      totalExercises: json['totalExercises'] ?? 0,
      totalSets: json['totalSets'] ?? 0,
      totalWeight: json['totalWeight'] ?? 0.0,
      exercises: (json['exercises'] as List? ?? [])
          .map((e) => ExerciseHistory.fromJson(e))
          .toList(),
    );
  }
}

class ExerciseHistory {
  String name;
  int sets;
  int reps;
  double weight;
  int restTime;
  String? notes;
  String? equipment;
  List<SetHistory> setRecords;

  ExerciseHistory({
    required this.name,
    required this.sets,
    required this.reps,
    required this.weight,
    required this.restTime,
    this.notes,
    this.equipment,
    this.setRecords = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'sets': sets,
      'reps': reps,
      'weight': weight,
      'restTime': restTime,
      'notes': notes,
      'equipment': equipment,
      'setRecords': setRecords.map((s) => s.toJson()).toList(),
    };
  }

  factory ExerciseHistory.fromJson(Map<String, dynamic> json) {
    return ExerciseHistory(
      name: json['name'] ?? '',
      sets: json['sets'] ?? 0,
      reps: json['reps'] ?? 0,
      weight: json['weight'] ?? 0.0,
      restTime: json['restTime'] ?? 60,
      notes: json['notes'],
      equipment: json['equipment'],
      setRecords: (json['setRecords'] as List? ?? [])
          .map((s) => SetHistory.fromJson(s))
          .toList(),
    );
  }
}

class SetHistory {
  int setNumber;
  int reps;
  double weight;
  DateTime completedAt;

  SetHistory({
    required this.setNumber,
    required this.reps,
    required this.weight,
    required this.completedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'setNumber': setNumber,
      'reps': reps,
      'weight': weight,
      'completedAt': completedAt.toIso8601String(),
    };
  }

  factory SetHistory.fromJson(Map<String, dynamic> json) {
    return SetHistory(
      setNumber: json['setNumber'] ?? 0,
      reps: json['reps'] ?? 0,
      weight: json['weight'] ?? 0.0,
      completedAt: DateTime.parse(json['completedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}