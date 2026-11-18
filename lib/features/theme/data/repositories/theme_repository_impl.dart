import '../../domain/entities/app_theme_mode.dart';
import '../../domain/repositories/theme_repository.dart';
import '../datasources/theme_local_data_source.dart';

class ThemeRepositoryImpl implements ThemeRepository {
  const ThemeRepositoryImpl(this._local);

  final ThemeLocalDataSource _local;

  @override
  Future<AppThemeMode> getThemeMode() async {
    final stored = await _local.readThemeMode();
    return AppThemeMode.values.firstWhere((m) => m.name == stored, orElse: () => AppThemeMode.system);
  }

  @override
  Future<void> saveThemeMode(AppThemeMode mode) => _local.writeThemeMode(mode.name);
}
