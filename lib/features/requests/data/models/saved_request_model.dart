import '../../../ws_tester/domain/entities/connection_config.dart';
import '../../../ws_tester/domain/entities/key_value.dart';
import '../../domain/entities/saved_request.dart';

/// JSON (de)serialization for [SavedRequest]. Kept in the data layer so the
/// domain entities stay free of storage concerns.
abstract final class SavedRequestModel {
  static const _version = 1;

  static Map<String, dynamic> toJson(SavedRequest r) => {
    'v': _version,
    'id': r.id,
    'name': r.name,
    'message': r.message,
    'updatedAt': r.updatedAt.toIso8601String(),
    'config': _configToJson(r.config),
  };

  static SavedRequest fromJson(Map<String, dynamic> json) => SavedRequest(
    id: json['id'] as String,
    name: json['name'] as String,
    message: json['message'] as String? ?? '',
    updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
    config: _configFromJson(json['config'] as Map<String, dynamic>),
  );

  static Map<String, dynamic> _configToJson(ConnectionConfig c) => {
    'url': c.url,
    'params': c.params.map(_kvToJson).toList(),
    'headers': c.headers.map(_kvToJson).toList(),
    'protocols': c.protocols,
    'pingIntervalMs': c.pingInterval?.inMilliseconds,
    'verifyCertificate': c.verifyCertificate,
    'handshakeTimeoutMs': c.handshakeTimeout.inMilliseconds,
    'reconnectAttempts': c.reconnectAttempts,
    'reconnectIntervalMs': c.reconnectInterval.inMilliseconds,
    'maxMessageSizeMb': c.maxMessageSizeMb,
  };

  static ConnectionConfig _configFromJson(Map<String, dynamic> j) {
    const defaults = ConnectionConfig(url: '');
    Duration? ms(Object? v) => v is int ? Duration(milliseconds: v) : null;
    List<KeyValue> kvs(Object? v) => (v as List<dynamic>? ?? []).cast<Map<String, dynamic>>().map(_kvFromJson).toList();
    return ConnectionConfig(
      url: j['url'] as String? ?? '',
      params: kvs(j['params']),
      headers: kvs(j['headers']),
      protocols: (j['protocols'] as List<dynamic>? ?? []).cast<String>(),
      pingInterval: ms(j['pingIntervalMs']),
      verifyCertificate: j['verifyCertificate'] as bool? ?? defaults.verifyCertificate,
      handshakeTimeout: ms(j['handshakeTimeoutMs']) ?? defaults.handshakeTimeout,
      reconnectAttempts: j['reconnectAttempts'] as int? ?? defaults.reconnectAttempts,
      reconnectInterval: ms(j['reconnectIntervalMs']) ?? defaults.reconnectInterval,
      maxMessageSizeMb: j['maxMessageSizeMb'] as int? ?? defaults.maxMessageSizeMb,
    );
  }

  static Map<String, dynamic> _kvToJson(KeyValue kv) => {'key': kv.key, 'value': kv.value, 'enabled': kv.enabled};

  static KeyValue _kvFromJson(Map<String, dynamic> j) => KeyValue(
    key: j['key'] as String? ?? '',
    value: j['value'] as String? ?? '',
    enabled: j['enabled'] as bool? ?? true,
  );
}
