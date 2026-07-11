enum ThemeModeEnum {
  light,
  dark,
  system,
}

enum Language {
  english,
  arabic,
}

enum WorkoutStatus {
  idle,
  active,
  paused,
  completed,
}

enum MealType {
  breakfast,
  lunch,
  dinner,
  snacks,
}

enum UnitSystem {
  metric,
  imperial,
}

enum TimeFormat {
  hour12,
  hour24,
}

enum ExerciseType {
  strength,
  cardio,
  warmup,
  cooldown,
}

enum VoiceCommand {
  startWorkout,
  finishWorkout,
  pauseWorkout,
  resumeWorkout,
  startTimer,
  pauseTimer,
  resumeTimer,
  resetTimer,
  completeSet,
  nextSet,
  previousSet,
  nextExercise,
  previousExercise,
  increaseWeight,
  decreaseWeight,
  increaseReps,
  decreaseReps,
  add15Seconds,
  add30Seconds,
  add60Seconds,
  subtract15Seconds,
  subtract30Seconds,
  subtract60Seconds,
  skipRest,
  workoutStatus,
  timeRemaining,
  currentExercise,
  currentSet,
}