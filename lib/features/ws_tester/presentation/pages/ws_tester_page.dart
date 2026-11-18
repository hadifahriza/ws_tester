import 'package:flutter/material.dart';

import '../../../theme/presentation/controllers/theme_controller.dart';
import '../../../theme/presentation/widgets/theme_mode_button.dart';
import '../../domain/entities/connection_config.dart';
import '../../domain/entities/connection_status.dart';
import '../controllers/ws_tester_controller.dart';
import '../models/connection_settings_form.dart';
import '../models/key_value_row.dart';
import '../widgets/key_value_editor.dart';
import '../widgets/log_panel.dart';
import '../widgets/message_tab.dart';
import '../widgets/settings_tab.dart';
import '../widgets/status_chip.dart';

class WsTesterPage extends StatefulWidget {
  const WsTesterPage({super.key, required this.createController, required this.themeController});

  final WsTesterController Function() createController;
  final ThemeController themeController;

  @override
  State<WsTesterPage> createState() => _WsTesterPageState();
}

class _WsTesterPageState extends State<WsTesterPage> {
  late final WsTesterController _controller = widget.createController();

  final _url = TextEditingController(text: 'wss://echo.websocket.org');
  final _message = TextEditingController();
  final _settings = ConnectionSettingsForm();
  final List<KeyValueRow> _params = [KeyValueRow()];
  final List<KeyValueRow> _headers = [KeyValueRow()];
  final _scroll = ScrollController();

  int _lastLogLength = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_scrollToBottomOnNewLog);
  }

  void _scrollToBottomOnNewLog() {
    final length = _controller.log.length;
    if (length > _lastLogLength) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
      });
    }
    _lastLogLength = length;
  }

  ConnectionConfig _config() {
    return ConnectionConfig(
      url: _url.text,
      params: _params.map((r) => r.toEntity()).toList(),
      headers: _headers.map((r) => r.toEntity()).toList(),
      protocols: _settings.protocolList,
      pingInterval: _settings.pingInterval,
      verifyCertificate: _settings.verifyCertificate,
      handshakeTimeout: _settings.handshakeTimeout,
      reconnectAttempts: _settings.reconnectAttemptCount,
      reconnectInterval: _settings.reconnectInterval,
      maxMessageSizeMb: _settings.maxMessageSize,
    );
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_scrollToBottomOnNewLog)
      ..dispose();
    for (final c in [_url, _message]) {
      c.dispose();
    }
    for (final r in [..._params, ..._headers]) {
      r.dispose();
    }
    _settings.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final connected = _controller.isConnected;
        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('WebSocket Request'),
              actions: [
                StatusChip(status: _controller.status),
                ThemeModeButton(controller: widget.themeController),
                const SizedBox(width: 4),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  _urlBar(context),
                  const SizedBox(height: 8),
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
                        KeyValueEditor(items: _params, onChanged: () => setState(() {})),
                        KeyValueEditor(items: _headers, onChanged: () => setState(() {})),
                        MessageTab(
                          controller: _message,
                          onSend: connected ? () => _controller.send(_message.text) : null,
                        ),
                        SettingsTab(form: _settings, onChanged: () => setState(() {})),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: LogPanel(entries: _controller.log, scrollController: _scroll, onClear: _controller.clearLog),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _urlBar(BuildContext context) {
    final connected = _controller.isConnected;
    final connecting = _controller.isConnecting;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        const Chip(label: Text('URL')),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: _url,
            enabled: _controller.status == ConnectionStatus.disconnected,
            decoration: const InputDecoration(
              hintText: 'Enter URL, e.g. wss://echo.websocket.org',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: connected || connecting ? _controller.disconnect : () => _controller.connect(_config()),
          style: connected || connecting
              ? FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError)
              : null,
          child: Text(connected ? 'Disconnect' : (connecting ? 'Cancel' : 'Connect')),
        ),
      ],
    );
  }
}
