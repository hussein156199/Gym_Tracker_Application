import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';
import '../../../../models/exercise_model.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/database/database_helper.dart';

class WorkoutSessionScreen extends ConsumerStatefulWidget {
  final List<Exercise> exercises;
  final String dayName;

  const WorkoutSessionScreen({
    super.key,
    required this.exercises,
    required this.dayName,
  });

  @override
  ConsumerState<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  int currentExerciseIndex = 0;
  int currentSetIndex = 0;
  bool isResting = false;
  bool isWorkoutComplete = false;
  bool isExerciseComplete = false;
  bool isPaused = false;
  
  Timer? _workoutTimer;
  Timer? _restTimer;
  int workoutSeconds = 0;
  int exerciseSeconds = 0;
  int remainingRestSeconds = 0;
  
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  int totalSets = 0;
  int completedSets = 0;
  List<Map<String, dynamic>> _completedSets = [];

  @override
  void initState() {
    super.initState();
    totalSets = widget.exercises.fold(0, (sum, e) => sum + e.sets);
    _startWorkoutTimer();
  }

  @override
  void dispose() {
    _workoutTimer?.cancel();
    _restTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _startWorkoutTimer() {
    _workoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!isPaused && !isResting) {
        setState(() {
          workoutSeconds++;
          exerciseSeconds++;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isWorkoutComplete) {
      return _buildWorkoutComplete(context);
    }

    if (isExerciseComplete) {
      return _buildExerciseComplete(context);
    }

    final currentExercise = widget.exercises[currentExerciseIndex];
    final totalExercises = widget.exercises.length;
    completedSets = widget.exercises
        .take(currentExerciseIndex)
        .fold(0, (sum, e) => sum + e.sets) +
        currentSetIndex;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.dayName} - جلسة التمرين'),
        actions: [
          IconButton(
            icon: Icon(isPaused ? Icons.play_arrow : Icons.pause),
            onPressed: _togglePause,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildProgressBar(context),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildExerciseDisplay(context, currentExercise),
                      const SizedBox(height: 16),
                      _buildExerciseDetailsImproved(context, currentExercise),
                      const SizedBox(height: 16),
                      _buildTimerDisplay(context),
                      const SizedBox(height: 16),
                      _buildActionButtons(context, currentExercise),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context) {
    final double progress = totalSets > 0 ? completedSets / totalSets : 0.0;
    
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'المجموعات: $completedSets / $totalSets',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                'تمرين ${currentExerciseIndex + 1}/${widget.exercises.length}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseDisplay(BuildContext context, Exercise exercise) {
    final currentWeight = exercise.getSetWeight(currentSetIndex);
    final currentReps = exercise.getSetReps(currentSetIndex);
    
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.lightPrimary,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.fitness_center,
            size: 40,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          exercise.name,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        if (!isResting) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.repeat,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'المجموعة ${currentSetIndex + 1} / ${exercise.sets}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(
                  Icons.fitness_center,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  '$currentReps عدات',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '• ${currentWeight.toStringAsFixed(1)} كجم',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildExerciseDetailsImproved(BuildContext context, Exercise exercise) {
    if (isResting) {
      return const SizedBox.shrink();
    }

    final hasDetails = exercise.notes != null || 
                       exercise.equipment != null || 
                       exercise.setWeights.isNotEmpty;

    if (!hasDetails) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.grey.shade50,
            Colors.grey.shade100.withOpacity(0.5),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'تفاصيل التمرين',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.grey700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          if (exercise.equipment != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.info.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.settings,
                      size: 20,
                      color: AppColors.info,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الجهاز/المعدة',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          exercise.equipment!,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.grey800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          
          if (exercise.notes != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.note,
                      size: 20,
                      color: Colors.orange.shade700,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ملاحظات',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          exercise.notes!,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.grey800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          
          if (exercise.setWeights.isNotEmpty && exercise.setReps.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.purple.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.fitness_center,
                          size: 20,
                          color: Colors.purple.shade700,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'أوزان وعدات المجموعات',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.grey700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: exercise.setWeights.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final weight = entry.value;
                      final reps = idx < exercise.setReps.length ? exercise.setReps[idx] : 0;
                      final isCurrentSet = idx == currentSetIndex;
                      final isCompleted = idx < currentSetIndex;
                      
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isCurrentSet 
                              ? AppColors.primary.withOpacity(0.15)
                              : isCompleted
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isCurrentSet 
                                ? AppColors.primary 
                                : isCompleted
                                    ? Colors.green
                                    : Colors.grey.shade200,
                            width: isCurrentSet ? 2 : 1,
                          ),
                          boxShadow: isCurrentSet ? [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ] : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: isCurrentSet 
                                    ? AppColors.primary 
                                    : isCompleted
                                        ? Colors.green
                                        : Colors.grey.shade300,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${idx + 1}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: (isCurrentSet || isCompleted) 
                                        ? Colors.white 
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$reps عدات',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: isCurrentSet 
                                        ? AppColors.primary 
                                        : isCompleted
                                            ? Colors.green
                                            : Colors.grey.shade600,
                                  ),
                                ),
                                Text(
                                  '${weight.toStringAsFixed(1)} كجم',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isCurrentSet 
                                        ? AppColors.primary.withOpacity(0.7)
                                        : isCompleted
                                            ? Colors.green.withOpacity(0.7)
                                            : Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                            if (isCompleted) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.check_circle,
                                size: 16,
                                color: Colors.green,
                              ),
                            ],
                            if (isCurrentSet) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward,
                                size: 16,
                                color: AppColors.primary,
                              ),
                            ],
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimerDisplay(BuildContext context) {
    final minutes = (workoutSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (workoutSeconds % 60).toString().padLeft(2, '0');

    if (isResting) {
      final restMin = (remainingRestSeconds ~/ 60).toString().padLeft(2, '0');
      final restSec = (remainingRestSeconds % 60).toString().padLeft(2, '0');
      
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.orange.shade200, width: 2),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.timer, color: Colors.orange.shade700),
                    const SizedBox(width: 8),
                    Text(
                      '⏰ وقت الراحة',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.orange.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '$restMin:$restSec',
                  style: const TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'استعد للمجموعة القادمة 💪',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.timer, color: AppColors.primary),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'مدة التمرين',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Text(
                    '$minutes:$seconds',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (isPaused) ...[
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Text(
              '⏸️ متوقف',
              style: TextStyle(
                color: Colors.red.shade700,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, Exercise exercise) {
    if (isResting) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _skipRest,
              icon: const Icon(Icons.skip_next),
              label: const Text('تخطي الراحة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (isPaused) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _togglePause,
              icon: const Icon(Icons.play_arrow),
              label: const Text('استئناف التمرين'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _completeSet,
                icon: const Icon(Icons.check_circle),
                label: const Text('✅ اكتملت المجموعة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _skipSet,
                icon: const Icon(Icons.skip_next),
                label: const Text('تخطي'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _previousExercise,
                icon: const Icon(Icons.arrow_back),
                label: const Text('السابق'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _togglePause() {
    setState(() {
      isPaused = !isPaused;
    });
  }

  void _completeSet() async {
    final currentExercise = widget.exercises[currentExerciseIndex];
    final currentWeight = currentExercise.getSetWeight(currentSetIndex);
    final currentReps = currentExercise.getSetReps(currentSetIndex);
    
    _completedSets.add({
      'setNumber': currentSetIndex + 1,
      'reps': currentReps,
      'weight': currentWeight,
    });

    await _playSoundAndVibrate();

    setState(() {
      currentSetIndex++;
    });

    if (currentSetIndex >= currentExercise.sets) {
      _showExerciseComplete();
    } else {
      _startRest(currentExercise.restTime);
    }
  }

  void _showExerciseComplete() {
    setState(() {
      isExerciseComplete = true;
      _workoutTimer?.cancel();
    });
  }

 Widget _buildExerciseComplete(BuildContext context) {
  final currentExercise = widget.exercises[currentExerciseIndex];
  final exerciseMinutes = (exerciseSeconds ~/ 60).toString().padLeft(2, '0');
  final exerciseSecs = (exerciseSeconds % 60).toString().padLeft(2, '0');
  final totalExercises = widget.exercises.length;
  final isLastExercise = currentExerciseIndex == totalExercises - 1;
  final nextExerciseName = isLastExercise ? null : widget.exercises[currentExerciseIndex + 1].name;
  final completedSetsCount = _completedSets.length;
  final totalSetsCount = currentExercise.sets;

  return Scaffold(
    appBar: AppBar(
      title: const Text('🎉 اكتمل التمرين'),
      automaticallyImplyLeading: false,
    ),
    body: SingleChildScrollView(  // ✅ إضافة SingleChildScrollView
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // أيقونة النجاح
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green.shade400, Colors.green.shade700],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              Icons.check_circle,
              size: 50,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          
          // عنوان
          Text(
            '✅ اكتمل التمرين!',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.green.shade700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            currentExercise.name,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.grey800,
            ),
          ),
          const SizedBox(height: 12),
          
          // إحصائيات سريعة
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildQuickStatSmall(
                context,
                icon: Icons.timer,
                value: '$exerciseMinutes:$exerciseSecs',
                label: 'الوقت',
                color: AppColors.primary,
              ),
              const SizedBox(width: 16),
              _buildQuickStatSmall(
                context,
                icon: Icons.repeat,
                value: '$completedSetsCount/$totalSetsCount',
                label: 'مجموعات',
                color: Colors.orange,
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // تفاصيل المجموعات
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.list_alt,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'تفاصيل المجموعات',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.grey700,
                        ),
                      ),
                    ],
                  ),
                  const Divider(),
                  // استخدام Wrap بدلاً من Column لتوفير المساحة
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _completedSets.map((set) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.primary.withOpacity(0.1)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'مج${set['setNumber']}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${set['reps']} عدات',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${set['weight']?.toStringAsFixed(1) ?? '0'} كجم',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // الأزرار
          if (!isLastExercise) ...[
            // زر التمرين التالي
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    currentExerciseIndex++;
                    currentSetIndex = 0;
                    isExerciseComplete = false;
                    _completedSets.clear();
                    exerciseSeconds = 0;
                    
                    _workoutTimer = Timer.periodic(
                      const Duration(seconds: 1), 
                      (timer) {
                        if (!isPaused && !isResting) {
                          setState(() {
                            workoutSeconds++;
                            exerciseSeconds++;
                          });
                        }
                      }
                    );
                  });
                },
                icon: const Icon(Icons.arrow_forward),
                label: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'التمرين التالي',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                    Text(
                      nextExerciseName ?? '',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          
          // أزرار ثانوية
          Row(
            children: [
              if (!isLastExercise) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        isExerciseComplete = false;
                        _completedSets.clear();
                        exerciseSeconds = 0;
                        _workoutTimer = Timer.periodic(
                          const Duration(seconds: 1), 
                          (timer) {
                            if (!isPaused && !isResting) {
                              setState(() {
                                workoutSeconds++;
                                exerciseSeconds++;
                              });
                            }
                          }
                        );
                      });
                    },
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('إعادة'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                flex: isLastExercise ? 2 : 1,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (isLastExercise) {
                      // إنهاء الجلسة
                      _finishWorkout();
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  icon: Icon(
                    isLastExercise ? Icons.flag : Icons.home,
                    size: 20,
                    color: Colors.white,
                  ),
                  label: Text(
                    isLastExercise ? 'إنهاء الجلسة 🏆' : 'الرئيسية',
                    style: TextStyle(
                      fontSize: isLastExercise ? 15 : 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isLastExercise ? Colors.green : Colors.grey.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

// دالة مساعدة لعرض إحصائية صغيرة
Widget _buildQuickStatSmall(
  BuildContext context, {
  required IconData icon,
  required String value,
  required String label,
  required Color color,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: color.withOpacity(0.08),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: color.withOpacity(0.15)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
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
        ),
      ],
    ),
  );
  }

  Widget _buildQuickStat(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                  fontSize: 10,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _startRest(int seconds) {
    setState(() {
      isResting = true;
      remainingRestSeconds = seconds;
    });

    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        remainingRestSeconds--;
        if (remainingRestSeconds <= 0) {
          _restTimer?.cancel();
          isResting = false;
          _playSoundAndVibrate();
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.timer, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '⏰ وقت الراحة انتهى!',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'استعد للمجموعة القادمة',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.orange,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('ابدأ 💪'),
                  ),
                ],
              ),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 10),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      });
    });
  }

  void _skipRest() {
    _restTimer?.cancel();
    setState(() {
      isResting = false;
      remainingRestSeconds = 0;
    });
  }

  void _skipSet() {
    final currentExercise = widget.exercises[currentExerciseIndex];
    setState(() {
      currentSetIndex++;
      if (currentSetIndex >= currentExercise.sets) {
        _showExerciseComplete();
      }
    });
  }

  void _previousExercise() {
    if (currentExerciseIndex > 0) {
      setState(() {
        currentExerciseIndex--;
        currentSetIndex = 0;
        isResting = false;
        isExerciseComplete = false;
        _completedSets.clear();
        exerciseSeconds = 0;
        _restTimer?.cancel();
      });
    }
  }

  // ============= حفظ الجلسة في قاعدة البيانات =============

  Future<void> _saveSessionToDatabase() async {
    try {
      final db = DatabaseHelper();
      final sessionId = DateTime.now().millisecondsSinceEpoch.toString();
      
      // حساب الإحصائيات
      final totalExercises = widget.exercises.length;
      final int totalSets = widget.exercises.fold<int>(0, (sum, e) => sum + e.sets);
      
      // حساب الوزن الكلي من setWeights
      double totalWeight = 0.0;
      for (var exercise in widget.exercises) {
        for (int i = 0; i < exercise.sets; i++) {
          totalWeight += exercise.getSetWeight(i);
        }
      }
      
      // حفظ الجلسة
      final Map<String, dynamic> sessionMap = {
        'sessionId': sessionId,
        'workoutName': widget.dayName,
        'dayName': widget.dayName,
        'date': DateTime.now().toIso8601String(),
        'totalDuration': workoutSeconds,
        'totalExercises': totalExercises,
        'totalSets': totalSets,
        'totalWeight': totalWeight,
      };
      final int sessionDbId = await db.insertWorkoutSession(sessionMap);
      
      // حفظ التمارين والمجموعات
      for (int i = 0; i < widget.exercises.length; i++) {
        final Exercise exercise = widget.exercises[i];
        
        // حساب متوسط الوزن للتمرين
        double avgWeight = 0.0;
        if (exercise.setWeights.isNotEmpty) {
          avgWeight = exercise.setWeights.reduce((a, b) => a + b) / exercise.setWeights.length;
        }
        
        final Map<String, dynamic> exerciseMap = {
          'sessionId': sessionDbId,
          'exerciseName': exercise.name,
          'sets': exercise.sets,
          'reps': exercise.reps,
          'weight': avgWeight,
          'restTime': exercise.restTime,
          'notes': exercise.notes,
          'equipment': exercise.equipment,
          'orderIndex': i,
        };
        final int exerciseDbId = await db.insertSessionExercise(exerciseMap);
        
        // حفظ المجموعات
        for (int j = 0; j < _completedSets.length; j++) {
          final Map<String, dynamic> setRecord = _completedSets[j];
          final Map<String, dynamic> setMap = {
            'exerciseId': exerciseDbId,
            'setNumber': setRecord['setNumber'] ?? j + 1,
            'reps': setRecord['reps'] ?? exercise.reps,
            'weight': setRecord['weight'] ?? exercise.getSetWeight(j),
            'completedAt': DateTime.now().toIso8601String(),
          };
          await db.insertSessionSet(setMap);
        }
      }
      
      print('✅ تم حفظ الجلسة بنجاح');
    } catch (e) {
      print('❌ خطأ في حفظ الجلسة: $e');
    }
  }

  // ============= إنهاء التمرين وحفظه =============

  void _finishWorkout() {
    _workoutTimer?.cancel();
    _restTimer?.cancel();
    
    // حفظ الجلسة في قاعدة البيانات
    _saveSessionToDatabase();
    
    setState(() {
      isWorkoutComplete = true;
    });
  }

  Future<void> _playSoundAndVibrate() async {
    try {
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 500);
      }
      await _audioPlayer.play(AssetSource('sounds/notification.mp3'));
    } catch (e) {
      // تجاهل الأخطاء
    }
  }

  Widget _buildWorkoutComplete(BuildContext context) {
    final minutes = (workoutSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (workoutSeconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        title: const Text('🎉 اكتملت الجلسة'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.emoji_events,
                  size: 80,
                  color: Colors.green.shade700,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '🎉 مبروك!',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'لقد أكملت جلسة ${widget.dayName} بنجاح',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(context, 'المدة', '$minutes:$seconds', Icons.timer),
                      _buildStatItem(context, 'التمارين', '${widget.exercises.length}', Icons.fitness_center),
                      _buildStatItem(context, 'المجموعات', '$totalSets', Icons.repeat),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.home),
                      label: const Text('الرئيسية'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          isWorkoutComplete = false;
                          currentExerciseIndex = 0;
                          currentSetIndex = 0;
                          workoutSeconds = 0;
                          exerciseSeconds = 0;
                          _completedSets.clear();
                        });
                        _startWorkoutTimer();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('تكرار الجلسة'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}