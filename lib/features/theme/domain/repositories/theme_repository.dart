import '../entities/app_theme_mode.dart';

abstract interface class ThemeRepository {
  Future<AppThemeMode> getThemeMode();
  Future<void> saveThemeMode(AppThemeMode mode);
}
