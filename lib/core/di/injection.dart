import 'package:shared_preferences/shared_preferences.dart';

import '../../features/requests/data/datasources/request_local_data_source.dart';
import '../../features/requests/data/repositories/request_repository_impl.dart';
import '../../features/requests/domain/usecases/request_usecases.dart';
import '../../features/requests/presentation/controllers/requests_controller.dart';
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
  AppDependencies._({required this.themeController, required this.requestsController});

  final ThemeController themeController;
  final RequestsController requestsController;

  static Future<AppDependencies> init() async {
    final prefs = await SharedPreferences.getInstance();

    final themeRepository = ThemeRepositoryImpl(SharedPrefsThemeDataSource(prefs));
    final themeController = ThemeController(
      getThemeMode: GetThemeMode(themeRepository),
      saveThemeMode: SaveThemeMode(themeRepository),
    );

    final requestRepository = RequestRepositoryImpl(SharedPrefsRequestDataSource(prefs));
    final requestsController = RequestsController(
      getSavedRequests: GetSavedRequests(requestRepository),
      createRequest: CreateRequest(requestRepository),
      updateRequest: UpdateRequest(requestRepository),
      renameRequest: RenameRequest(requestRepository),
      duplicateRequest: DuplicateRequest(requestRepository),
      deleteRequest: DeleteRequest(requestRepository),
      getActiveId: GetActiveRequestId(requestRepository),
      setActiveId: SetActiveRequestId(requestRepository),
    );

    await Future.wait([themeController.load(), requestsController.load()]);
    return AppDependencies._(themeController: themeController, requestsController: requestsController);
  }

  WsTesterController createWsTesterController() {
    const repository = WebSocketRepositoryImpl(IoWebSocketDataSource());
    return WsTesterController(buildUri: const BuildConnectionUri(), connectToServer: const ConnectToServer(repository));
  }
}
