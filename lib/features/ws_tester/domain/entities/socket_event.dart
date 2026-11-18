import 'package:equatable/equatable.dart';

/// Events emitted by an open WebSocket session.
sealed class SocketEvent extends Equatable {
  const SocketEvent();
}

class MessageReceived extends SocketEvent {
  const MessageReceived(this.data);
  final String data;

  @override
  List<Object?> get props => [data];
}

class SocketError extends SocketEvent {
  const SocketError(this.error);
  final Object error;

  @override
  List<Object?> get props => [error];
}

class SocketClosed extends SocketEvent {
  const SocketClosed({this.code, this.reason, this.closedByClient = false});

  static const normalClosure = 1000;

  final int? code;
  final String? reason;

  /// True when this client initiated the close (user action or a local limit).
  final bool closedByClient;

  /// The server dropped the connection without a normal (1000) close.
  bool get isAbrupt => !closedByClient && code != normalClosure;

  @override
  List<Object?> get props => [code, reason, closedByClient];
}
