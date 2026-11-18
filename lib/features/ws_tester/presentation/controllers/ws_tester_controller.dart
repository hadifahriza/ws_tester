import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/connection_config.dart';
import '../../domain/entities/connection_status.dart';
import '../../domain/entities/log_entry.dart';
import '../../domain/entities/socket_event.dart';
import '../../domain/failures/invalid_url_failure.dart';
import '../../domain/repositories/websocket_repository.dart';
import '../../domain/usecases/build_connection_uri.dart';
import '../../domain/usecases/connect_to_server.dart';

/// Holds connection state and the message log for the tester page.
class WsTesterController extends ChangeNotifier {
  WsTesterController({required BuildConnectionUri buildUri, required ConnectToServer connectToServer})
    : _buildUri = buildUri,
      _connectToServer = connectToServer;

  final BuildConnectionUri _buildUri;
  final ConnectToServer _connectToServer;

  final List<LogEntry> _log = [];
  WebSocketSession? _session;
  StreamSubscription<SocketEvent>? _subscription;
  ConnectionStatus _status = ConnectionStatus.disconnected;
  bool _disposed = false;

  ConnectionStatus get status => _status;
  List<LogEntry> get log => List.unmodifiable(_log);
  bool get isConnected => _status == ConnectionStatus.connected;
  bool get isConnecting => _status == ConnectionStatus.connecting;

  Future<void> connect(ConnectionConfig config) async {
    if (_status != ConnectionStatus.disconnected) return;

    final Uri uri;
    try {
      uri = _buildUri(config);
    } on InvalidUrlFailure catch (e) {
      _addLog(LogDirection.system, e.message);
      return;
    }

    _setStatus(ConnectionStatus.connecting);
    _addLog(LogDirection.system, 'Connecting to $uri ...');

    try {
      final session = await _connectToServer(uri, config);
      if (_disposed) {
        await session.close();
        return;
      }
      _session = session;
      _subscription = session.events.listen(_onEvent);
      _setStatus(ConnectionStatus.connected);
      _addLog(LogDirection.system, 'Connected');
    } catch (e) {
      _addLog(LogDirection.system, 'Connection failed: $e');
      _setStatus(ConnectionStatus.disconnected);
    }
  }

  Future<void> disconnect() async {
    await _subscription?.cancel();
    _subscription = null;
    await _session?.close(1000, 'Client closed');
    _session = null;
    _addLog(LogDirection.system, 'Disconnected (client closed)');
    _setStatus(ConnectionStatus.disconnected);
  }

  void send(String text) {
    final session = _session;
    if (session == null || text.isEmpty) return;
    session.send(text);
    _addLog(LogDirection.sent, text);
  }

  void clearLog() {
    _log.clear();
    _notify();
  }

  void _onEvent(SocketEvent event) {
    switch (event) {
      case MessageReceived(:final data):
        _addLog(LogDirection.received, data);
      case SocketError(:final error):
        _addLog(LogDirection.system, 'Error: $error');
      case SocketClosed(:final code, :final reason):
        _addLog(LogDirection.system, 'Disconnected (code: $code, reason: ${reason ?? "-"})');
        _session = null;
        _subscription = null;
        _setStatus(ConnectionStatus.disconnected);
    }
  }

  void _addLog(LogDirection direction, String text) {
    _log.add(LogEntry(direction, text));
    _notify();
  }

  void _setStatus(ConnectionStatus status) {
    _status = status;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    _session?.close();
    super.dispose();
  }
}
