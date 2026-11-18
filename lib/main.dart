import 'dart:async';

import 'package:flutter/material.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

void main() => runApp(const WsTesterApp());

class WsTesterApp extends StatelessWidget {
  const WsTesterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WebSocket Tester',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFFF6C37), // Postman-like orange
        useMaterial3: true,
      ),
      home: const WsTesterPage(),
    );
  }
}

/// One row in the Params / Headers tables.
class KV {
  bool enabled = true;
  final TextEditingController key = TextEditingController();
  final TextEditingController value = TextEditingController();
}

enum Dir { sent, received, system }

class LogEntry {
  LogEntry(this.dir, this.text) : time = DateTime.now();
  final Dir dir;
  final String text;
  final DateTime time;
}

enum WsStatus { disconnected, connecting, connected }

class WsTesterPage extends StatefulWidget {
  const WsTesterPage({super.key});

  @override
  State<WsTesterPage> createState() => _WsTesterPageState();
}

class _WsTesterPageState extends State<WsTesterPage> {
  final _url = TextEditingController(text: 'wss://echo.websocket.org');
  final _message = TextEditingController();
  final _protocols = TextEditingController();
  final _pingSeconds = TextEditingController(text: '0');

  final List<KV> _params = [KV()];
  final List<KV> _headers = [KV()];
  final List<LogEntry> _log = [];
  final _scroll = ScrollController();

  WebSocketChannel? _channel;
  StreamSubscription? _sub;
  WsStatus _status = WsStatus.disconnected;

  // ---------- connection ----------

  Uri? _buildUri() {
    final raw = _url.text.trim();
    final parsed = Uri.tryParse(raw);
    if (parsed == null || !(parsed.scheme == 'ws' || parsed.scheme == 'wss')) {
      _addLog(Dir.system, 'Invalid URL. It must start with ws:// or wss://');
      return null;
    }
    final query = {...parsed.queryParameters};
    for (final p in _params.where((p) => p.enabled && p.key.text.isNotEmpty)) {
      query[p.key.text] = p.value.text;
    }
    return parsed.replace(queryParameters: query.isEmpty ? null : query);
  }

  Future<void> _connect() async {
    final uri = _buildUri();
    if (uri == null) return;

    final headers = <String, dynamic>{
      for (final h in _headers.where((h) => h.enabled && h.key.text.isNotEmpty)) h.key.text: h.value.text,
    };
    final protocols = _protocols.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final ping = int.tryParse(_pingSeconds.text) ?? 0;

    setState(() => _status = WsStatus.connecting);
    _addLog(Dir.system, 'Connecting to $uri ...');

    try {
      final channel = IOWebSocketChannel.connect(
        uri,
        headers: headers.isEmpty ? null : headers,
        protocols: protocols.isEmpty ? null : protocols,
        pingInterval: ping > 0 ? Duration(seconds: ping) : null,
      );
      await channel.ready;
      _channel = channel;
      _sub = channel.stream.listen(
        (data) => _addLog(Dir.received, data.toString()),
        onError: (e) => _addLog(Dir.system, 'Error: $e'),
        onDone: () {
          _addLog(Dir.system, 'Disconnected (code: ${channel.closeCode}, reason: ${channel.closeReason ?? "-"})');
          if (mounted) setState(() => _status = WsStatus.disconnected);
          _channel = null;
        },
      );
      if (mounted) setState(() => _status = WsStatus.connected);
      _addLog(Dir.system, 'Connected');
    } catch (e) {
      _addLog(Dir.system, 'Connection failed: $e');
      if (mounted) setState(() => _status = WsStatus.disconnected);
    }
  }

  Future<void> _disconnect() async {
    await _sub?.cancel();
    await _channel?.sink.close(1000, 'Client closed');
    _channel = null;
    _addLog(Dir.system, 'Disconnected (client closed)');
    if (mounted) setState(() => _status = WsStatus.disconnected);
  }

  void _send() {
    final text = _message.text;
    if (_channel == null || text.isEmpty) return;
    _channel!.sink.add(text);
    _addLog(Dir.sent, text);
  }

  void _addLog(Dir dir, String text) {
    if (!mounted) return;
    setState(() => _log.add(LogEntry(dir, text)));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _channel?.sink.close();
    super.dispose();
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    final connected = _status == WsStatus.connected;
    final connecting = _status == WsStatus.connecting;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('WebSocket Request'),
          actions: [_StatusChip(status: _status)],
        ),
        body: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // URL bar
              Row(
                children: [
                  const Chip(label: Text('URL')),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _url,
                      enabled: _status == WsStatus.disconnected,
                      decoration: const InputDecoration(
                        hintText: 'Enter URL, e.g. wss://echo.websocket.org',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: connecting ? null : (connected ? _disconnect : _connect),
                    style: connected ? FilledButton.styleFrom(backgroundColor: Colors.red) : null,
                    child: Text(connected ? 'Disconnect' : (connecting ? '...' : 'Connect')),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Tabs
              const TabBar(
                tabs: [
                  Tab(text: 'Params'),
                  Tab(text: 'Headers'),
                  Tab(text: 'Message'),
                  Tab(text: 'Settings'),
                ],
              ),
              SizedBox(
                height: 230,
                child: TabBarView(
                  children: [
                    _KVEditor(items: _params, onChanged: () => setState(() {})),
                    _KVEditor(items: _headers, onChanged: () => setState(() {})),
                    _messageTab(connected),
                    _settingsTab(),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Log header
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Text('Messages (${_log.length})', style: Theme.of(context).textTheme.titleSmall),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => setState(_log.clear),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Clear'),
                    ),
                  ],
                ),
              ),

              // Log
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Theme.of(context).dividerColor),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.separated(
                    controller: _scroll,
                    itemCount: _log.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) => _LogTile(entry: _log[i]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _messageTab(bool connected) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          Expanded(
            child: TextField(
              controller: _message,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              decoration: const InputDecoration(
                hintText: 'Type a message (text or JSON)',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: connected ? _send : null,
              icon: const Icon(Icons.send, size: 18),
              label: const Text('Send'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsTab() {
    return ListView(
      padding: const EdgeInsets.only(top: 12),
      children: [
        TextField(
          controller: _protocols,
          decoration: const InputDecoration(
            labelText: 'Subprotocols (comma separated)',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _pingSeconds,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Ping interval (seconds, 0 = off)',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
      ],
    );
  }
}

class _KVEditor extends StatelessWidget {
  const _KVEditor({required this.items, required this.onChanged});

  final List<KV> items;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: 8),
      children: [
        for (final item in items)
          Row(
            children: [
              Checkbox(
                value: item.enabled,
                onChanged: (v) {
                  item.enabled = v ?? true;
                  onChanged();
                },
              ),
              Expanded(
                child: TextField(
                  controller: item.key,
                  decoration: const InputDecoration(hintText: 'Key', isDense: true, border: InputBorder.none),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: item.value,
                  decoration: const InputDecoration(hintText: 'Value', isDense: true, border: InputBorder.none),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () {
                  if (items.length > 1) {
                    items.remove(item);
                  } else {
                    item.key.clear();
                    item.value.clear();
                  }
                  onChanged();
                },
              ),
            ],
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () {
              items.add(KV());
              onChanged();
            },
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add row'),
          ),
        ),
      ],
    );
  }
}

class _LogTile extends StatelessWidget {
  const _LogTile({required this.entry});

  final LogEntry entry;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (entry.dir) {
      Dir.sent => (Icons.arrow_upward, Colors.green),
      Dir.received => (Icons.arrow_downward, Colors.blue),
      Dir.system => (Icons.info_outline, Colors.grey),
    };
    final t = entry.time;
    String two(int n) => n.toString().padLeft(2, '0');

    return ListTile(
      dense: true,
      leading: Icon(icon, color: color, size: 20),
      title: SelectableText(entry.text, style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
      trailing: Text('${two(t.hour)}:${two(t.minute)}:${two(t.second)}', style: Theme.of(context).textTheme.bodySmall),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final WsStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      WsStatus.connected => ('Connected', Colors.green),
      WsStatus.connecting => ('Connecting', Colors.orange),
      WsStatus.disconnected => ('Disconnected', Colors.grey),
    };
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Row(
        children: [
          Icon(Icons.circle, size: 10, color: color),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
    );
  }
}
