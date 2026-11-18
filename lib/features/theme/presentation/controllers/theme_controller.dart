import 'package:flutter/material.dart';

import '../../domain/entities/app_theme_mode.dart';
import '../../domain/usecases/get_theme_mode.dart';
import '../../domain/usecases/save_theme_mode.dart';

class ThemeController extends ChangeNotifier {
  ThemeController({required GetThemeMode getThemeMode, required SaveThemeMode saveThemeMode})
    : _getThemeMode = getThemeMode,
      _saveThemeMode = saveThemeMode;

  final GetThemeMode _getThemeMode;
  final SaveThemeMode _saveThemeMode;

  AppThemeMode _mode = AppThemeMode.system;
  AppThemeMode get mode => _mode;

  ThemeMode get themeMode => switch (_mode) {
    AppThemeMode.system => ThemeMode.system,
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
  };

  Future<void> load() async {
    _mode = await _getThemeMode();
    notifyListeners();
  }

  Future<void> setMode(AppThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    await _saveThemeMode(mode);
  }
}
