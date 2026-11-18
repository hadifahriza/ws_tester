import 'package:equatable/equatable.dart';

import 'key_value.dart';

/// Everything the user configured for a connection attempt.
class ConnectionConfig extends Equatable {
  const ConnectionConfig({
    required this.url,
    this.params = const [],
    this.headers = const [],
    this.protocols = const [],
    this.pingInterval,
    this.verifyCertificate = false,
    this.handshakeTimeout = Duration.zero,
    this.reconnectAttempts = 0,
    this.reconnectInterval = const Duration(milliseconds: 5000),
    this.maxMessageSizeMb = 10,
  });

  final String url;
  final List<KeyValue> params;
  final List<KeyValue> headers;
  final List<String> protocols;
  final Duration? pingInterval;

  /// When false, invalid/self-signed TLS certificates are accepted.
  final bool verifyCertificate;

  /// [Duration.zero] means never time out.
  final Duration handshakeTimeout;

  /// Max reconnection attempts after an abrupt close. 0 disables reconnection.
  final int reconnectAttempts;

  /// Delay between reconnection attempts.
  final Duration reconnectInterval;

  /// Max incoming message size in MB. 0 means unlimited.
  final int maxMessageSizeMb;

  int? get maxMessageBytes => maxMessageSizeMb > 0 ? maxMessageSizeMb * 1024 * 1024 : null;

  @override
  List<Object?> get props => [
    url,
    params,
    headers,
    protocols,
    pingInterval,
    verifyCertificate,
    handshakeTimeout,
    reconnectAttempts,
    reconnectInterval,
    maxMessageSizeMb,
  ];
}
