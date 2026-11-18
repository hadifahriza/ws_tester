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
  final sessions = <FakeSession>[];
  FakeSession get session => sessions.last;
  int connectCalls = 0;
  Map<String, String>? headers;
  List<String>? protocols;
  Duration? ping;
  bool? verifyCertificate;
  Duration? handshakeTimeout;
  int? maxMessageBytes;

  /// Number of upcoming connect calls that should fail.
  int failNext = 0;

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
    connectCalls++;
    if (failNext > 0) {
      failNext--;
      throw Exception('boom');
    }
    this.headers = headers;
    this.protocols = protocols;
    ping = pingInterval;
    this.verifyCertificate = verifyCertificate;
    this.handshakeTimeout = handshakeTimeout;
    this.maxMessageBytes = maxMessageBytes;
    return FakeSession()..let(sessions.add);
  }
}

extension<T> on T {
  void let(void Function(T) f) => f(this);
}

const _fast = Duration(milliseconds: 10);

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

  test('passes connection settings to the repository', () async {
    await controller.connect(
      const ConnectionConfig(
        url: 'wss://x.com',
        headers: [
          KeyValue(key: 'Auth', value: 't'),
          KeyValue(key: 'Off', value: 'x', enabled: false),
        ],
        protocols: [' chat ', ''],
        pingInterval: Duration.zero,
        verifyCertificate: true,
        handshakeTimeout: Duration(milliseconds: 1500),
        maxMessageSizeMb: 2,
      ),
    );
    expect(repo.headers, {'Auth': 't'});
    expect(repo.protocols, ['chat']);
    expect(repo.ping, isNull);
    expect(repo.verifyCertificate, isTrue);
    expect(repo.handshakeTimeout, const Duration(milliseconds: 1500));
    expect(repo.maxMessageBytes, 2 * 1024 * 1024);
  });

  test('zero timeout and zero max size mean unlimited', () async {
    await controller.connect(const ConnectionConfig(url: 'ws://x', maxMessageSizeMb: 0));
    expect(repo.handshakeTimeout, isNull);
    expect(repo.maxMessageBytes, isNull);
    expect(repo.verifyCertificate, isFalse);
  });

  test('connect, send, receive, normal server close does not reconnect', () async {
    await controller.connect(const ConnectionConfig(url: 'wss://x.com', reconnectAttempts: 3));
    controller.send('hi');
    expect(repo.session.sent, ['hi']);

    repo.session.events$.add(const MessageReceived('echo'));
    repo.session.events$.add(const SocketClosed(code: 1000, reason: 'bye'));
    await Future<void>.delayed(_fast * 3);

    expect(controller.status, ConnectionStatus.disconnected);
    expect(repo.connectCalls, 1);
    expect(controller.log.map((e) => e.direction), [
      LogDirection.system,
      LogDirection.system,
      LogDirection.sent,
      LogDirection.received,
      LogDirection.system,
    ]);
  });

  test('abrupt close reconnects and resets the attempt counter', () async {
    await controller.connect(const ConnectionConfig(url: 'ws://x', reconnectAttempts: 2, reconnectInterval: _fast));
    repo.session.events$.add(const SocketClosed(code: 1006));
    await pumpEventQueue();
    expect(controller.status, ConnectionStatus.connecting);

    await Future<void>.delayed(_fast * 3);
    expect(controller.status, ConnectionStatus.connected);
    expect(repo.connectCalls, 2);
    expect(controller.log.last.text, 'Reconnected');
  });

  test('gives up after the configured number of failed attempts', () async {
    await controller.connect(const ConnectionConfig(url: 'ws://x', reconnectAttempts: 2, reconnectInterval: _fast));
    repo.failNext = 5;
    repo.session.events$.add(const SocketClosed());
    await Future<void>.delayed(_fast * 8);

    expect(controller.status, ConnectionStatus.disconnected);
    expect(repo.connectCalls, 3); // initial + 2 retries
    expect(controller.log.last.text, contains('Gave up after 2'));
  });

  test('no reconnection when attempts is 0', () async {
    await controller.connect(const ConnectionConfig(url: 'ws://x', reconnectInterval: _fast));
    repo.session.events$.add(const SocketClosed(code: 1006));
    await Future<void>.delayed(_fast * 3);
    expect(controller.status, ConnectionStatus.disconnected);
    expect(repo.connectCalls, 1);
  });

  test('disconnect cancels a pending reconnect', () async {
    await controller.connect(
      const ConnectionConfig(url: 'ws://x', reconnectAttempts: 3, reconnectInterval: Duration(milliseconds: 50)),
    );
    repo.session.events$.add(const SocketClosed(code: 1006));
    await pumpEventQueue();
    await controller.disconnect();
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(controller.status, ConnectionStatus.disconnected);
    expect(repo.connectCalls, 1);
    expect(controller.log.last.text, 'Connection cancelled');
  });

  test('client disconnect closes with 1000', () async {
    await controller.connect(const ConnectionConfig(url: 'ws://x'));
    await controller.disconnect();
    expect(repo.session.closedWith, 1000);
    expect(controller.status, ConnectionStatus.disconnected);
  });

  test('connection failure is logged', () async {
    repo.failNext = 1;
    await controller.connect(const ConnectionConfig(url: 'ws://x', reconnectAttempts: 3));
    expect(controller.status, ConnectionStatus.disconnected);
    expect(controller.log.last.text, contains('Connection failed'));
  });
}
