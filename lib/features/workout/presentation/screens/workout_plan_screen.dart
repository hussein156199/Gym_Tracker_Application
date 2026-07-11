import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/exercise_model.dart';
import '../../../../models/day_plan_model.dart';
import '../../../../models/workout_plan_model.dart';
import 'workout_session_screen.dart';
import '../../../../core/database/database_helper.dart';
class WorkoutPlanScreen extends ConsumerStatefulWidget {
  const WorkoutPlanScreen({super.key});

  @override
  ConsumerState<WorkoutPlanScreen> createState() => _WorkoutPlanScreenState();
}

class _WorkoutPlanScreenState extends ConsumerState<WorkoutPlanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _planNameController = TextEditingController();
  final _notesController = TextEditingController();
  
  List<DayPlan> _days = [];
  int _selectedDayIndex = -1;
  int _selectedExerciseIndex = -1;

  final List<String> _dayNames = AppConstants.dayNames;

  @override
  void initState() {
    super.initState();
    _initDays();
  }

  void _initDays() {
    _days = List.generate(7, (index) => DayPlan(
      dayIndex: index,
      dayName: _dayNames[index],
      isRestDay: index >= 5,
      exercises: [],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إنشاء خطة تمرين'),
        actions: [
          TextButton(
            onPressed: _savePlan,
            child: const Text(
              'حفظ',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextFormField(
                controller: _planNameController,
                decoration: const InputDecoration(
                  labelText: 'اسم الخطة',
                  hintText: 'مثال: خطة تضخيم العضلات',
                  prefixIcon: Icon(Icons.edit),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'الرجاء إدخال اسم الخطة';
                  }
                  return null;
                },
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'أيام الأسبوع',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'اضغط على اليوم للتعديل',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _days.length,
                      itemBuilder: (context, index) {
                        final day = _days[index];
                        return _buildDayItem(context, index, day);
                      },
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

  Widget _buildDayItem(BuildContext context, int index, DayPlan day) {
    final isSelected = _selectedDayIndex == index;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: isSelected ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppColors.primary : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            if (_selectedDayIndex == index) {
              _selectedDayIndex = -1;
            } else {
              _selectedDayIndex = index;
            }
            _selectedExerciseIndex = -1;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: day.isRestDay 
                          ? Colors.purple.withOpacity(0.1) 
                          : AppColors.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      day.isRestDay ? Icons.bedtime : Icons.fitness_center,
                      color: day.isRestDay ? Colors.purple : AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          day.dayName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          day.isRestDay 
                              ? 'يوم راحة 🧘' 
                              : '${day.exercises.length} تمارين',
                          style: TextStyle(
                            fontSize: 12,
                            color: day.isRestDay ? Colors.purple : AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: !day.isRestDay,
                    onChanged: (value) {
                      setState(() {
                        day.isRestDay = !value;
                        if (day.isRestDay) {
                          day.exercises = [];
                        }
                      });
                    },
                  ),
                ],
              ),
              if (isSelected && !day.isRestDay) ...[
                const Divider(),
                _buildDayDetails(context, day),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDayDetails(BuildContext context, DayPlan day) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'التمارين (${day.exercises.length})',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddExerciseDialog(context, day),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('إضافة تمرين'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (day.exercises.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text(
                'لا توجد تمارين، اضغط على "إضافة تمرين"',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: day.exercises.length,
            itemBuilder: (context, index) {
              return _buildExerciseItem(context, day, index);
            },
          ),
        const SizedBox(height: 8),
        if (day.exercises.isNotEmpty)
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _startFullWorkout(day),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('بدء الخطة كاملة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showExerciseSelectionDialog(day),
                  icon: const Icon(Icons.fitness_center),
                  label: const Text('تمرين منفرد'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildExerciseItem(BuildContext context, DayPlan day, int index) {
    final exercise = day.exercises[index];
    final isSelected = _selectedExerciseIndex == index;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isSelected ? AppColors.lightPrimary : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isSelected ? AppColors.primary : Colors.grey.shade200,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            if (_selectedExerciseIndex == index) {
              _selectedExerciseIndex = -1;
            } else {
              _selectedExerciseIndex = index;
            }
          });
        },
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        if (exercise.setWeights.isNotEmpty && exercise.setReps.isNotEmpty) ...[
                          Text(
                            '${exercise.sets} مجموعات',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 4,
                            runSpacing: 2,
                            children: exercise.setWeights.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final weight = entry.value;
                              final reps = idx < exercise.setReps.length ? exercise.setReps[idx] : 0;
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: Colors.blue.shade200),
                                ),
                                child: Text(
                                  'مج${idx + 1}: ${reps}×${weight.toStringAsFixed(1)}كجم',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.blue.shade700,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                        const SizedBox(height: 2),
                        Text(
                          'راحة ${exercise.restTime}ث • ${exercise.equipment ?? ''}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline,
                      color: Colors.red.shade400,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        day.exercises.removeAt(index);
                        if (_selectedExerciseIndex == index) {
                          _selectedExerciseIndex = -1;
                        }
                      });
                    },
                  ),
                ],
              ),
              if (isSelected) ...[
                const Divider(),
                _buildExerciseDetails(context, exercise, day, index),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseDetails(
    BuildContext context,
    Exercise exercise,
    DayPlan day,
    int index,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _buildDetailChip('${exercise.sets} مجموعات', Colors.blue),
            _buildDetailChip('راحة ${exercise.restTime}ث', Colors.purple),
          ],
        ),
        const SizedBox(height: 4),
        if (exercise.setWeights.isNotEmpty && exercise.setReps.isNotEmpty) ...[
          Wrap(
            spacing: 4,
            children: exercise.setWeights.asMap().entries.map((entry) {
              final idx = entry.key;
              final weight = entry.value;
              final reps = idx < exercise.setReps.length ? exercise.setReps[idx] : 0;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Text(
                  'مج${idx + 1}: ${reps}×${weight.toStringAsFixed(1)}كجم',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.blue.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _showEditExerciseDialog(context, day, index),
            icon: const Icon(Icons.edit, size: 16),
            label: const Text('تعديل التمرين'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  void _showAddExerciseDialog(BuildContext context, DayPlan day) {
    final nameController = TextEditingController();
    final setsController = TextEditingController(text: '4');
    final restController = TextEditingController(text: '60');
    final notesController = TextEditingController();
    final equipmentController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    
    List<TextEditingController> setWeightControllers = [];
    List<TextEditingController> setRepsControllers = [];

    void updateSetFields(int count) {
      while (setWeightControllers.length < count) {
        setWeightControllers.add(TextEditingController(text: ''));
        setRepsControllers.add(TextEditingController(text: ''));
      }
      while (setWeightControllers.length > count) {
        setWeightControllers.removeLast();
        setRepsControllers.removeLast();
      }
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final sets = int.tryParse(setsController.text) ?? 4;
          updateSetFields(sets);

          return AlertDialog(
            title: const Text('إضافة تمرين جديد'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'اسم التمرين *',
                        hintText: 'مثال: بنش برس',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'الرجاء إدخال اسم التمرين';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: equipmentController,
                      decoration: const InputDecoration(
                        labelText: 'الجهاز/المعدة',
                        hintText: 'مثال: بار عالي',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: setsController,
                            decoration: const InputDecoration(
                              labelText: 'عدد المجموعات *',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: (value) {
                              setDialogState(() {});
                            },
                            validator: (value) {
                              if (value?.isEmpty ?? true) return 'مطلوب';
                              if (int.tryParse(value!) == null) return 'رقم';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: restController,
                            decoration: const InputDecoration(
                              labelText: 'راحة (ث) *',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value?.isEmpty ?? true) return 'مطلوب';
                              if (int.tryParse(value!) == null) return 'رقم';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const Text(
                      'تفاصيل كل مجموعة',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(setWeightControllers.length, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: setRepsControllers[index],
                                  decoration: const InputDecoration(
                                    labelText: 'عدات',
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value?.isEmpty ?? true) return 'مطلوب';
                                    if (int.tryParse(value!) == null) return 'رقم';
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: setWeightControllers[index],
                                  decoration: const InputDecoration(
                                    labelText: 'وزن (كجم)',
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value?.isEmpty ?? true) return 'مطلوب';
                                    if (double.tryParse(value!) == null) return 'رقم';
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: notesController,
                      decoration: const InputDecoration(
                        labelText: 'ملاحظات',
                        hintText: 'أي ملاحظات إضافية...',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState?.validate() ?? false) {
                    final setWeights = setWeightControllers
                        .map((c) => double.tryParse(c.text) ?? 0.0)
                        .toList();
                    final setReps = setRepsControllers
                        .map((c) => int.tryParse(c.text) ?? 0)
                        .toList();
                    
                    final exercise = Exercise(
                      id: const Uuid().v4(),
                      name: nameController.text,
                      sets: int.parse(setsController.text),
                      reps: 0,
                      setReps: setReps,
                      setWeights: setWeights,
                      restTime: int.parse(restController.text),
                      notes: notesController.text.isNotEmpty ? notesController.text : null,
                      equipment: equipmentController.text.isNotEmpty ? equipmentController.text : null,
                    );
                    setState(() {
                      day.exercises.add(exercise);
                    });
                    Navigator.pop(context);
                  }
                },
                child: const Text('إضافة'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditExerciseDialog(BuildContext context, DayPlan day, int index) {
    final exercise = day.exercises[index];
    final nameController = TextEditingController(text: exercise.name);
    final setsController = TextEditingController(text: exercise.sets.toString());
    final restController = TextEditingController(text: exercise.restTime.toString());
    final notesController = TextEditingController(text: exercise.notes ?? '');
    final equipmentController = TextEditingController(text: exercise.equipment ?? '');
    final formKey = GlobalKey<FormState>();
    
    List<TextEditingController> setWeightControllers = [];
    List<TextEditingController> setRepsControllers = [];

    void initSetFields() {
      setWeightControllers.clear();
      setRepsControllers.clear();
      for (int i = 0; i < exercise.sets; i++) {
        final weight = i < exercise.setWeights.length 
            ? exercise.setWeights[i].toString() 
            : '';
        final reps = i < exercise.setReps.length 
            ? exercise.setReps[i].toString() 
            : '';
        setWeightControllers.add(TextEditingController(text: weight));
        setRepsControllers.add(TextEditingController(text: reps));
      }
    }
    initSetFields();

    void updateSetFields(int count) {
      while (setWeightControllers.length < count) {
        setWeightControllers.add(TextEditingController(text: ''));
        setRepsControllers.add(TextEditingController(text: ''));
      }
      while (setWeightControllers.length > count) {
        setWeightControllers.removeLast();
        setRepsControllers.removeLast();
      }
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final sets = int.tryParse(setsController.text) ?? exercise.sets;
          updateSetFields(sets);

          return AlertDialog(
            title: const Text('تعديل التمرين'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'اسم التمرين *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'الرجاء إدخال اسم التمرين';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: equipmentController,
                      decoration: const InputDecoration(
                        labelText: 'الجهاز/المعدة',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: setsController,
                            decoration: const InputDecoration(
                              labelText: 'عدد المجموعات *',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: (value) {
                              setDialogState(() {});
                            },
                            validator: (value) {
                              if (value?.isEmpty ?? true) return 'مطلوب';
                              if (int.tryParse(value!) == null) return 'رقم';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: restController,
                            decoration: const InputDecoration(
                              labelText: 'راحة (ث) *',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value?.isEmpty ?? true) return 'مطلوب';
                              if (int.tryParse(value!) == null) return 'رقم';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const Text(
                      'تفاصيل كل مجموعة',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(setWeightControllers.length, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: setRepsControllers[index],
                                  decoration: const InputDecoration(
                                    labelText: 'عدات',
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value?.isEmpty ?? true) return 'مطلوب';
                                    if (int.tryParse(value!) == null) return 'رقم';
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: setWeightControllers[index],
                                  decoration: const InputDecoration(
                                    labelText: 'وزن (كجم)',
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value?.isEmpty ?? true) return 'مطلوب';
                                    if (double.tryParse(value!) == null) return 'رقم';
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: notesController,
                      decoration: const InputDecoration(
                        labelText: 'ملاحظات',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState?.validate() ?? false) {
                    final setWeights = setWeightControllers
                        .map((c) => double.tryParse(c.text) ?? 0.0)
                        .toList();
                    final setReps = setRepsControllers
                        .map((c) => int.tryParse(c.text) ?? 0)
                        .toList();
                    
                    final updatedExercise = exercise.copyWith(
                      name: nameController.text,
                      sets: int.parse(setsController.text),
                      reps: 0,
                      setReps: setReps,
                      setWeights: setWeights,
                      restTime: int.parse(restController.text),
                      notes: notesController.text.isNotEmpty ? notesController.text : null,
                      equipment: equipmentController.text.isNotEmpty ? equipmentController.text : null,
                    );
                    setState(() {
                      day.exercises[index] = updatedExercise;
                    });
                    Navigator.pop(context);
                  }
                },
                child: const Text('حفظ'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _startFullWorkout(DayPlan day) {
    if (day.exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا توجد تمارين في هذا اليوم'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WorkoutSessionScreen(
          exercises: day.exercises,
          dayName: day.dayName,
        ),
      ),
    );
  }

  void _showExerciseSelectionDialog(DayPlan day) {
    if (day.exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا توجد تمارين'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختر التمرين'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: day.exercises.length,
            itemBuilder: (context, index) {
              final exercise = day.exercises[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ),
                title: Text(exercise.name),
                subtitle: Text(
                  '${exercise.sets} مجموعات',
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WorkoutSessionScreen(
                        exercises: [exercise],
                        dayName: '${day.dayName} - ${exercise.name}',
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
        ],
      ),
    );
  }

 void _savePlan() async {
  if (_formKey.currentState?.validate() ?? false) {
    try {
      final planId = const Uuid().v4();
      final db = DatabaseHelper();
      
      // حفظ الخطة
      final planMap = {
        'id': planId,
        'name': _planNameController.text,
        'notes': _notesController.text.isNotEmpty ? _notesController.text : null,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      };
      await db.insertWorkoutPlan(planMap);
      
      // حفظ أيام الخطة
      for (var day in _days) {
        final dayMap = {
          'planId': planId,
          'dayIndex': day.dayIndex,
          'dayName': day.dayName,
          'isRestDay': day.isRestDay ? 1 : 0,
        };
        final dayId = await db.insertPlanDay(dayMap);
        
        // حفظ تمارين اليوم
        for (var exercise in day.exercises) {
          // تحويل قوائم الأوزان والعدات إلى String
          final setWeightsString = exercise.setWeights.join(',');
          final setRepsString = exercise.setReps.join(',');
          
          // حساب الوزن الافتراضي (أول وزن أو 0)
          final defaultWeight = exercise.setWeights.isNotEmpty 
              ? exercise.setWeights[0] 
              : 0.0;
          
          final exerciseMap = {
            'dayId': dayId,
            'exerciseId': exercise.id,
            'name': exercise.name,
            'sets': exercise.sets,
            'reps': exercise.reps,
            'weight': defaultWeight,
            'setReps': setRepsString,
            'setWeights': setWeightsString,
            'restTime': exercise.restTime,
            'notes': exercise.notes,
            'equipment': exercise.equipment,
          };
          await db.insertPlanExercise(exerciseMap);
        }
      }
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم حفظ الخطة بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطأ في الحفظ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
}