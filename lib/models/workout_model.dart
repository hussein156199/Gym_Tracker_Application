class Workout {
  int? id;
  String name;
  String? notes;
  String? color;
  String? icon;
  bool isFavorite;
  DateTime? date;
  DateTime? createdAt;
  DateTime? updatedAt;

  Workout({
    this.id,
    required this.name,
    this.notes,
    this.color,
    this.icon,
    this.isFavorite = false,
    this.date,
    this.createdAt,
    this.updatedAt,
  });

  factory Workout.fromMap(Map<String, dynamic> map) {
    return Workout(
      id: map['id'],
      name: map['workoutName'],
      notes: map['workoutNotes'],
      color: map['workoutColor'],
      icon: map['workoutIcon'],
      isFavorite: map['isFavorite'] == 1,
      date: map['date'] != null ? DateTime.parse(map['date']) : null,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'workoutName': name,
      'workoutNotes': notes,
      'workoutColor': color,
      'workoutIcon': icon,
      'isFavorite': isFavorite ? 1 : 0,
      'date': date?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  Workout copyWith({
    int? id,
    String? name,
    String? notes,
    String? color,
    String? icon,
    bool? isFavorite,
    DateTime? date,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Workout(
      id: id ?? this.id,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      isFavorite: isFavorite ?? this.isFavorite,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}