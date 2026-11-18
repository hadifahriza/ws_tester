import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../domain/entities/socket_event.dart';
import '../../domain/failures/message_too_large_failure.dart';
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
    bool verifyCertificate = true,
    Duration? handshakeTimeout,
    int? maxMessageBytes,
  }) async {
    final channel = await _dataSource.open(
      uri,
      headers: headers.isEmpty ? null : headers,
      protocols: protocols.isEmpty ? null : protocols,
      pingInterval: pingInterval,
      verifyCertificate: verifyCertificate,
      connectTimeout: handshakeTimeout,
    );
    return ChannelSession(channel, maxMessageBytes: maxMessageBytes);
  }
}

/// Adapts a [WebSocketChannel] to the domain [WebSocketSession].
class ChannelSession implements WebSocketSession {
  ChannelSession(this._channel, {this.maxMessageBytes}) {
    _events = StreamController<SocketEvent>(
      onListen: () {
        _subscription = _channel.stream.listen(
          _onData,
          onError: (Object e) => _events.add(SocketError(e)),
          onDone: () {
            _events.add(
              SocketClosed(code: _channel.closeCode, reason: _channel.closeReason, closedByClient: _closedByClient),
            );
            _events.close();
          },
        );
      },
      onCancel: () => _subscription?.cancel(),
    );
  }

  final WebSocketChannel _channel;
  final int? maxMessageBytes;
  late final StreamController<SocketEvent> _events;
  StreamSubscription<dynamic>? _subscription;
  bool _closedByClient = false;

  @override
  Stream<SocketEvent> get events => _events.stream;

  void _onData(dynamic data) {
    final limit = maxMessageBytes;
    if (limit != null) {
      final size = switch (data) {
        String s => utf8.encode(s).length,
        List<int> b => b.length,
        _ => 0,
      };
      if (size > limit) {
        _events.add(SocketError(MessageTooLargeFailure(size: size, limit: limit)));
        close(SocketClosed.normalClosure, 'Message too big');
        return;
      }
    }
    _events.add(MessageReceived(data is List<int> ? _describeBinary(data) : data.toString()));
  }

  static String _describeBinary(List<int> bytes) {
    try {
      return utf8.decode(bytes);
    } on FormatException {
      return '<binary ${bytes.length} bytes>';
    }
  }

  @override
  void send(String message) => _channel.sink.add(message);

  @override
  Future<void> close([int? code, String? reason]) async {
    _closedByClient = true;
    await _channel.sink.close(code, reason);
  }
}
