import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../models/workout_session_history_model.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  List<WorkoutSessionHistory> _sessions = [];
  bool _isLoading = true;
  String _filterType = 'الكل';
  
  // إحصائيات حقيقية
  int _totalWorkouts = 0;
  int _totalDuration = 0;
  int _totalSets = 0;
  double _totalWeight = 0;
  int _streakDays = 0;
  int _workoutsThisMonth = 0;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final db = DatabaseHelper();
      
      _totalWorkouts = await db.getTotalWorkouts();
      _totalDuration = await db.getTotalWorkoutDuration();
      _totalSets = await db.getTotalSets();
      _totalWeight = await db.getTotalWeight();
      _streakDays = await db.getStreakDays();
      _workoutsThisMonth = await db.getWorkoutsCountThisMonth();
      
      final sessionsData = await db.getAllWorkoutSessions();
      List<WorkoutSessionHistory> sessions = [];
      
      for (var sessionData in sessionsData) {
        final sessionId = sessionData['id'] as int;
        final exercisesData = await db.getSessionExercises(sessionId);
        List<ExerciseHistory> exercises = [];
        
        for (var exerciseData in exercisesData) {
          final exerciseId = exerciseData['id'] as int;
          final setsData = await db.getExerciseSets(exerciseId);
          
          List<SetHistory> sets = setsData.map((set) {
            return SetHistory(
              setNumber: set['setNumber'] as int,
              reps: set['reps'] as int,
              weight: set['weight'] as double,
              completedAt: set['completedAt'] != null 
                  ? DateTime.parse(set['completedAt'] as String)
                  : DateTime.now(),
            );
          }).toList();
          
          exercises.add(ExerciseHistory(
            name: exerciseData['exerciseName'] as String,
            sets: exerciseData['sets'] as int,
            reps: exerciseData['reps'] as int,
            weight: exerciseData['weight'] as double,
            restTime: exerciseData['restTime'] as int,
            notes: exerciseData['notes'] as String?,
            equipment: exerciseData['equipment'] as String?,
            setRecords: sets,
          ));
        }
        
        sessions.add(WorkoutSessionHistory(
          id: sessionData['sessionId'] as String,
          workoutName: sessionData['workoutName'] as String,
          dayName: sessionData['dayName'] as String,
          date: DateTime.parse(sessionData['date'] as String),
          totalDuration: sessionData['totalDuration'] as int,
          totalExercises: sessionData['totalExercises'] as int,
          totalSets: sessionData['totalSets'] as int,
          totalWeight: sessionData['totalWeight'] as double,
          exercises: exercises,
        ));
      }
      
      setState(() {
        _sessions = sessions;
        _isLoading = false;
      });
      
    } catch (e) {
      print('❌ خطأ في تحميل التاريخ: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<WorkoutSessionHistory> _getFilteredSessions() {
    final now = DateTime.now();
    return _sessions.where((session) {
      switch (_filterType) {
        case 'هذا الأسبوع':
          final startOfWeek = now.subtract(Duration(days: now.weekday));
          return session.date.isAfter(startOfWeek);
        case 'هذا الشهر':
          final startOfMonth = DateTime(now.year, now.month, 1);
          return session.date.isAfter(startOfMonth);
        default:
          return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredSessions = _getFilteredSessions();

    return Scaffold(
      appBar: AppBar(
        title: const Text('التاريخ'),
        actions: [
          DropdownButton<String>(
            value: _filterType,
            items: const [
              DropdownMenuItem(value: 'الكل', child: Text('الكل')),
              DropdownMenuItem(value: 'هذا الأسبوع', child: Text('هذا الأسبوع')),
              DropdownMenuItem(value: 'هذا الشهر', child: Text('هذا الشهر')),
            ],
            onChanged: (value) {
              setState(() {
                _filterType = value!;
              });
            },
            underline: const SizedBox(),
            icon: const Icon(Icons.filter_list),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadHistory,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildStatisticsCard(context),
                const SizedBox(height: 8),
                Expanded(
                  child: filteredSessions.isEmpty
                      ? _buildEmptyState(context)
                      : ListView.builder(
                          padding: const EdgeInsets.all(8),
                          itemCount: filteredSessions.length,
                          itemBuilder: (context, index) {
                            final session = filteredSessions[index];
                            return _buildSessionCard(context, session);
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatisticsCard(BuildContext context) {
    final totalMinutes = _totalDuration ~/ 60;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    final avgMinutes = _totalWorkouts > 0 ? _totalDuration ~/ _totalWorkouts : 0;

    return Card(
      margin: const EdgeInsets.all(8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withOpacity(0.1),
              AppColors.primary.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  context,
                  icon: Icons.fitness_center,
                  value: '$_totalWorkouts',
                  label: 'تمارين',
                  color: AppColors.primary,
                ),
                _buildStatItem(
                  context,
                  icon: Icons.local_fire_department,
                  value: '$_streakDays',
                  label: 'أيام متتالية',
                  color: Colors.red,
                ),
                _buildStatItem(
                  context,
                  icon: Icons.calendar_today,
                  value: '$_workoutsThisMonth',
                  label: 'هذا الشهر',
                  color: Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  context,
                  icon: Icons.timer,
                  value: hours > 0 ? '$hours ساعة $minutes د' : '$minutes د',
                  label: 'إجمالي الوقت',
                  color: AppColors.info,
                ),
                _buildStatItem(
                  context,
                  icon: Icons.repeat,
                  value: '$_totalSets',
                  label: 'مجموعات',
                  color: Colors.purple,
                ),
                _buildStatItem(
                  context,
                  icon: Icons.monitor_weight,
                  value: '${(_totalWeight / 1000).toStringAsFixed(1)} طن',
                  label: 'وزن مرفوع',
                  color: Colors.green,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 18),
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
          label,
          style: TextStyle(
            fontSize: 9,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }

  Widget _buildSessionCard(BuildContext context, WorkoutSessionHistory session) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          _showSessionDetails(context, session);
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
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.fitness_center,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.workoutName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Row(
                          children: [
                            Text(
                              session.formattedDate,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 3,
                              height: 3,
                              decoration: const BoxDecoration(
                                color: Colors.grey,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              session.dayNameArabic,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      session.formattedDuration,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildSessionStat(
                    context,
                    icon: Icons.fitness_center,
                    value: '${session.totalExercises}',
                    label: 'تمارين',
                  ),
                  _buildSessionStat(
                    context,
                    icon: Icons.repeat,
                    value: '${session.totalSets}',
                    label: 'مجموعات',
                  ),
                  _buildSessionStat(
                    context,
                    icon: Icons.monitor_weight,
                    value: '${session.totalWeight.toStringAsFixed(0)} كجم',
                    label: 'وزن',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSessionStat(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Row(
      children: [
        Icon(icon, size: 12, color: Colors.grey.shade500),
        const SizedBox(width: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(width: 2),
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

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد جلسات تمرين',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ابدأ تمرينك الأول الآن!',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.push('/workout'),
            icon: const Icon(Icons.fitness_center),
            label: const Text('بدء تمرين'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSessionDetails(BuildContext context, WorkoutSessionHistory session) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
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
                    Icon(Icons.fitness_center, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(
                      'تفاصيل الجلسة',
                      style: const TextStyle(
                        fontSize: 18,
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
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        session.workoutName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          session.formattedDuration,
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${session.dayNameArabic}، ${session.date.day}/${session.date.month}/${session.date.year}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '${session.totalExercises} تمارين • ${session.totalSets} مجموعات',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (session.exercises.isNotEmpty) ...[
              const Text(
                'التمارين',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: session.exercises.length,
                  itemBuilder: (context, index) {
                    final exercise = session.exercises[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 6),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  exercise.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  '${exercise.sets} مجموعات',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: exercise.setRecords.map((set) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: Colors.blue.shade200),
                                  ),
                                  child: Text(
                                    'مج${set.setNumber}: ${set.reps}×${set.weight.toStringAsFixed(1)}كجم',
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: Colors.blue.shade700,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}