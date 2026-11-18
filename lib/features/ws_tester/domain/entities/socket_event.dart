/// Events emitted by an open WebSocket session.
sealed class SocketEvent {
  const SocketEvent();
}

class MessageReceived extends SocketEvent {
  const MessageReceived(this.data);
  final String data;
}

class SocketError extends SocketEvent {
  const SocketError(this.error);
  final Object error;
}

class SocketClosed extends SocketEvent {
  const SocketClosed({this.code, this.reason});
  final int? code;
  final String? reason;
}
