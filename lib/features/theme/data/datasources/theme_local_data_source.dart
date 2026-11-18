import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ThemeLocalDataSource {
  String? readThemeMode();
  Future<void> writeThemeMode(String value);
}

class SharedPrefsThemeDataSource implements ThemeLocalDataSource {
  const SharedPrefsThemeDataSource(this._prefs);

  static const _key = 'theme_mode';
  final SharedPreferences _prefs;

  @override
  String? readThemeMode() => _prefs.getString(_key);

  @override
  Future<void> writeThemeMode(String value) => _prefs.setString(_key, value);
}
