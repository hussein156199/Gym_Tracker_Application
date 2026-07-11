class AppConstants {
  static const String appName = 'جيماوي';
  static const String databaseName = 'gym_tracker.db';
  static const String csvFileName = 'food_nutrition.csv';
  
  // Shared Preferences Keys
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language_code';
  static const String firstLaunchKey = 'first_launch';
  static const String voiceCommandsKey = 'voice_commands';
  static const String voiceLanguageKey = 'voice_language';
  static const String notificationSoundKey = 'notification_sound';
  static const String vibrationKey = 'vibration';
  static const String keepScreenAwakeKey = 'keep_screen_awake';
  static const String unitSystemKey = 'unit_system';
  static const String timeFormatKey = 'time_format';
  
  // Nutrition Constants
  static const double defaultServingSize = 100.0;
  static const List<double> servingSizes = [50, 100, 150, 200, 250, 500];
  
  // Workout Constants
  static const int defaultRestTime = 60;
  static const int defaultWarmupSets = 2;
  static const int maxWorkoutDuration = 3600;
  
  // Daily Goals
  static const double defaultCaloriesGoal = 2000.0;
  static const double defaultProteinGoal = 150.0;
  static const double defaultCarbsGoal = 250.0;
  static const double defaultFatGoal = 70.0;
  
  // Day Names - تبدأ من السبت
  static const List<String> dayNames = ['السبت', 'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];
}