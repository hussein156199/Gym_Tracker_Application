import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'database_helper.dart';
import '../../models/food_model.dart';

final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper();
});

final foodRepositoryProvider = Provider<FoodRepository>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return FoodRepository(db);
});

class FoodRepository {
  final DatabaseHelper db;

  FoodRepository(this.db);

  Future<void> saveFood(Food food) async {
    await db.insertFood(food);
  }

  Future<void> saveFoods(List<Food> foods) async {
    await db.insertFoods(foods);
  }

  Future<List<Food>> getAllFoods() async {
    return await db.getAllFoods();
  }

  Future<List<Food>> searchFoods(String query) async {
    return await db.searchFoods(query);
  }

  Future<List<Food>> getFoodsByCategory(String category) async {
    return await db.getFoodsByCategory(category);
  }

  Future<List<String>> getAllCategories() async {
    return await db.getAllCategories();
  }

  Future<List<Food>> getFavoriteFoods() async {
    return await db.getFavoriteFoods();
  }

  Future<void> toggleFavorite(int id) async {
    await db.toggleFavorite(id);
  }

  Future<void> deleteAllFoods() async {
    await db.deleteAllFoods();
  }

  Future<Food?> getFoodById(int id) async {
    return await db.getFoodById(id);
  }
}