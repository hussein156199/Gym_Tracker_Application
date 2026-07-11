import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../models/food_model.dart';
import '../../../../l10n/app_localizations.dart';

class NutritionScreen extends ConsumerStatefulWidget {
  const NutritionScreen({super.key});

  @override
  ConsumerState<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends ConsumerState<NutritionScreen> {
  // قائمة الأطعمة
  List<Food> _allFoods = [];
  List<Food> _filteredFoods = [];
  List<Food> _selectedFoods = []; // الأطعمة المختارة للحاسبة
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedCategory = 'الكل';
  List<String> _categories = ['الكل'];

  // متغيرات الحاسبة
  double _totalCalories = 0;
  double _totalProtein = 0;
  double _totalCarbs = 0;
  double _totalFat = 0;

  @override
  void initState() {
    super.initState();
    _loadFoods();
  }

  Future<void> _loadFoods() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final repository = ref.read(foodRepositoryProvider);
      final foods = await repository.getAllFoods();
      
      if (foods.isNotEmpty) {
        setState(() {
          _allFoods = foods;
          _filteredFoods = foods;
          _categories = ['الكل', ...foods.map((f) => f.category).toSet().toList()];
          _isLoading = false;
        });
      } else {
        // إذا كانت قاعدة البيانات فارغة، استخدم بيانات تجريبية
        _loadMockData();
      }
    } catch (e) {
      print('❌ خطأ في تحميل البيانات: $e');
      _loadMockData();
    }
  }

  void _loadMockData() {
    final foods = [
      Food(
        id: 1,
        foodName: 'تفاح',
        category: 'فواكه',
        calories: 52,
        protein: 0.3,
        carbs: 14,
        fat: 0.2,
        iron: 0.1,
        vitaminC: 4.6,
      ),
      Food(
        id: 2,
        foodName: 'موز',
        category: 'فواكه',
        calories: 89,
        protein: 1.1,
        carbs: 23,
        fat: 0.3,
        iron: 0.3,
        vitaminC: 8.7,
      ),
      Food(
        id: 3,
        foodName: 'برتقال',
        category: 'فواكه',
        calories: 47,
        protein: 0.9,
        carbs: 12,
        fat: 0.1,
        iron: 0.1,
        vitaminC: 53.2,
      ),
      Food(
        id: 4,
        foodName: 'دجاج مشوي',
        category: 'لحوم',
        calories: 165,
        protein: 31,
        carbs: 0,
        fat: 3.6,
        iron: 1.3,
        vitaminC: 0,
      ),
      Food(
        id: 5,
        foodName: 'سمك سلمون',
        category: 'أسماك',
        calories: 208,
        protein: 22,
        carbs: 0,
        fat: 13,
        iron: 0.8,
        vitaminC: 0,
      ),
      Food(
        id: 6,
        foodName: 'أرز أبيض',
        category: 'حبوب',
        calories: 130,
        protein: 2.7,
        carbs: 28,
        fat: 0.3,
        iron: 0.4,
        vitaminC: 0,
      ),
      Food(
        id: 7,
        foodName: 'خبز أسمر',
        category: 'حبوب',
        calories: 247,
        protein: 13,
        carbs: 42,
        fat: 3.4,
        iron: 2.5,
        vitaminC: 0,
      ),
      Food(
        id: 8,
        foodName: 'لبن',
        category: 'ألبان',
        calories: 42,
        protein: 3.4,
        carbs: 5,
        fat: 1,
        iron: 0.1,
        vitaminC: 0,
      ),
      Food(
        id: 9,
        foodName: 'جبنة شيدر',
        category: 'ألبان',
        calories: 402,
        protein: 25,
        carbs: 1.3,
        fat: 33,
        iron: 0.6,
        vitaminC: 0,
      ),
      Food(
        id: 10,
        foodName: 'بيض',
        category: 'بيض',
        calories: 155,
        protein: 13,
        carbs: 1.1,
        fat: 11,
        iron: 1.2,
        vitaminC: 0,
      ),
      Food(
        id: 11,
        foodName: 'بطاطس',
        category: 'خضروات',
        calories: 77,
        protein: 2,
        carbs: 17,
        fat: 0.1,
        iron: 0.8,
        vitaminC: 19.7,
      ),
      Food(
        id: 12,
        foodName: 'طماطم',
        category: 'خضروات',
        calories: 18,
        protein: 0.9,
        carbs: 3.9,
        fat: 0.2,
        iron: 0.3,
        vitaminC: 14,
      ),
    ];

    setState(() {
      _allFoods = foods;
      _filteredFoods = foods;
      _categories = ['الكل', ...foods.map((f) => f.category).toSet().toList()];
      _isLoading = false;
    });
  }

  void _filterFoods() {
    setState(() {
      _filteredFoods = _allFoods.where((food) {
        final matchesSearch = food.foodName
            .toLowerCase()
            .contains(_searchQuery.toLowerCase());
        final matchesCategory = _selectedCategory == 'الكل' ||
            food.category == _selectedCategory;
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  void _addToMeal(Food food) {
    setState(() {
      _selectedFoods.add(Food(
        id: food.id,
        foodName: food.foodName,
        category: food.category,
        calories: food.calories,
        protein: food.protein,
        carbs: food.carbs,
        fat: food.fat,
        iron: food.iron,
        vitaminC: food.vitaminC,
      ));
      _calculateTotal();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ تم إضافة ${food.foodName} للوجبة'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _removeFromMeal(int index) {
    setState(() {
      _selectedFoods.removeAt(index);
      _calculateTotal();
    });
  }

  void _calculateTotal() {
    setState(() {
      _totalCalories = _selectedFoods.fold(0, (sum, f) => sum + f.calories);
      _totalProtein = _selectedFoods.fold(0, (sum, f) => sum + f.protein);
      _totalCarbs = _selectedFoods.fold(0, (sum, f) => sum + f.carbs);
      _totalFat = _selectedFoods.fold(0, (sum, f) => sum + f.fat);
    });
  }

  void _clearMeal() {
    setState(() {
      _selectedFoods.clear();
      _totalCalories = 0;
      _totalProtein = 0;
      _totalCarbs = 0;
      _totalFat = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.nutrition),
        actions: [
          IconButton(
            icon: const Icon(Icons.calculate),
            onPressed: () {
              _showMealCalculator(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // شريط البحث والفلتر
          _buildSearchBar(context),
          // قائمة الأطعمة
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredFoods.isEmpty
                    ? _buildEmptyState(context)
                    : ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: _filteredFoods.length,
                        itemBuilder: (context, index) {
                          final food = _filteredFoods[index];
                          return _buildFoodCard(context, food);
                        },
                      ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Column(
        children: [
          // بحث
          TextField(
            decoration: InputDecoration(
              hintText: '🔍 ابحث عن طعام...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
                _filterFoods();
              });
            },
          ),
          const SizedBox(height: 8),
          // فلتر التصنيفات
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                        _filterFoods();
                      });
                    },
                    backgroundColor: Colors.grey.shade100,
                    selectedColor: AppColors.primary.withOpacity(0.2),
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primary : Colors.grey.shade700,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodCard(BuildContext context, Food food) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          _showFoodDetails(context, food);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // أيقونة التصنيف
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: _getCategoryColor(food.category).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getCategoryIcon(food.category),
                  color: _getCategoryColor(food.category),
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              // معلومات الطعام
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.foodName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getCategoryColor(food.category).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            food.category,
                            style: TextStyle(
                              fontSize: 10,
                              color: _getCategoryColor(food.category),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          children: [
                            const Icon(Icons.local_fire_department, size: 14, color: Colors.orange),
                            Text(
                              ' ${food.calories.toStringAsFixed(0)} سعرة',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // زر الإضافة
              IconButton(
                icon: Icon(
                  Icons.add_circle,
                  color: AppColors.primary,
                  size: 28,
                ),
                onPressed: () => _addToMeal(food),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.restaurant,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد نتائج',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'جرب البحث بكلمة مختلفة',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  void _showFoodDetails(BuildContext context, Food food) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // عنوان
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: _getCategoryColor(food.category).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    _getCategoryIcon(food.category),
                    color: _getCategoryColor(food.category),
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        food.foodName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        food.category,
                        style: TextStyle(
                          fontSize: 14,
                          color: _getCategoryColor(food.category),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 16),
            
            // تفاصيل السعرات
            _buildNutritionRow('السعرات الحرارية', '${food.calories.toStringAsFixed(0)} سعرة', Icons.local_fire_department, Colors.orange),
            _buildNutritionRow('البروتين', '${food.protein.toStringAsFixed(1)} جرام', Icons.fitness_center, Colors.blue),
            _buildNutritionRow('الكربوهيدرات', '${food.carbs.toStringAsFixed(1)} جرام', Icons.bubble_chart, Colors.green),
            _buildNutritionRow('الدهون', '${food.fat.toStringAsFixed(1)} جرام', Icons.water_drop, Colors.red),
            _buildNutritionRow('الحديد', '${food.iron.toStringAsFixed(1)} ملجم', Icons.science, Colors.purple),
            _buildNutritionRow('فيتامين سي', '${food.vitaminC.toStringAsFixed(1)} ملجم', Icons.health_and_safety, Colors.teal),
            
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _addToMeal(food);
                },
                icon: const Icon(Icons.add),
                label: const Text('إضافة للوجبة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionRow(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // حاسبة الوجبات
  void _showMealCalculator(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Container(
            padding: const EdgeInsets.all(24),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calculate, color: AppColors.primary),
                        const SizedBox(width: 8),
                        const Text(
                          'حاسبة الوجبات',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 8),
                
                if (_selectedFoods.isEmpty) ...[
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(Icons.restaurant_menu, size: 60, color: Colors.grey),
                          SizedBox(height: 12),
                          Text(
                            'أضف أطعمة للوجبة',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                          Text(
                            'اضغط على + في قائمة الأطعمة',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  // قائمة الأطعمة المختارة
                  Expanded(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _selectedFoods.length,
                      itemBuilder: (context, index) {
                        final food = _selectedFoods[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _getCategoryColor(food.category).withOpacity(0.1),
                              child: Icon(
                                _getCategoryIcon(food.category),
                                color: _getCategoryColor(food.category),
                                size: 18,
                              ),
                            ),
                            title: Text(food.foodName),
                            subtitle: Text('${food.calories.toStringAsFixed(0)} سعرة'),
                            trailing: IconButton(
                              icon: const Icon(Icons.remove_circle, color: Colors.red),
                              onPressed: () {
                                _removeFromMeal(index);
                                setState(() {});
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  
                  const Divider(),
                  
                  // إجمالي الوجبة
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary.withOpacity(0.1), AppColors.primary.withOpacity(0.05)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'إجمالي الوجبة',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildTotalItem('السعرات', '${_totalCalories.toStringAsFixed(0)}', Icons.local_fire_department, Colors.orange),
                            _buildTotalItem('بروتين', '${_totalProtein.toStringAsFixed(1)}g', Icons.fitness_center, Colors.blue),
                            _buildTotalItem('كربوهيدرات', '${_totalCarbs.toStringAsFixed(1)}g', Icons.bubble_chart, Colors.green),
                            _buildTotalItem('دهون', '${_totalFat.toStringAsFixed(1)}g', Icons.water_drop, Colors.red),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            _clearMeal();
                            setState(() {});
                          },
                          icon: const Icon(Icons.delete),
                          label: const Text('مسح الكل'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('✅ تم حفظ الوجبة'),
                                backgroundColor: Colors.green,
                              ),
                            );
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.save),
                          label: const Text('حفظ الوجبة'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTotalItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }

  // دوال مساعدة للألوان والأيقونات
  Color _getCategoryColor(String category) {
    switch (category) {
      case 'فواكه':
        return Colors.orange;
      case 'خضروات':
        return Colors.green;
      case 'لحوم':
        return Colors.red;
      case 'أسماك':
        return Colors.blue;
      case 'حبوب':
        return Colors.brown;
      case 'ألبان':
        return Colors.indigo;
      case 'بيض':
        return Colors.amber;
      case 'مشروبات':
        return Colors.cyan;
      case 'حلويات':
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'فواكه':
        return Icons.apple;
      case 'خضروات':
        return Icons.eco;
      case 'لحوم':
        return Icons.restaurant;
      case 'أسماك':
        return Icons.set_meal;
      case 'حبوب':
        return Icons.grass;
      case 'ألبان':
        return Icons.emoji_food_beverage;
      case 'بيض':
        return Icons.circle;
      case 'مشروبات':
        return Icons.local_drink;
      case 'حلويات':
        return Icons.cake;
      default:
        return Icons.food_bank;
    }
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: 2,
      selectedItemColor: Theme.of(context).colorScheme.primary,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.fitness_center),
          label: 'Workout',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.restaurant),
          label: 'Nutrition',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.history),
          label: 'History',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: 'Settings',
        ),
      ],
      onTap: (index) {
        switch (index) {
          case 0:
            context.go('/');
            break;
          case 1:
            context.go('/workout');
            break;
          case 2:
            context.go('/nutrition');
            break;
          case 3:
            context.go('/history');
            break;
          case 4:
            context.go('/settings');
            break;
        }
      },
    );
  }
}