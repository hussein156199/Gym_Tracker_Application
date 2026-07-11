import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';

class CaloriesScreen extends ConsumerStatefulWidget {
  const CaloriesScreen({super.key});

  @override
  ConsumerState<CaloriesScreen> createState() => _CaloriesScreenState();
}

class _CaloriesScreenState extends ConsumerState<CaloriesScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _ageController = TextEditingController();
  
  String _gender = 'ذكر';
  String _activityLevel = 'متوسط (3-5 أيام في الأسبوع)';
  
  double _bmr = 0;
  double _dailyCalories = 0;
  bool _calculated = false;

  // مستويات النشاط
  final Map<String, double> _activityFactors = {
    'خامل (قليل الحركة)': 1.2,
    'خفيف (1-3 أيام في الأسبوع)': 1.375,
    'متوسط (3-5 أيام في الأسبوع)': 1.55,
    'نشط (6-7 أيام في الأسبوع)': 1.725,
    'نشط جداً (مرتين في اليوم)': 1.9,
  };

  void _calculateCalories() {
    final double? weight = double.tryParse(_weightController.text);
    final double? height = double.tryParse(_heightController.text);
    final int? age = int.tryParse(_ageController.text);
    
    if (weight != null && height != null && age != null) {
      if (_gender == 'ذكر') {
        _bmr = (10 * weight) + (6.25 * height) - (5 * age) + 5;
      } else {
        _bmr = (10 * weight) + (6.25 * height) - (5 * age) - 161;
      }
      
      final activityFactor = _activityFactors[_activityLevel] ?? 1.55;
      _dailyCalories = _bmr * activityFactor;
      _calculated = true;
      setState(() {});
    }
  }

  void _resetCalculator() {
    setState(() {
      _weightController.clear();
      _heightController.clear();
      _ageController.clear();
      _bmr = 0;
      _dailyCalories = 0;
      _calculated = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // ✅ اختصار النص
        title: const Text(
          'حاسبة السعرات',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          if (_calculated)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _resetCalculator,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildHeaderCard(context),
              const SizedBox(height: 16),
              _buildInputFields(context),
              const SizedBox(height: 16),
              _buildCalculateButton(context),
              if (_calculated) ...[
                const SizedBox(height: 16),
                _buildResultCard(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.red.shade50,
              Colors.red.shade100.withOpacity(0.3),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.local_fire_department,
                size: 32,
                color: Colors.red.shade700,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🔥 احسب احتياجك اليومي',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'أدخل بياناتك لمعرفة السعرات المطلوبة',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.red.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputFields(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person_outline, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'البيانات الشخصية',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            
            // الجنس
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('الجنس'),
              trailing: DropdownButton<String>(
                value: _gender,
                items: const [
                  DropdownMenuItem(value: 'ذكر', child: Text('ذكر')),
                  DropdownMenuItem(value: 'أنثى', child: Text('أنثى')),
                ],
                onChanged: (value) {
                  setState(() {
                    _gender = value!;
                  });
                },
              ),
            ),
            
            // العمر
            _buildNumberField(
              label: 'العمر (سنة)',
              controller: _ageController,
              icon: Icons.cake,
            ),
            
            const SizedBox(height: 12),
            
            // الوزن والطول
            Row(
              children: [
                Expanded(
                  child: _buildNumberField(
                    label: 'الوزن (كجم)',
                    controller: _weightController,
                    icon: Icons.monitor_weight,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildNumberField(
                    label: 'الطول (سم)',
                    controller: _heightController,
                    icon: Icons.height,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // مستوى النشاط
            ListTile(
              leading: const Icon(Icons.directions_run),
              title: const Text('مستوى النشاط'),
              trailing: DropdownButton<String>(
                value: _activityLevel,
                items: _activityFactors.keys.map((key) {
                  return DropdownMenuItem(
                    value: key,
                    child: SizedBox(
                      width: 120,
                      child: Text(
                        key,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _activityLevel = value!;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: 'أدخل $label',
          prefixIcon: Icon(icon, size: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
        keyboardType: TextInputType.number,
        validator: (value) {
          if (value?.isEmpty ?? true) {
            return 'الرجاء إدخال قيمة';
          }
          if (double.tryParse(value!) == null) {
            return 'الرجاء إدخال رقم صحيح';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildCalculateButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          if (_formKey.currentState?.validate() ?? false) {
            _calculateCalories();
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red.shade700,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.calculate),
            SizedBox(width: 8),
            Text(
              'حساب السعرات',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(BuildContext context) {
    final totalCalories = _dailyCalories;
    final maintain = totalCalories.toStringAsFixed(0);
    final lose = (totalCalories - 300).toStringAsFixed(0);
    final gain = (totalCalories + 300).toStringAsFixed(0);
    final bmrValue = _bmr.toStringAsFixed(0);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.green.shade50,
              Colors.green.shade100.withOpacity(0.3),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: Colors.green.shade700,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'نتيجة الحساب',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // BMR
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'معدل الأيض الأساسي',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  Text(
                    '$bmrValue سعرة',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            
            // السعرات اليومية
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.red.shade50, Colors.red.shade100.withOpacity(0.3)],
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.local_fire_department,
                        color: Colors.red.shade700,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'السعرات اليومية',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$maintain سعرة',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            
            // أهداف إضافية
            Row(
              children: [
                Expanded(
                  child: _buildGoalCard(
                    context,
                    title: 'الحفاظ',
                    value: '$maintain',
                    color: Colors.blue,
                    icon: Icons.balance,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _buildGoalCard(
                    context,
                    title: 'فقدان',
                    value: '$lose',
                    color: Colors.orange,
                    icon: Icons.trending_down,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _buildGoalCard(
                    context,
                    title: 'زيادة',
                    value: '$gain',
                    color: Colors.green,
                    icon: Icons.trending_up,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalCard(
    BuildContext context, {
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 8,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}