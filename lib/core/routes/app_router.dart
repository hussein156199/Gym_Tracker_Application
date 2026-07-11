import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/workout/presentation/screens/workout_screen.dart';
import '../../features/history/presentation/screens/history_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/workout/presentation/screens/workout_session_screen.dart';
import '../../features/workout/presentation/screens/workout_list_screen.dart';
import '../../features/inbody/presentation/screens/inbody_screen.dart';
import '../../features/workout/presentation/screens/workout_home_screen.dart';
import '../../features/workout/presentation/screens/workout_plan_screen.dart';
import '../../features/calories/presentation/screens/calories_screen.dart';
import '../../models/exercise_model.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
final GoRouter appRouter = GoRouter(
   initialLocation: '/splash',
  routes: [
     GoRoute(
      path: '/splash',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/inbody',
      name: 'inbody',
      builder: (context, state) => const InbodyScreen(),
    ),
    GoRoute(
      path: '/workout',
      name: 'workout',
      builder: (context, state) => const WorkoutScreen(),
    ),
    GoRoute(
      path: '/workout-home',
      name: 'workout-home',
      builder: (context, state) => const WorkoutHomeScreen(),
    ),
    GoRoute(
      path: '/workout-plan',
      name: 'workout-plan',
      builder: (context, state) => const WorkoutPlanScreen(),
    ),
    GoRoute(
      path: '/workout-session',
      name: 'workout-session',
      builder: (context, state) {
        // استخراج المعاملات من state
        final exercises = state.extra as List<Exercise>? ?? [];
        // استخدام uri.queryParameters بدلاً من queryParams
        final dayName = state.uri.queryParameters['dayName'] ?? 'تمرين';
        return WorkoutSessionScreen(
          exercises: exercises,
          dayName: dayName,
        );
      },
    ),
    GoRoute(
      path: '/calories',
      name: 'calories',
      builder: (context, state) => const CaloriesScreen(),
    ),
    GoRoute(
      path: '/history',
      name: 'history',
      builder: (context, state) => const HistoryScreen(),
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);