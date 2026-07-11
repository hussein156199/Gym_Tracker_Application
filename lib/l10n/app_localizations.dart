import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppLocalizations {
  final Locale locale;
  
  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  String get appTitle => Intl.message(
        'Gym Tracker',
        name: 'appTitle',
        locale: locale.languageCode,
      );

  String get home => Intl.message(
        'Home',
        name: 'home',
        locale: locale.languageCode,
      );

  String get workout => Intl.message(
        'Workout',
        name: 'workout',
        locale: locale.languageCode,
      );

  String get nutrition => Intl.message(
        'Nutrition',
        name: 'nutrition',
        locale: locale.languageCode,
      );

  String get history => Intl.message(
        'History',
        name: 'history',
        locale: locale.languageCode,
      );

  String get settings => Intl.message(
        'Settings',
        name: 'settings',
        locale: locale.languageCode,
      );

  String get today => Intl.message(
        'Today',
        name: 'today',
        locale: locale.languageCode,
      );

  String get streak => Intl.message(
        'Streak',
        name: 'streak',
        locale: locale.languageCode,
      );

  String get calories => Intl.message(
        'Calories',
        name: 'calories',
        locale: locale.languageCode,
      );

  String get protein => Intl.message(
        'Protein',
        name: 'protein',
        locale: locale.languageCode,
      );

  String get carbs => Intl.message(
        'Carbs',
        name: 'carbs',
        locale: locale.languageCode,
      );

  String get fat => Intl.message(
        'Fat',
        name: 'fat',
        locale: locale.languageCode,
      );

  String get search => Intl.message(
        'Search',
        name: 'search',
        locale: locale.languageCode,
      );

  String get favorites => Intl.message(
        'Favorites',
        name: 'favorites',
        locale: locale.languageCode,
      );

  String get add => Intl.message(
        'Add',
        name: 'add',
        locale: locale.languageCode,
      );

  String get edit => Intl.message(
        'Edit',
        name: 'edit',
        locale: locale.languageCode,
      );

  String get delete => Intl.message(
        'Delete',
        name: 'delete',
        locale: locale.languageCode,
      );

  String get save => Intl.message(
        'Save',
        name: 'save',
        locale: locale.languageCode,
      );

  String get cancel => Intl.message(
        'Cancel',
        name: 'cancel',
        locale: locale.languageCode,
      );

  String get confirm => Intl.message(
        'Confirm',
        name: 'confirm',
        locale: locale.languageCode,
      );

  String get loading => Intl.message(
        'Loading...',
        name: 'loading',
        locale: locale.languageCode,
      );

  String get error => Intl.message(
        'Error',
        name: 'error',
        locale: locale.languageCode,
      );

  String get success => Intl.message(
        'Success',
        name: 'success',
        locale: locale.languageCode,
      );

  String get noData => Intl.message(
        'No data available',
        name: 'noData',
        locale: locale.languageCode,
      );

  String get retry => Intl.message(
        'Retry',
        name: 'retry',
        locale: locale.languageCode,
      );

  String get dailyGoal => Intl.message(
        'Daily Goal',
        name: 'dailyGoal',
        locale: locale.languageCode,
      );

  String get remaining => Intl.message(
        'Remaining',
        name: 'remaining',
        locale: locale.languageCode,
      );

  String get quickStart => Intl.message(
        'Quick Start',
        name: 'quickStart',
        locale: locale.languageCode,
      );

  String get quickAdd => Intl.message(
        'Quick Add',
        name: 'quickAdd',
        locale: locale.languageCode,
      );

  String get startWorkout => Intl.message(
        'Start Workout',
        name: 'startWorkout',
        locale: locale.languageCode,
      );

  String get finishWorkout => Intl.message(
        'Finish Workout',
        name: 'finishWorkout',
        locale: locale.languageCode,
      );

  String get pause => Intl.message(
        'Pause',
        name: 'pause',
        locale: locale.languageCode,
      );

  String get resume => Intl.message(
        'Resume',
        name: 'resume',
        locale: locale.languageCode,
      );

  String get complete => Intl.message(
        'Complete',
        name: 'complete',
        locale: locale.languageCode,
      );

  String get skip => Intl.message(
        'Skip',
        name: 'skip',
        locale: locale.languageCode,
      );

  String get next => Intl.message(
        'Next',
        name: 'next',
        locale: locale.languageCode,
      );

  String get previous => Intl.message(
        'Previous',
        name: 'previous',
        locale: locale.languageCode,
      );

  String get weight => Intl.message(
        'Weight',
        name: 'weight',
        locale: locale.languageCode,
      );

  String get reps => Intl.message(
        'Reps',
        name: 'reps',
        locale: locale.languageCode,
      );

  String get sets => Intl.message(
        'Sets',
        name: 'sets',
        locale: locale.languageCode,
      );

  String get rest => Intl.message(
        'Rest',
        name: 'rest',
        locale: locale.languageCode,
      );

  String get warmup => Intl.message(
        'Warmup',
        name: 'warmup',
        locale: locale.languageCode,
      );

  String get notes => Intl.message(
        'Notes',
        name: 'notes',
        locale: locale.languageCode,
      );

  String get meal => Intl.message(
        'Meal',
        name: 'meal',
        locale: locale.languageCode,
      );

  String get breakfast => Intl.message(
        'Breakfast',
        name: 'breakfast',
        locale: locale.languageCode,
      );

  String get lunch => Intl.message(
        'Lunch',
        name: 'lunch',
        locale: locale.languageCode,
      );

  String get dinner => Intl.message(
        'Dinner',
        name: 'dinner',
        locale: locale.languageCode,
      );

  String get snacks => Intl.message(
        'Snacks',
        name: 'snacks',
        locale: locale.languageCode,
      );

  String get iron => Intl.message(
        'Iron',
        name: 'iron',
        locale: locale.languageCode,
      );

  String get vitaminC => Intl.message(
        'Vitamin C',
        name: 'vitaminC',
        locale: locale.languageCode,
      );

  String get servingSize => Intl.message(
        'Serving Size',
        name: 'servingSize',
        locale: locale.languageCode,
      );

  String get total => Intl.message(
        'Total',
        name: 'total',
        locale: locale.languageCode,
      );

  String get goal => Intl.message(
        'Goal',
        name: 'goal',
        locale: locale.languageCode,
      );

  String get progress => Intl.message(
        'Progress',
        name: 'progress',
        locale: locale.languageCode,
      );

  String get statistics => Intl.message(
        'Statistics',
        name: 'statistics',
        locale: locale.languageCode,
      );

  String get records => Intl.message(
        'Records',
        name: 'records',
        locale: locale.languageCode,
      );

  String get export => Intl.message(
        'Export',
        name: 'export',
        locale: locale.languageCode,
      );

  String get import => Intl.message(
        'Import',
        name: 'import',
        locale: locale.languageCode,
      );

  String get reset => Intl.message(
        'Reset',
        name: 'reset',
        locale: locale.languageCode,
      );

  String get about => Intl.message(
        'About',
        name: 'about',
        locale: locale.languageCode,
      );

  String get language => Intl.message(
        'Language',
        name: 'language',
        locale: locale.languageCode,
      );

  String get theme => Intl.message(
        'Theme',
        name: 'theme',
        locale: locale.languageCode,
      );

  String get light => Intl.message(
        'Light',
        name: 'light',
        locale: locale.languageCode,
      );

  String get dark => Intl.message(
        'Dark',
        name: 'dark',
        locale: locale.languageCode,
      );

  String get system => Intl.message(
        'System',
        name: 'system',
        locale: locale.languageCode,
      );

  String get english => Intl.message(
        'English',
        name: 'english',
        locale: locale.languageCode,
      );

  String get arabic => Intl.message(
        'Arabic',
        name: 'arabic',
        locale: locale.languageCode,
      );

  String get metric => Intl.message(
        'Metric',
        name: 'metric',
        locale: locale.languageCode,
      );

  String get imperial => Intl.message(
        'Imperial',
        name: 'imperial',
        locale: locale.languageCode,
      );

  String get vibration => Intl.message(
        'Vibration',
        name: 'vibration',
        locale: locale.languageCode,
      );

  String get sound => Intl.message(
        'Sound',
        name: 'sound',
        locale: locale.languageCode,
      );

  String get voiceCommands => Intl.message(
        'Voice Commands',
        name: 'voiceCommands',
        locale: locale.languageCode,
      );

  String get keepAwake => Intl.message(
        'Keep Screen Awake',
        name: 'keepAwake',
        locale: locale.languageCode,
      );
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}