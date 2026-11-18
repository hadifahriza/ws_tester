import 'dart:async';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../domain/entities/socket_event.dart';
import '../../domain/repositories/websocket_repository.dart';
import '../datasources/websocket_data_source.dart';

class WebSocketRepositoryImpl implements WebSocketRepository {
  const WebSocketRepositoryImpl(this._dataSource);

  final WebSocketDataSource _dataSource;

  @override
  Future<WebSocketSession> connect(
    Uri uri, {
    Map<String, String> headers = const {},
    List<String> protocols = const [],
    Duration? pingInterval,
  }) async {
    final channel = await _dataSource.open(
      uri,
      headers: headers.isEmpty ? null : headers,
      protocols: protocols.isEmpty ? null : protocols,
      pingInterval: pingInterval,
    );
    return _ChannelSession(channel);
  }
}

class _ChannelSession implements WebSocketSession {
  _ChannelSession(this._channel) {
    _events = StreamController<SocketEvent>(
      onListen: () {
        _subscription = _channel.stream.listen(
          (data) => _events.add(MessageReceived(data.toString())),
          onError: (Object e) => _events.add(SocketError(e)),
          onDone: () {
            _events.add(SocketClosed(code: _channel.closeCode, reason: _channel.closeReason));
            _events.close();
          },
        );
      },
      onCancel: () => _subscription?.cancel(),
    );
  }

  final WebSocketChannel _channel;
  late final StreamController<SocketEvent> _events;
  StreamSubscription<dynamic>? _subscription;

  @override
  Stream<SocketEvent> get events => _events.stream;

  @override
  void send(String message) => _channel.sink.add(message);

  @override
  Future<void> close([int? code, String? reason]) async {
    await _channel.sink.close(code, reason);
  }
}
