import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ws_tester/features/ws_tester/data/datasources/websocket_data_source.dart';
import 'package:ws_tester/features/ws_tester/data/repositories/websocket_repository_impl.dart';
import 'package:ws_tester/features/ws_tester/domain/entities/socket_event.dart';
import 'package:ws_tester/features/ws_tester/domain/failures/message_too_large_failure.dart';

/// Integration tests against a real local WebSocket server.
void main() {
  late HttpServer server;
  late Uri uri;
  const repo = WebSocketRepositoryImpl(IoWebSocketDataSource());

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    uri = Uri.parse('ws://127.0.0.1:${server.port}');
    server.listen((req) async {
      final ws = await WebSocketTransformer.upgrade(req);
      ws.listen((msg) {
        if (msg == 'big') {
          ws.add('x' * 2048);
        } else if (msg == 'drop') {
          // Close the TCP connection without a close frame.
          ws.close(1011, 'server error');
        } else {
          ws.add(msg);
        }
      });
    });
  });

  tearDown(() => server.close(force: true));

  test('echoes messages within the limit', () async {
    final session = await repo.connect(uri, maxMessageBytes: 1024);
    final events = session.events.toList();
    session.send('hello');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await session.close(1000);
    final list = await events;
    expect(list.first, isA<MessageReceived>().having((e) => e.data, 'data', 'hello'));
    expect(list.last, isA<SocketClosed>().having((e) => e.isAbrupt, 'isAbrupt', false));
  });

  test('oversized message emits error and closes the session', () async {
    final session = await repo.connect(uri, maxMessageBytes: 1024);
    final events = session.events.toList();
    session.send('big');
    final list = await events.timeout(const Duration(seconds: 5));
    expect(list.first, isA<SocketError>().having((e) => e.error, 'error', isA<MessageTooLargeFailure>()));
    expect(list.last, isA<SocketClosed>().having((e) => e.isAbrupt, 'isAbrupt', false));
  });

  test('server error close is reported as abrupt', () async {
    final session = await repo.connect(uri);
    final events = session.events.toList();
    session.send('drop');
    final list = await events.timeout(const Duration(seconds: 5));
    expect(
      list.last,
      isA<SocketClosed>().having((e) => e.code, 'code', 1011).having((e) => e.isAbrupt, 'abrupt', true),
    );
  });

  test('handshake timeout fails the connect', () async {
    final silent = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    silent.listen((_) {}); // accept TCP but never answer the HTTP upgrade
    addTearDown(silent.close);
    await expectLater(
      repo.connect(Uri.parse('ws://127.0.0.1:${silent.port}'), handshakeTimeout: const Duration(milliseconds: 200)),
      throwsA(anything),
    );
  });
}
