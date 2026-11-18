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

  // Reconnection state.
  Uri? _uri;
  ConnectionConfig? _config;
  int _reconnectAttempt = 0;
  Timer? _reconnectTimer;

  /// Bumped whenever the user cancels, so in-flight connects can tell they're stale.
  int _generation = 0;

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

    _uri = uri;
    _config = config;
    _reconnectAttempt = 0;
    _setStatus(ConnectionStatus.connecting);
    _addLog(LogDirection.system, 'Connecting to $uri ...');
    await _open();
  }

  /// Closes the connection, or cancels a pending connect / reconnect.
  Future<void> disconnect() async {
    _generation++;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempt = 0;

    final wasConnected = _session != null;
    await _subscription?.cancel();
    _subscription = null;
    await _session?.close(SocketClosed.normalClosure, 'Client closed');
    _session = null;
    _addLog(LogDirection.system, wasConnected ? 'Disconnected (client closed)' : 'Connection cancelled');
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

  Future<void> _open() async {
    final generation = _generation;
    try {
      final session = await _connectToServer(_uri!, _config!);
      if (_disposed || generation != _generation) {
        await session.close();
        return;
      }
      _session = session;
      _subscription = session.events.listen(_onEvent);
      _addLog(LogDirection.system, _reconnectAttempt > 0 ? 'Reconnected' : 'Connected');
      _reconnectAttempt = 0;
      _setStatus(ConnectionStatus.connected);
    } catch (e) {
      if (_disposed || generation != _generation) return;
      _addLog(LogDirection.system, 'Connection failed: $e');
      if (_reconnectAttempt > 0) {
        _scheduleReconnectOrStop();
      } else {
        _setStatus(ConnectionStatus.disconnected);
      }
    }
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
        if (event.isAbrupt) {
          _scheduleReconnectOrStop();
        } else {
          _setStatus(ConnectionStatus.disconnected);
        }
    }
  }

  void _scheduleReconnectOrStop() {
    final config = _config;
    if (config == null || _reconnectAttempt >= config.reconnectAttempts) {
      if (config != null && config.reconnectAttempts > 0) {
        _addLog(LogDirection.system, 'Gave up after ${config.reconnectAttempts} reconnection attempt(s)');
      }
      _reconnectAttempt = 0;
      _setStatus(ConnectionStatus.disconnected);
      return;
    }
    _reconnectAttempt++;
    _setStatus(ConnectionStatus.connecting);
    _addLog(
      LogDirection.system,
      'Reconnecting in ${config.reconnectInterval.inMilliseconds} ms '
      '(attempt $_reconnectAttempt/${config.reconnectAttempts}) ...',
    );
    _reconnectTimer = Timer(config.reconnectInterval, () {
      _reconnectTimer = null;
      _open();
    });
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
    _reconnectTimer?.cancel();
    _subscription?.cancel();
    _session?.close();
    super.dispose();
  }
}
