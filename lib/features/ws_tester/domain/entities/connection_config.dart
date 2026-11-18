import 'key_value.dart';

/// Everything the user configured for a connection attempt.
class ConnectionConfig {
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
  bool operator ==(Object other) =>
      other is ConnectionConfig &&
      other.url == url &&
      _listEquals(other.params, params) &&
      _listEquals(other.headers, headers) &&
      _listEquals(other.protocols, protocols) &&
      other.pingInterval == pingInterval &&
      other.verifyCertificate == verifyCertificate &&
      other.handshakeTimeout == handshakeTimeout &&
      other.reconnectAttempts == reconnectAttempts &&
      other.reconnectInterval == reconnectInterval &&
      other.maxMessageSizeMb == maxMessageSizeMb;

  @override
  int get hashCode => Object.hash(
    url,
    Object.hashAll(params),
    Object.hashAll(headers),
    Object.hashAll(protocols),
    pingInterval,
    verifyCertificate,
    handshakeTimeout,
    reconnectAttempts,
    reconnectInterval,
    maxMessageSizeMb,
  );
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
