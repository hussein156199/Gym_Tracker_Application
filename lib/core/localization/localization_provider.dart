import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../enums/app_enums.dart';

class LocalizationNotifier extends StateNotifier<Locale> {
  LocalizationNotifier() : super(const Locale('en'));

  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString(AppConstants.languageKey) ?? 'en';
    state = Locale(languageCode);
  }

  Future<void> changeLanguage(Language language) async {
    final prefs = await SharedPreferences.getInstance();
    final code = language == Language.english ? 'en' : 'ar';
    await prefs.setString(AppConstants.languageKey, code);
    state = Locale(code);
  }
}

final localizationProvider =
    StateNotifierProvider<LocalizationNotifier, Locale>((ref) {
  return LocalizationNotifier();
});