import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ws_tester/features/ws_tester/domain/entities/connection_config.dart';
import 'package:ws_tester/features/ws_tester/domain/entities/connection_status.dart';
import 'package:ws_tester/features/ws_tester/domain/entities/key_value.dart';
import 'package:ws_tester/features/ws_tester/domain/entities/log_entry.dart';
import 'package:ws_tester/features/ws_tester/domain/entities/socket_event.dart';
import 'package:ws_tester/features/ws_tester/domain/repositories/websocket_repository.dart';
import 'package:ws_tester/features/ws_tester/domain/usecases/build_connection_uri.dart';
import 'package:ws_tester/features/ws_tester/domain/usecases/connect_to_server.dart';
import 'package:ws_tester/features/ws_tester/presentation/controllers/ws_tester_controller.dart';

class FakeSession implements WebSocketSession {
  final events$ = StreamController<SocketEvent>();
  final sent = <String>[];
  int? closedWith;

  @override
  Stream<SocketEvent> get events => events$.stream;

  @override
  void send(String message) => sent.add(message);

  @override
  Future<void> close([int? code, String? reason]) async => closedWith = code;
}

class FakeRepository implements WebSocketRepository {
  final session = FakeSession();
  Map<String, String>? headers;
  List<String>? protocols;
  Duration? ping;
  bool fail = false;

  @override
  Future<WebSocketSession> connect(
    Uri uri, {
    Map<String, String> headers = const {},
    List<String> protocols = const [],
    Duration? pingInterval,
  }) async {
    if (fail) throw Exception('boom');
    this.headers = headers;
    this.protocols = protocols;
    ping = pingInterval;
    return session;
  }
}

void main() {
  late FakeRepository repo;
  late WsTesterController controller;

  setUp(() {
    repo = FakeRepository();
    controller = WsTesterController(buildUri: const BuildConnectionUri(), connectToServer: ConnectToServer(repo));
  });

  test('invalid url logs an error and stays disconnected', () async {
    await controller.connect(const ConnectionConfig(url: 'http://nope'));
    expect(controller.status, ConnectionStatus.disconnected);
    expect(controller.log.single.text, contains('Invalid URL'));
  });

  test('connect, send, receive, server close', () async {
    await controller.connect(
      const ConnectionConfig(
        url: 'wss://x.com',
        headers: [
          KeyValue(key: 'Auth', value: 't'),
          KeyValue(key: 'Off', value: 'x', enabled: false),
        ],
        protocols: [' chat ', ''],
        pingInterval: Duration.zero,
      ),
    );
    expect(controller.status, ConnectionStatus.connected);
    expect(repo.headers, {'Auth': 't'});
    expect(repo.protocols, ['chat']);
    expect(repo.ping, isNull);

    controller.send('hi');
    expect(repo.session.sent, ['hi']);

    repo.session.events$.add(const MessageReceived('echo'));
    repo.session.events$.add(const SocketClosed(code: 1001, reason: 'bye'));
    await pumpEventQueue();

    expect(controller.status, ConnectionStatus.disconnected);
    expect(controller.log.map((e) => e.direction), [
      LogDirection.system,
      LogDirection.system,
      LogDirection.sent,
      LogDirection.received,
      LogDirection.system,
    ]);
    expect(controller.log.last.text, 'Disconnected (code: 1001, reason: bye)');
  });

  test('client disconnect closes with 1000', () async {
    await controller.connect(const ConnectionConfig(url: 'ws://x'));
    await controller.disconnect();
    expect(repo.session.closedWith, 1000);
    expect(controller.status, ConnectionStatus.disconnected);
  });

  test('connection failure is logged', () async {
    repo.fail = true;
    await controller.connect(const ConnectionConfig(url: 'ws://x'));
    expect(controller.status, ConnectionStatus.disconnected);
    expect(controller.log.last.text, contains('Connection failed'));
  });
}
