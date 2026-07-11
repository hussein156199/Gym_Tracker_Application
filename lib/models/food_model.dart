class Food {
  int? id;
  String foodName;
  String category;
  double calories;
  double protein;
  double carbs;
  double fat;
  double iron;
  double vitaminC;
  bool isFavorite;
  DateTime? createdAt;
  DateTime? updatedAt;

  Food({
    this.id,
    required this.foodName,
    required this.category,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.iron,
    required this.vitaminC,
    this.isFavorite = false,
    this.createdAt,
    this.updatedAt,
  });

  // تحويل من Map إلى Object
  factory Food.fromMap(Map<String, dynamic> map) {
    return Food(
      id: map['id'],
      foodName: map['foodName'],
      category: map['category'],
      calories: map['calories'],
      protein: map['protein'],
      carbs: map['carbs'],
      fat: map['fat'],
      iron: map['iron'],
      vitaminC: map['vitaminC'],
      isFavorite: map['isFavorite'] == 1,
      createdAt: map['createdAt'] != null 
          ? DateTime.parse(map['createdAt']) 
          : null,
      updatedAt: map['updatedAt'] != null 
          ? DateTime.parse(map['updatedAt']) 
          : null,
    );
  }

  // تحويل من Object إلى Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'foodName': foodName,
      'category': category,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'iron': iron,
      'vitaminC': vitaminC,
      'isFavorite': isFavorite ? 1 : 0,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // نسخة من الكائن
  Food copyWith({
    int? id,
    String? foodName,
    String? category,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    double? iron,
    double? vitaminC,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Food(
      id: id ?? this.id,
      foodName: foodName ?? this.foodName,
      category: category ?? this.category,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      iron: iron ?? this.iron,
      vitaminC: vitaminC ?? this.vitaminC,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}