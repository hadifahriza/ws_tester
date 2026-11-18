import '../entities/connection_config.dart';
import '../repositories/websocket_repository.dart';

/// Opens a WebSocket session using the user's headers, protocols and ping settings.
class ConnectToServer {
  const ConnectToServer(this._repository);

  final WebSocketRepository _repository;

  Future<WebSocketSession> call(Uri uri, ConnectionConfig config) {
    final ping = config.pingInterval;
    return _repository.connect(
      uri,
      headers: {for (final h in config.headers.where((h) => h.isActive)) h.key: h.value},
      protocols: config.protocols.map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
      pingInterval: ping != null && ping > Duration.zero ? ping : null,
    );
  }
}
