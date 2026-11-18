import '../entities/socket_event.dart';

/// An open WebSocket connection.
abstract interface class WebSocketSession {
  /// Single-subscription stream of incoming events. Ends after [SocketClosed].
  Stream<SocketEvent> get events;

  void send(String message);

  Future<void> close([int? code, String? reason]);
}

abstract interface class WebSocketRepository {
  /// Opens a connection and completes once the handshake succeeds.
  ///
  /// Incoming messages larger than [maxMessageBytes] emit a [SocketError] and
  /// close the session from the client side.
  Future<WebSocketSession> connect(
    Uri uri, {
    Map<String, String> headers = const {},
    List<String> protocols = const [],
    Duration? pingInterval,
    bool verifyCertificate = true,
    Duration? handshakeTimeout,
    int? maxMessageBytes,
  });
}
