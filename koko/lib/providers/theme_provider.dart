import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// =========================
// Theme Provider
// =========================
class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  
  ThemeMode get themeMode => _themeMode;
  
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  
  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark 
        ? ThemeMode.light 
        : ThemeMode.dark;
    notifyListeners();
    _saveThemePreference();
  }
  
  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }
  
  Future<void> _saveThemePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('app_dark_mode', _themeMode == ThemeMode.dark);
    } catch (e) {
      debugPrint('Error saving theme preference: $e');
    }
  }
}