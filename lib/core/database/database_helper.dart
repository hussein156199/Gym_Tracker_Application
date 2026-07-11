import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import 'package:flutter/services.dart';
import '../../models/food_model.dart';
import '../constants/app_constants.dart';
import 'dart:io';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path;
    
    try {
      final documentsDirectory = await getApplicationDocumentsDirectory();
      path = join(documentsDirectory.path, AppConstants.databaseName);
    } catch (e) {
      print('⚠️ استخدام مسار مؤقت لقاعدة البيانات (Web)');
      path = 'gym_tracker.db';
    }
    
    return await openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createTables(db);
    await _importCsvData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createSessionTables(db);
    }
    if (oldVersion < 3) {
      await _createPlanTables(db);
    }
  }

  Future<void> _createTables(Database db) async {
    // جدول الطعام
    await db.execute('''
      CREATE TABLE foods (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        foodName TEXT NOT NULL,
        category TEXT NOT NULL,
        calories REAL NOT NULL,
        protein REAL NOT NULL,
        carbs REAL NOT NULL,
        fat REAL NOT NULL,
        iron REAL NOT NULL,
        vitaminC REAL NOT NULL,
        isFavorite INTEGER DEFAULT 0,
        createdAt TEXT,
        updatedAt TEXT
      )
    ''');

    await db.execute('CREATE INDEX idx_foodName ON foods(foodName)');
    await db.execute('CREATE INDEX idx_category ON foods(category)');
    await db.execute('CREATE INDEX idx_isFavorite ON foods(isFavorite)');

    // جدول الوجبات
    await db.execute('''
      CREATE TABLE meals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mealName TEXT NOT NULL,
        mealType TEXT NOT NULL,
        date TEXT NOT NULL,
        createdAt TEXT,
        updatedAt TEXT
      )
    ''');

    // جدول عناصر الوجبة
    await db.execute('''
      CREATE TABLE meal_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mealId INTEGER NOT NULL,
        foodId INTEGER NOT NULL,
        servingSize REAL NOT NULL,
        createdAt TEXT,
        updatedAt TEXT,
        FOREIGN KEY (mealId) REFERENCES meals(id) ON DELETE CASCADE,
        FOREIGN KEY (foodId) REFERENCES foods(id) ON DELETE CASCADE
      )
    ''');

    // جدول التمارين
    await db.execute('''
      CREATE TABLE workouts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        workoutName TEXT NOT NULL,
        workoutNotes TEXT,
        workoutColor TEXT,
        workoutIcon TEXT,
        isFavorite INTEGER DEFAULT 0,
        createdAt TEXT,
        updatedAt TEXT
      )
    ''');

    // جدول تمارين اليوم
    await db.execute('''
      CREATE TABLE workout_exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        workoutId INTEGER NOT NULL,
        exerciseName TEXT NOT NULL,
        targetSets INTEGER NOT NULL,
        targetReps INTEGER NOT NULL,
        targetWeight REAL NOT NULL,
        restTime INTEGER NOT NULL,
        warmupSets INTEGER DEFAULT 0,
        exerciseNotes TEXT,
        exerciseImage TEXT,
        orderIndex INTEGER NOT NULL,
        createdAt TEXT,
        updatedAt TEXT,
        FOREIGN KEY (workoutId) REFERENCES workouts(id) ON DELETE CASCADE
      )
    ''');

    await _createSessionTables(db);
    await _createPlanTables(db);
  }

  Future<void> _createSessionTables(Database db) async {
    // جدول جلسات التمرين
    await db.execute('''
      CREATE TABLE IF NOT EXISTS workout_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sessionId TEXT NOT NULL,
        workoutName TEXT NOT NULL,
        dayName TEXT NOT NULL,
        date TEXT NOT NULL,
        totalDuration INTEGER NOT NULL,
        totalExercises INTEGER NOT NULL,
        totalSets INTEGER NOT NULL,
        totalWeight REAL NOT NULL,
        createdAt TEXT,
        updatedAt TEXT
      )
    ''');

    // جدول تمارين الجلسة
    await db.execute('''
      CREATE TABLE IF NOT EXISTS session_exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sessionId INTEGER NOT NULL,
        exerciseName TEXT NOT NULL,
        sets INTEGER NOT NULL,
        reps INTEGER NOT NULL,
        weight REAL NOT NULL,
        restTime INTEGER NOT NULL,
        notes TEXT,
        equipment TEXT,
        orderIndex INTEGER NOT NULL,
        createdAt TEXT,
        updatedAt TEXT,
        FOREIGN KEY (sessionId) REFERENCES workout_sessions(id) ON DELETE CASCADE
      )
    ''');

    // جدول مجموعات التمرين
    await db.execute('''
      CREATE TABLE IF NOT EXISTS session_sets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exerciseId INTEGER NOT NULL,
        setNumber INTEGER NOT NULL,
        reps INTEGER NOT NULL,
        weight REAL NOT NULL,
        completedAt TEXT,
        createdAt TEXT,
        FOREIGN KEY (exerciseId) REFERENCES session_exercises(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _createPlanTables(Database db) async {
    // جدول خطط التمرين
    await db.execute('''
      CREATE TABLE IF NOT EXISTS workout_plans (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        notes TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // جدول أيام الخطة
    await db.execute('''
      CREATE TABLE IF NOT EXISTS plan_days (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        planId TEXT NOT NULL,
        dayIndex INTEGER NOT NULL,
        dayName TEXT NOT NULL,
        isRestDay INTEGER DEFAULT 0,
        FOREIGN KEY (planId) REFERENCES workout_plans(id) ON DELETE CASCADE
      )
    ''');

    // جدول تمارين الخطة
    await db.execute('''
      CREATE TABLE IF NOT EXISTS plan_exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        dayId INTEGER NOT NULL,
        exerciseId TEXT NOT NULL,
        name TEXT NOT NULL,
        sets INTEGER NOT NULL,
        reps INTEGER NOT NULL,
        weight REAL NOT NULL,
        setReps TEXT,
        setWeights TEXT,
        restTime INTEGER NOT NULL,
        notes TEXT,
        equipment TEXT,
        FOREIGN KEY (dayId) REFERENCES plan_days(id) ON DELETE CASCADE
      )
    ''');
  }

  // ============= دوال استيراد CSV =============

  Future<void> _importCsvData(Database db) async {
    try {
      final String csvString = await rootBundle.loadString(
        'assets/data/${AppConstants.csvFileName}',
      );
      
      List<List<dynamic>> csvTable = const CsvToListConverter().convert(csvString);
      List<Food> foods = [];
      
      for (var row in csvTable.skip(1)) {
        if (row.length >= 9) {
          try {
            final food = Food(
              foodName: row[0]?.toString() ?? '',
              category: row[1]?.toString() ?? '',
              calories: double.tryParse(row[2]?.toString() ?? '0') ?? 0,
              protein: double.tryParse(row[3]?.toString() ?? '0') ?? 0,
              carbs: double.tryParse(row[4]?.toString() ?? '0') ?? 0,
              fat: double.tryParse(row[5]?.toString() ?? '0') ?? 0,
              iron: double.tryParse(row[6]?.toString() ?? '0') ?? 0,
              vitaminC: double.tryParse(row[7]?.toString() ?? '0') ?? 0,
              isFavorite: false,
            );
            foods.add(food);
          } catch (e) {
            print('Error parsing row: $row, Error: $e');
          }
        }
      }
      
      if (foods.isNotEmpty) {
        final batch = db.batch();
        for (var food in foods) {
          food.createdAt = DateTime.now();
          food.updatedAt = DateTime.now();
          batch.insert('foods', food.toMap());
        }
        await batch.commit();
        print('✅ تم استيراد ${foods.length} صنف غذائي من CSV');
      } else {
        await _insertMockData(db);
      }
    } catch (e) {
      print('❌ خطأ في استيراد CSV: $e');
      await _insertMockData(db);
    }
  }

  Future<void> _insertMockData(Database db) async {
    final foods = [
      Food(foodName: 'تفاح', category: 'فواكه', calories: 52, protein: 0.3, carbs: 14, fat: 0.2, iron: 0.1, vitaminC: 4.6),
      Food(foodName: 'موز', category: 'فواكه', calories: 89, protein: 1.1, carbs: 23, fat: 0.3, iron: 0.3, vitaminC: 8.7),
      Food(foodName: 'برتقال', category: 'فواكه', calories: 47, protein: 0.9, carbs: 12, fat: 0.1, iron: 0.1, vitaminC: 53.2),
      Food(foodName: 'دجاج مشوي', category: 'لحوم', calories: 165, protein: 31, carbs: 0, fat: 3.6, iron: 1.3, vitaminC: 0),
      Food(foodName: 'سمك سلمون', category: 'أسماك', calories: 208, protein: 22, carbs: 0, fat: 13, iron: 0.8, vitaminC: 0),
      Food(foodName: 'أرز أبيض', category: 'حبوب', calories: 130, protein: 2.7, carbs: 28, fat: 0.3, iron: 0.4, vitaminC: 0),
    ];

    final batch = db.batch();
    for (var food in foods) {
      food.createdAt = DateTime.now();
      food.updatedAt = DateTime.now();
      batch.insert('foods', food.toMap());
    }
    await batch.commit();
    print('✅ تم إدراج ${foods.length} صنف غذائي تجريبي');
  }

  // ============= دوال الطعام =============

  Future<int> insertFood(Food food) async {
    final db = await database;
    food.createdAt = DateTime.now();
    food.updatedAt = DateTime.now();
    return await db.insert('foods', food.toMap());
  }

  Future<void> insertFoods(List<Food> foods) async {
    final db = await database;
    final batch = db.batch();
    for (var food in foods) {
      food.createdAt = DateTime.now();
      food.updatedAt = DateTime.now();
      batch.insert('foods', food.toMap());
    }
    await batch.commit();
  }

  Future<List<Food>> getAllFoods() async {
    final db = await database;
    final result = await db.query('foods', orderBy: 'foodName');
    return result.map((map) => Food.fromMap(map)).toList();
  }

  Future<List<Food>> searchFoods(String query) async {
    final db = await database;
    final result = await db.query(
      'foods',
      where: 'foodName LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'foodName',
    );
    return result.map((map) => Food.fromMap(map)).toList();
  }

  Future<List<Food>> getFoodsByCategory(String category) async {
    final db = await database;
    final result = await db.query(
      'foods',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'foodName',
    );
    return result.map((map) => Food.fromMap(map)).toList();
  }

  Future<List<String>> getAllCategories() async {
    final db = await database;
    final result = await db.query(
      'foods',
      columns: ['category'],
      distinct: true,
      orderBy: 'category',
    );
    return result.map((map) => map['category'] as String).toList();
  }

  Future<List<Food>> getFavoriteFoods() async {
    final db = await database;
    final result = await db.query(
      'foods',
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'foodName',
    );
    return result.map((map) => Food.fromMap(map)).toList();
  }

  Future<void> toggleFavorite(int id) async {
    final db = await database;
    final food = await getFoodById(id);
    if (food != null) {
      final newFavorite = !food.isFavorite;
      await db.update(
        'foods',
        {
          'isFavorite': newFavorite ? 1 : 0,
          'updatedAt': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  Future<Food?> getFoodById(int id) async {
    final db = await database;
    final result = await db.query(
      'foods',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return Food.fromMap(result.first);
    }
    return null;
  }

  Future<void> deleteAllFoods() async {
    final db = await database;
    await db.delete('foods');
  }

  // ============= دوال جلسات التمرين =============

  Future<int> insertWorkoutSession(Map<String, dynamic> session) async {
    final db = await database;
    session['createdAt'] = DateTime.now().toIso8601String();
    session['updatedAt'] = DateTime.now().toIso8601String();
    return await db.insert('workout_sessions', session);
  }

  Future<int> insertSessionExercise(Map<String, dynamic> exercise) async {
    final db = await database;
    exercise['createdAt'] = DateTime.now().toIso8601String();
    exercise['updatedAt'] = DateTime.now().toIso8601String();
    return await db.insert('session_exercises', exercise);
  }

  Future<int> insertSessionSet(Map<String, dynamic> setRecord) async {
    final db = await database;
    setRecord['createdAt'] = DateTime.now().toIso8601String();
    return await db.insert('session_sets', setRecord);
  }

  Future<List<Map<String, dynamic>>> getAllWorkoutSessions() async {
    final db = await database;
    return await db.query(
      'workout_sessions',
      orderBy: 'date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getSessionExercises(int sessionId) async {
    final db = await database;
    return await db.query(
      'session_exercises',
      where: 'sessionId = ?',
      whereArgs: [sessionId],
      orderBy: 'orderIndex',
    );
  }

  Future<List<Map<String, dynamic>>> getExerciseSets(int exerciseId) async {
    final db = await database;
    return await db.query(
      'session_sets',
      where: 'exerciseId = ?',
      whereArgs: [exerciseId],
      orderBy: 'setNumber',
    );
  }

  // ============= دوال الإحصائيات =============

  Future<int> getWorkoutsCountThisMonth() async {
    final db = await database;
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    
    final List<Map<String, dynamic>> result = await db.query(
      'workout_sessions',
      where: 'date >= ?',
      whereArgs: [startOfMonth.toIso8601String()],
    );
    return result.length;
  }

  Future<int> getTotalWorkoutDuration() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query('workout_sessions');
    int total = 0;
    for (var session in result) {
      total += session['totalDuration'] as int? ?? 0;
    }
    return total;
  }

  Future<int> getTotalWorkouts() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query('workout_sessions');
    return result.length;
  }

  Future<int> getTotalSets() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query('workout_sessions');
    int total = 0;
    for (var session in result) {
      total += session['totalSets'] as int? ?? 0;
    }
    return total;
  }

  Future<double> getTotalWeight() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query('workout_sessions');
    double total = 0.0;
    for (var session in result) {
      total += session['totalWeight'] as double? ?? 0.0;
    }
    return total;
  }

  Future<int> getStreakDays() async {
    final db = await database;
    final List<Map<String, dynamic>> sessions = await db.query(
      'workout_sessions',
      orderBy: 'date DESC',
    );
    
    if (sessions.isEmpty) return 0;
    
    int streak = 0;
    DateTime? lastDate;
    
    for (var session in sessions) {
      final date = DateTime.parse(session['date'] as String);
      final dateOnly = DateTime(date.year, date.month, date.day);
      
      if (lastDate == null) {
        lastDate = dateOnly;
        streak = 1;
      } else {
        final diff = lastDate.difference(dateOnly).inDays;
        if (diff == 1) {
          streak++;
          lastDate = dateOnly;
        } else if (diff == 0) {
          continue;
        } else {
          break;
        }
      }
    }
    
    return streak;
  }

  // ============= دوال خطط التمرين =============

  Future<void> insertWorkoutPlan(Map<String, dynamic> plan) async {
    final db = await database;
    await db.insert('workout_plans', plan);
  }

  Future<int> insertPlanDay(Map<String, dynamic> day) async {
    final db = await database;
    return await db.insert('plan_days', day);
  }

  Future<void> insertPlanExercise(Map<String, dynamic> exercise) async {
    final db = await database;
    await db.insert('plan_exercises', exercise);
  }

  Future<List<Map<String, dynamic>>> getAllWorkoutPlans() async {
    final db = await database;
    return await db.query(
      'workout_plans',
      orderBy: 'createdAt DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getPlanDays(String planId) async {
    final db = await database;
    return await db.query(
      'plan_days',
      where: 'planId = ?',
      whereArgs: [planId],
      orderBy: 'dayIndex',
    );
  }

  Future<List<Map<String, dynamic>>> getPlanExercises(int dayId) async {
    final db = await database;
    return await db.query(
      'plan_exercises',
      where: 'dayId = ?',
      whereArgs: [dayId],
    );
  }

  Future<void> deleteWorkoutPlan(String id) async {
    final db = await database;
    await db.delete(
      'workout_plans',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteAllWorkoutPlans() async {
    final db = await database;
    await db.delete('workout_plans');
  }

  // ============= دوال الوجبات =============

  Future<int> insertMeal(Map<String, dynamic> meal) async {
    final db = await database;
    meal['createdAt'] = DateTime.now().toIso8601String();
    meal['updatedAt'] = DateTime.now().toIso8601String();
    return await db.insert('meals', meal);
  }

  Future<int> insertMealItem(Map<String, dynamic> mealItem) async {
    final db = await database;
    mealItem['createdAt'] = DateTime.now().toIso8601String();
    mealItem['updatedAt'] = DateTime.now().toIso8601String();
    return await db.insert('meal_items', mealItem);
  }

  // ============= دوال التمارين =============

  Future<int> insertWorkout(Map<String, dynamic> workout) async {
    final db = await database;
    workout['createdAt'] = DateTime.now().toIso8601String();
    workout['updatedAt'] = DateTime.now().toIso8601String();
    return await db.insert('workouts', workout);
  }

  Future<int> insertWorkoutExercise(Map<String, dynamic> exercise) async {
    final db = await database;
    exercise['createdAt'] = DateTime.now().toIso8601String();
    exercise['updatedAt'] = DateTime.now().toIso8601String();
    return await db.insert('workout_exercises', exercise);
  }

  // ============= دوال مساعدة =============

  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('meal_items');
    await db.delete('meals');
    await db.delete('workout_exercises');
    await db.delete('workouts');
    await db.delete('foods');
    await db.delete('session_sets');
    await db.delete('session_exercises');
    await db.delete('workout_sessions');
    await db.delete('plan_exercises');
    await db.delete('plan_days');
    await db.delete('workout_plans');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}