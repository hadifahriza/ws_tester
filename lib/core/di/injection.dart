import 'package:shared_preferences/shared_preferences.dart';

import '../domain/clock.dart';
import '../domain/id_generator.dart';

import '../../features/requests/data/datasources/request_local_data_source.dart';
import '../../features/requests/data/repositories/request_repository_impl.dart';
import '../../features/requests/domain/usecases/create_request.dart';
import '../../features/requests/domain/usecases/delete_request.dart';
import '../../features/requests/domain/usecases/duplicate_request.dart';
import '../../features/requests/domain/usecases/get_active_request_id.dart';
import '../../features/requests/domain/usecases/get_saved_requests.dart';
import '../../features/requests/domain/usecases/rename_request.dart';
import '../../features/requests/domain/usecases/set_active_request_id.dart';
import '../../features/requests/domain/usecases/update_request.dart';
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

    const clock = SystemClock();
    const ids = TimestampIdGenerator();
    final requestRepository = RequestRepositoryImpl(SharedPrefsRequestDataSource(prefs));
    final requestsController = RequestsController(
      getSavedRequests: GetSavedRequests(requestRepository),
      createRequest: CreateRequest(requestRepository, ids, clock),
      updateRequest: UpdateRequest(requestRepository, clock),
      renameRequest: RenameRequest(requestRepository, clock),
      duplicateRequest: DuplicateRequest(requestRepository, ids, clock),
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
