// lib/theme_manager.dart
import 'package:flutter/material.dart';

class ThemeManager with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  get themeMode => _themeMode;

  toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    // notifyListeners() tells the app to rebuild the widgets that are listening to this provider.
    notifyListeners();
  }
}
