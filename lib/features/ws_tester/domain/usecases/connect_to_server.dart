import '../entities/connection_config.dart';
import '../repositories/websocket_repository.dart';

/// Opens a WebSocket session using the user's connection settings.
class ConnectToServer {
  const ConnectToServer(this._repository);

  final WebSocketRepository _repository;

  Future<WebSocketSession> call(Uri uri, ConnectionConfig config) {
    Duration? positive(Duration? d) => d != null && d > Duration.zero ? d : null;
    return _repository.connect(
      uri,
      headers: {for (final h in config.headers.where((h) => h.isActive)) h.key: h.value},
      protocols: config.protocols.map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
      pingInterval: positive(config.pingInterval),
      verifyCertificate: config.verifyCertificate,
      handshakeTimeout: positive(config.handshakeTimeout),
      maxMessageBytes: config.maxMessageBytes,
    );
  }
}
