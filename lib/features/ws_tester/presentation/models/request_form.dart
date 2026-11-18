import 'package:flutter/widgets.dart';

import '../../domain/entities/connection_config.dart';
import 'connection_settings_form.dart';
import 'key_value_row.dart';

/// All editable fields of the request editor.
class RequestForm {
  static const defaultUrl = 'wss://echo.websocket.org';

  final url = TextEditingController(text: defaultUrl);
  final message = TextEditingController();
  final settings = ConnectionSettingsForm();
  final List<KeyValueRow> params = [KeyValueRow()];
  final List<KeyValueRow> headers = [KeyValueRow()];

  ConnectionConfig toConfig() => ConnectionConfig(
    url: url.text,
    params: params.map((r) => r.toEntity()).toList(),
    headers: headers.map((r) => r.toEntity()).toList(),
    protocols: settings.protocolList,
    pingInterval: settings.pingInterval,
    verifyCertificate: settings.verifyCertificate,
    handshakeTimeout: settings.handshakeTimeout,
    reconnectAttempts: settings.reconnectAttemptCount,
    reconnectInterval: settings.reconnectInterval,
    maxMessageSizeMb: settings.maxMessageSize,
  );

  /// Replaces every field with [config] and [messageText].
  void load(ConnectionConfig config, String messageText) {
    url.text = config.url;
    message.text = messageText;
    settings.load(config);
    _replaceRows(params, config.params.map(KeyValueRow.fromEntity));
    _replaceRows(headers, config.headers.map(KeyValueRow.fromEntity));
  }

  /// Resets to a blank request.
  void reset() => load(const ConnectionConfig(url: defaultUrl), '');

  static void _replaceRows(List<KeyValueRow> rows, Iterable<KeyValueRow> next) {
    for (final r in rows) {
      r.dispose();
    }
    rows
      ..clear()
      ..addAll(next);
    if (rows.isEmpty) rows.add(KeyValueRow());
  }

  void dispose() {
    url.dispose();
    message.dispose();
    settings.dispose();
    for (final r in [...params, ...headers]) {
      r.dispose();
    }
  }
}
