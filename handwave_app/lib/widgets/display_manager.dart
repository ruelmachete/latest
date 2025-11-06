import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Defines the available contrast levels for the app.
enum AppContrast { normal, high }

// Keys for saving preferences to local storage.
const String CONTRAST_KEY = 'app_contrast_level';
const String TEXT_SCALE_KEY = 'app_text_scale_factor';

/// Manages the display state of the application, such as text size and contrast.
class DisplayManager with ChangeNotifier {
  // --- State for Text Size ---
  double _textScaleFactor = 1.0;
  double get textScaleFactor => _textScaleFactor;

  // --- State for Contrast ---
  AppContrast _contrastLevel = AppContrast.normal;
  AppContrast get contrastLevel => _contrastLevel;

  /// Constructor for the DisplayManager.
  /// It now loads both text size and contrast preferences on startup.
  DisplayManager() {
    _loadTextScalePreference();
    _loadContrastPreference();
  }

  // --- Text Size Methods ---
  void updateTextScale(double sliderValue) async {
    const double minScale = 0.8;
    const double maxScale = 1.5;
    _textScaleFactor = minScale + (maxScale - minScale) * sliderValue;
    notifyListeners();
    await _saveTextScalePreference();
  }

  Future<void> _saveTextScalePreference() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(TEXT_SCALE_KEY, _textScaleFactor);
  }

  Future<void> _loadTextScalePreference() async {
    final prefs = await SharedPreferences.getInstance();
    _textScaleFactor = prefs.getDouble(TEXT_SCALE_KEY) ?? 1.0;
    notifyListeners();
  }

  double get sliderValue {
    const double minScale = 0.8;
    const double maxScale = 1.5;
    if ((maxScale - minScale) == 0) return 0.0;
    return (_textScaleFactor - minScale) / (maxScale - minScale);
  }

  // --- Contrast Methods ---

  /// Updates the contrast level, notifies listeners, and saves the preference.
  void updateContrast(AppContrast newLevel) async {
    if (_contrastLevel == newLevel) return; // No change, do nothing
    _contrastLevel = newLevel;
    notifyListeners();
    await _saveContrastPreference();
  }

  /// Saves the current contrast level to SharedPreferences.
  Future<void> _saveContrastPreference() async {
    final prefs = await SharedPreferences.getInstance();
    // We save the enum's index (0 for normal, 1 for high)
    await prefs.setInt(CONTRAST_KEY, _contrastLevel.index);
  }

  /// Loads the saved contrast level from SharedPreferences.
  Future<void> _loadContrastPreference() async {
    final prefs = await SharedPreferences.getInstance();
    // Get the saved index, default to 0 (normal) if not found.
    final savedIndex = prefs.getInt(CONTRAST_KEY) ?? 0;
    _contrastLevel = AppContrast.values[savedIndex];
    // No need to call notifyListeners() here, as the initial build will use the value.
  }
}
