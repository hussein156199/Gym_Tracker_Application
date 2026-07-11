class Exercise {
  String id;
  String name;
  int sets;
  int reps;
  List<int> setReps;
  List<double> setWeights;
  int restTime;
  String? notes;
  String? equipment;
  String? imageUrl;

  Exercise({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    this.setReps = const [],
    this.setWeights = const [],
    required this.restTime,
    this.notes,
    this.equipment,
    this.imageUrl,
  });

  int getSetReps(int setIndex) {
    if (setReps.isNotEmpty && setIndex < setReps.length) {
      return setReps[setIndex];
    }
    return 0;
  }

  double getSetWeight(int setIndex) {
    if (setWeights.isNotEmpty && setIndex < setWeights.length) {
      return setWeights[setIndex];
    }
    return 0.0;
  }

  Exercise copyWith({
    String? id,
    String? name,
    int? sets,
    int? reps,
    List<int>? setReps,
    List<double>? setWeights,
    int? restTime,
    String? notes,
    String? equipment,
    String? imageUrl,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      setReps: setReps ?? this.setReps,
      setWeights: setWeights ?? this.setWeights,
      restTime: restTime ?? this.restTime,
      notes: notes ?? this.notes,
      equipment: equipment ?? this.equipment,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sets': sets,
      'reps': reps,
      'setReps': setReps,
      'setWeights': setWeights,
      'restTime': restTime,
      'notes': notes,
      'equipment': equipment,
      'imageUrl': imageUrl,
    };
  }

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      sets: json['sets'] ?? 0,
      reps: json['reps'] ?? 0,
      setReps: (json['setReps'] as List?)?.map((e) => (e as num).toInt()).toList() ?? [],
      setWeights: (json['setWeights'] as List?)?.map((e) => (e as num).toDouble()).toList() ?? [],
      restTime: json['restTime'] ?? 60,
      notes: json['notes'],
      equipment: json['equipment'],
      imageUrl: json['imageUrl'],
    );
  }
}