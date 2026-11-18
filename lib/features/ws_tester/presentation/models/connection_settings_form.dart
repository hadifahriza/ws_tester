import 'package:flutter/widgets.dart';

/// Editable state behind the Settings tab.
class ConnectionSettingsForm {
  bool verifyCertificate = false;
  final protocols = TextEditingController();
  final pingSeconds = TextEditingController(text: '0');
  final handshakeTimeoutMs = TextEditingController(text: '0');
  final reconnectAttempts = TextEditingController(text: '0');
  final reconnectIntervalMs = TextEditingController(text: '5000');
  final maxMessageSizeMb = TextEditingController(text: '10');

  static int _int(TextEditingController c, [int fallback = 0]) => int.tryParse(c.text.trim()) ?? fallback;

  List<String> get protocolList => protocols.text.split(',');
  Duration get pingInterval => Duration(seconds: _int(pingSeconds));
  Duration get handshakeTimeout => Duration(milliseconds: _int(handshakeTimeoutMs));
  int get reconnectAttemptCount => _int(reconnectAttempts);
  Duration get reconnectInterval => Duration(milliseconds: _int(reconnectIntervalMs, 5000));
  int get maxMessageSize => _int(maxMessageSizeMb, 10);

  void dispose() {
    for (final c in [
      protocols,
      pingSeconds,
      handshakeTimeoutMs,
      reconnectAttempts,
      reconnectIntervalMs,
      maxMessageSizeMb,
    ]) {
      c.dispose();
    }
  }
}
