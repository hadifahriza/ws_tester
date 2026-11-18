import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ws_tester/features/requests/data/datasources/request_local_data_source.dart';
import 'package:ws_tester/features/requests/data/repositories/request_repository_impl.dart';
import 'package:ws_tester/core/domain/clock.dart';
import 'package:ws_tester/core/domain/id_generator.dart';
import 'package:ws_tester/features/requests/domain/failures/invalid_request_name_failure.dart';
import 'package:ws_tester/features/requests/domain/usecases/create_request.dart';
import 'package:ws_tester/features/requests/domain/usecases/delete_request.dart';
import 'package:ws_tester/features/requests/domain/usecases/duplicate_request.dart';
import 'package:ws_tester/features/requests/domain/usecases/rename_request.dart';
import 'package:ws_tester/features/requests/domain/usecases/update_request.dart';
import 'package:ws_tester/features/ws_tester/domain/entities/connection_config.dart';
import 'package:ws_tester/features/ws_tester/domain/entities/key_value.dart';

const _fullConfig = ConnectionConfig(
  url: 'wss://example.com/ws?x=1',
  params: [
    KeyValue(key: 'a', value: '1'),
    KeyValue(key: 'b', value: '2', enabled: false),
  ],
  headers: [KeyValue(key: 'Authorization', value: 'Bearer t')],
  protocols: ['chat', ' v2'],
  pingInterval: Duration(seconds: 15),
  verifyCertificate: true,
  handshakeTimeout: Duration(milliseconds: 3000),
  reconnectAttempts: 4,
  reconnectInterval: Duration(milliseconds: 2500),
  maxMessageSizeMb: 0,
);

void main() {
  late RequestRepositoryImpl repo;
  late _SeqIds ids;
  const clock = _FixedClock();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repo = RequestRepositoryImpl(SharedPrefsRequestDataSource(await SharedPreferences.getInstance()));
    ids = _SeqIds();
  });

  CreateRequest create() => CreateRequest(repo, ids, clock);

  test('create persists the full config and message', () async {
    final created = await create()(name: '  My API  ', config: _fullConfig, message: '{"hi":1}');
    expect(created.name, 'My API');

    // Fresh repository instance reads back from storage.
    final reread = RequestRepositoryImpl(SharedPrefsRequestDataSource(await SharedPreferences.getInstance()));
    final all = await reread.getAll();
    expect(all.single.name, 'My API');
    expect(all.single.message, '{"hi":1}');
    expect(all.single.config, _fullConfig);
  });

  test('empty names are rejected on create and rename', () async {
    expect(() => create()(name: '   ', config: _fullConfig), throwsA(isA<InvalidRequestNameFailure>()));
    final r = await create()(name: 'x', config: _fullConfig);
    expect(() => RenameRequest(repo, clock)(r, ''), throwsA(isA<InvalidRequestNameFailure>()));
  });

  test('update and rename replace in place', () async {
    final a = await create()(name: 'A', config: _fullConfig);
    await create()(name: 'B', config: _fullConfig);
    await UpdateRequest(repo, clock)(
      a,
      config: const ConnectionConfig(url: 'ws://new'),
      message: 'm',
    );
    final renamed = await RenameRequest(repo, clock)((await repo.getAll()).first, 'A2');
    final all = await repo.getAll();
    expect(all.map((r) => r.name), ['A2', 'B']);
    expect(all.first.config.url, 'ws://new');
    expect(all.first.message, 'm');
    expect(renamed.id, a.id);
  });

  test('duplicate inserts after source with unique copy names', () async {
    final a = await create()(name: 'A', config: _fullConfig);
    await create()(name: 'B', config: _fullConfig);
    final dup = DuplicateRequest(repo, ids, clock);
    final c1 = await dup(a);
    final c2 = await dup(a);
    expect((await repo.getAll()).map((r) => r.name), ['A', 'A (copy 2)', 'A (copy)', 'B']);
    expect(c1.id, isNot(a.id));
    expect(c2.config, a.config);
  });

  test('delete removes the request and clears it as active', () async {
    final a = await create()(name: 'A', config: _fullConfig);
    await repo.setActiveId(a.id);
    await DeleteRequest(repo)(a.id);
    expect(await repo.getAll(), isEmpty);
    expect(await repo.getActiveId(), isNull);
  });

  test('uses injected clock and ids', () async {
    final r = await create()(name: 'A', config: _fullConfig);
    expect(r.id, 'id0');
    expect(r.updatedAt, DateTime.utc(2026, 1, 1));
  });

  test('corrupted storage is ignored instead of crashing', () async {
    SharedPreferences.setMockInitialValues({'saved_requests': 'not json'});
    final broken = RequestRepositoryImpl(SharedPrefsRequestDataSource(await SharedPreferences.getInstance()));
    expect(await broken.getAll(), isEmpty);
  });
}

class _SeqIds implements IdGenerator {
  var _n = 0;

  @override
  String next() => 'id${_n++}';
}

class _FixedClock implements Clock {
  const _FixedClock();

  @override
  DateTime now() => DateTime.utc(2026, 1, 1);
}
