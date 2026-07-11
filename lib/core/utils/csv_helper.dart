import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:flutter/services.dart';
import '../../models/food_model.dart';
import '../constants/app_constants.dart';

class CsvHelper {
  static Future<List<Food>> loadFoodsFromCsv() async {
    try {
      // قراءة ملف CSV من assets
      final String csvString = await rootBundle.loadString(
        'assets/data/${AppConstants.csvFileName}',
      );
      
      // تحويل CSV إلى List
      List<List<dynamic>> csvTable = const CsvToListConverter().convert(csvString);
      
      // تخطي الصف الأول (العناوين)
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
      
      return foods;
    } catch (e) {
      print('Error loading CSV: $e');
      return [];
    }
  }
}