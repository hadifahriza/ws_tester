import 'key_value.dart';

/// Everything the user configured for a connection attempt.
class ConnectionConfig {
  const ConnectionConfig({
    required this.url,
    this.params = const [],
    this.headers = const [],
    this.protocols = const [],
    this.pingInterval,
  });

  final String url;
  final List<KeyValue> params;
  final List<KeyValue> headers;
  final List<String> protocols;
  final Duration? pingInterval;
}
