import 'package:flutter_test/flutter_test.dart';
import 'package:ws_tester/features/ws_tester/domain/entities/connection_config.dart';
import 'package:ws_tester/features/ws_tester/domain/entities/key_value.dart';
import 'package:ws_tester/features/ws_tester/domain/failures/invalid_url_failure.dart';
import 'package:ws_tester/features/ws_tester/domain/usecases/build_connection_uri.dart';

void main() {
  const build = BuildConnectionUri();

  test('rejects non-ws schemes', () {
    expect(() => build(const ConnectionConfig(url: 'https://x.com')), throwsA(isA<InvalidUrlFailure>()));
    expect(() => build(const ConnectionConfig(url: '')), throwsA(isA<InvalidUrlFailure>()));
  });

  test('merges only active params into existing query', () {
    final uri = build(
      const ConnectionConfig(
        url: ' wss://x.com/s?a=1 ',
        params: [
          KeyValue(key: 'b', value: '2'),
          KeyValue(key: 'c', value: '3', enabled: false),
          KeyValue(key: '', value: '4'),
        ],
      ),
    );
    expect(uri.toString(), 'wss://x.com/s?a=1&b=2');
  });

  test('no query when there are no params', () {
    expect(build(const ConnectionConfig(url: 'ws://localhost:8080')).toString(), 'ws://localhost:8080');
  });
}
