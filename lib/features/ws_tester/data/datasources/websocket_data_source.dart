import 'dart:io';

import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Thin wrapper over `web_socket_channel` so the repository can be tested with a fake.
abstract interface class WebSocketDataSource {
  Future<WebSocketChannel> open(
    Uri uri, {
    Map<String, String>? headers,
    List<String>? protocols,
    Duration? pingInterval,
    bool verifyCertificate = true,
    Duration? connectTimeout,
  });
}

class IoWebSocketDataSource implements WebSocketDataSource {
  const IoWebSocketDataSource();

  @override
  Future<WebSocketChannel> open(
    Uri uri, {
    Map<String, String>? headers,
    List<String>? protocols,
    Duration? pingInterval,
    bool verifyCertificate = true,
    Duration? connectTimeout,
  }) async {
    final channel = IOWebSocketChannel.connect(
      uri,
      headers: headers,
      protocols: protocols,
      pingInterval: pingInterval,
      connectTimeout: connectTimeout,
      customClient: verifyCertificate ? null : (HttpClient()..badCertificateCallback = (_, _, _) => true),
    );
    await channel.ready;
    return channel;
  }
}
