import 'package:shared_preferences/shared_preferences.dart';

import '../../features/theme/data/datasources/theme_local_data_source.dart';
import '../../features/theme/data/repositories/theme_repository_impl.dart';
import '../../features/theme/domain/usecases/get_theme_mode.dart';
import '../../features/theme/domain/usecases/save_theme_mode.dart';
import '../../features/theme/presentation/controllers/theme_controller.dart';
import '../../features/ws_tester/data/datasources/websocket_data_source.dart';
import '../../features/ws_tester/data/repositories/websocket_repository_impl.dart';
import '../../features/ws_tester/domain/usecases/build_connection_uri.dart';
import '../../features/ws_tester/domain/usecases/connect_to_server.dart';
import '../../features/ws_tester/presentation/controllers/ws_tester_controller.dart';

/// Composition root: wires data sources → repositories → use cases → controllers.
class AppDependencies {
  AppDependencies._({required this.themeController});

  final ThemeController themeController;

  static Future<AppDependencies> init() async {
    final prefs = await SharedPreferences.getInstance();
    final themeRepository = ThemeRepositoryImpl(SharedPrefsThemeDataSource(prefs));
    final themeController = ThemeController(
      getThemeMode: GetThemeMode(themeRepository),
      saveThemeMode: SaveThemeMode(themeRepository),
    );
    await themeController.load();
    return AppDependencies._(themeController: themeController);
  }

  WsTesterController createWsTesterController() {
    const repository = WebSocketRepositoryImpl(IoWebSocketDataSource());
    return WsTesterController(buildUri: const BuildConnectionUri(), connectToServer: const ConnectToServer(repository));
  }
}
