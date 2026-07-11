import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';

class InbodyScreen extends ConsumerStatefulWidget {
  const InbodyScreen({super.key});

  @override
  ConsumerState<InbodyScreen> createState() => _InbodyScreenState();
}

class _InbodyScreenState extends ConsumerState<InbodyScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // بيانات الجسم - كلها فارغة بدون أرقام افتراضية
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _ageController = TextEditingController();
  final _bodyFatController = TextEditingController();
  final _muscleMassController = TextEditingController();
  final _bmiController = TextEditingController();
  final _waistController = TextEditingController();
  final _hipController = TextEditingController();
  final _chestController = TextEditingController();
  final _armController = TextEditingController();
  final _thighController = TextEditingController();
  final _calfController = TextEditingController();
  final _shoulderController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  String _gender = 'ذكر';
  String _activityLevel = 'متوسط';

  // حساب BMI تلقائي
  void _calculateBMI() {
    final double? weight = double.tryParse(_weightController.text);
    final double? height = double.tryParse(_heightController.text);
    
    if (weight != null && height != null && height > 0) {
      final heightInMeters = height / 100;
      final bmi = weight / (heightInMeters * heightInMeters);
      _bmiController.text = bmi.toStringAsFixed(1);
    } else {
      _bmiController.text = '';
    }
    // تحديث واجهة المستخدم
    setState(() {});
  }

  String _getBMIStatus(double bmi) {
    if (bmi < 18.5) return 'نقص وزن';
    if (bmi < 25) return 'وزن طبيعي';
    if (bmi < 30) return 'زيادة وزن';
    if (bmi < 35) return 'سمنة درجة أولى';
    if (bmi < 40) return 'سمنة درجة ثانية';
    return 'سمنة مفرطة';
  }

  Color _getBMIColor(double bmi) {
    if (bmi < 18.5) return Colors.blue;
    if (bmi < 25) return Colors.green;
    if (bmi < 30) return Colors.orange;
    if (bmi < 35) return Colors.orange.shade700;
    if (bmi < 40) return Colors.red.shade700;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('بيانات الجسم'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveInbody,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildHeaderCard(context),
              const SizedBox(height: 16),
              _buildPersonalInfo(context),
              const SizedBox(height: 16),
              _buildBodyMeasurements(context),
              const SizedBox(height: 16),
              _buildBodyComposition(context),
              const SizedBox(height: 16),
              _buildHealthStatus(context),
              const SizedBox(height: 16),
              _buildSaveButton(context),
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
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.lightPrimary,
              AppColors.lightPrimary.withOpacity(0.3),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'سجل بيانات جسمك',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'تتبع تقدمك البدني بدقة',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.primary.withOpacity(0.7),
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

  Widget _buildPersonalInfo(BuildContext context) {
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
                  'المعلومات الشخصية',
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
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('التاريخ'),
              subtitle: Text(
                '${_selectedDate.year}/${_selectedDate.month}/${_selectedDate.day}',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() {
                      _selectedDate = date;
                    });
                  }
                },
              ),
            ),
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
            _buildNumberField(
              label: 'العمر (سنة)',
              controller: _ageController,
              icon: Icons.cake,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBodyMeasurements(BuildContext context) {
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
                Icon(Icons.straighten, color: AppColors.info, size: 20),
                const SizedBox(width: 8),
                Text(
                  'قياسات الجسم',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.info,
                  ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildNumberField(
                    label: 'الوزن (كجم)',
                    controller: _weightController,
                    icon: Icons.monitor_weight,
                    onChanged: (value) => _calculateBMI(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildNumberField(
                    label: 'الطول (سم)',
                    controller: _heightController,
                    icon: Icons.height,
                    onChanged: (value) => _calculateBMI(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildNumberField(
                    label: 'محيط الصدر (سم)',
                    controller: _chestController,
                    icon: Icons.straighten,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildNumberField(
                    label: 'محيط الخصر (سم)',
                    controller: _waistController,
                    icon: Icons.straighten,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildNumberField(
                    label: 'محيط الورك (سم)',
                    controller: _hipController,
                    icon: Icons.straighten,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildNumberField(
                    label: 'محيط الكتف (سم)',
                    controller: _shoulderController,
                    icon: Icons.straighten,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildNumberField(
                    label: 'محيط الذراع (سم)',
                    controller: _armController,
                    icon: Icons.straighten,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildNumberField(
                    label: 'محيط الفخذ (سم)',
                    controller: _thighController,
                    icon: Icons.straighten,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildNumberField(
              label: 'محيط الساق (سم)',
              controller: _calfController,
              icon: Icons.straighten,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBodyComposition(BuildContext context) {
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
                Icon(Icons.fitness_center, color: AppColors.success, size: 20),
                const SizedBox(width: 8),
                Text(
                  'تركيبة الجسم',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildNumberField(
                    label: 'نسبة الدهون (%)',
                    controller: _bodyFatController,
                    icon: Icons.water_drop,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildNumberField(
                    label: 'كتلة العضلات (كجم)',
                    controller: _muscleMassController,
                    icon: Icons.fitness_center,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildNumberField(
              label: 'مؤشر كتلة الجسم (BMI)',
              controller: _bmiController,
              icon: Icons.calculate,
              readOnly: true,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.lightInfo,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.info.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.info),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'مؤشر كتلة الجسم الطبيعي يتراوح بين 18.5 - 24.9',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.info,
                      ),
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

  Widget _buildHealthStatus(BuildContext context) {
    final bmiText = _bmiController.text;
    final bmi = double.tryParse(bmiText) ?? 0;
    final hasData = bmiText.isNotEmpty && bmi > 0;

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
                Icon(Icons.assessment, color: Colors.orange.shade700, size: 20),
                const SizedBox(width: 8),
                Text(
                  'تقييم الحالة الصحية',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade700,
                  ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            // عرض التقييم إذا كان هناك بيانات
            if (hasData) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_getBMIColor(bmi).withOpacity(0.1), _getBMIColor(bmi).withOpacity(0.05)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _getBMIColor(bmi).withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Icon(
                      bmi < 18.5 ? Icons.arrow_upward :
                      bmi < 25 ? Icons.check_circle :
                      Icons.warning,
                      color: _getBMIColor(bmi),
                      size: 50,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'مؤشر كتلة الجسم: ${bmi.toStringAsFixed(1)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _getBMIColor(bmi),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getBMIColor(bmi).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _getBMIStatus(bmi),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _getBMIColor(bmi),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildHealthTip(context, '🍎 التغذية', bmi < 25),
                          _buildHealthTip(context, '🏃 النشاط', bmi < 30),
                          _buildHealthTip(context, '💧 الترطيب', true),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // رسالة عندما لا توجد بيانات
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200, width: 2),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.grey.shade400,
                      size: 50,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '📊 أدخل الوزن والطول',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'سيتم حساب مؤشر كتلة الجسم\nوتقييم حالتك الصحية تلقائياً',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHealthTip(BuildContext context, String label, bool isGood) {
    return Column(
      children: [
        Icon(
          isGood ? Icons.check_circle : Icons.warning,
          color: isGood ? Colors.green : Colors.orange,
          size: 22,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isGood ? Colors.green : Colors.orange,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildNumberField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool readOnly = false,
    void Function(String)? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        decoration: InputDecoration(
          labelText: label,
          hintText: 'أدخل $label',
          prefixIcon: Icon(icon, size: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          filled: true,
          fillColor: readOnly ? Colors.grey.shade50 : null,
        ),
        keyboardType: TextInputType.number,
        onChanged: onChanged,
        validator: (value) {
          if (value?.isEmpty ?? true) {
            return 'الرجاء إدخال قيمة';
          }
          if (double.tryParse(value!) == null && !readOnly) {
            return 'الرجاء إدخال رقم صحيح';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildSaveButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _saveInbody,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.save),
            SizedBox(width: 8),
            Text(
              'حفظ بيانات الجسم',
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

  void _saveInbody() {
    if (_formKey.currentState?.validate() ?? false) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ تم حفظ بيانات الجسم بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }
}