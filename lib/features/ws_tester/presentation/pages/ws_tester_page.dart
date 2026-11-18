import 'package:flutter/material.dart';

import '../../../requests/domain/entities/saved_request.dart';
import '../../../requests/presentation/controllers/requests_controller.dart';
import '../../../requests/presentation/widgets/request_dialogs.dart';
import '../../../requests/presentation/widgets/requests_drawer.dart';
import '../../../theme/presentation/controllers/theme_controller.dart';
import '../../../theme/presentation/widgets/theme_mode_selector.dart';
import '../../domain/entities/connection_config.dart';
import '../../domain/entities/connection_status.dart';
import '../controllers/ws_tester_controller.dart';
import '../models/request_form.dart';
import '../widgets/key_value_editor.dart';
import '../widgets/log_panel.dart';
import '../widgets/message_tab.dart';
import '../widgets/settings_tab.dart';
import '../widgets/status_chip.dart';

class WsTesterPage extends StatefulWidget {
  const WsTesterPage({
    super.key,
    required this.createController,
    required this.themeController,
    required this.requestsController,
  });

  final WsTesterController Function() createController;
  final ThemeController themeController;
  final RequestsController requestsController;

  @override
  State<WsTesterPage> createState() => _WsTesterPageState();
}

class _WsTesterPageState extends State<WsTesterPage> {
  late final WsTesterController _controller = widget.createController();
  RequestsController get _requests => widget.requestsController;

  final _form = RequestForm();
  final _scroll = ScrollController();
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  /// Form contents as last loaded/saved, used to detect unsaved changes.
  late ({ConnectionConfig config, String message}) _baseline;

  int _lastLogLength = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_scrollToBottomOnNewLog);
    final active = _requests.active;
    if (active != null) _form.load(active.config, active.message);
    _baseline = _snapshot();
  }

  ({ConnectionConfig config, String message}) _snapshot() => (config: _form.toConfig(), message: _form.message.text);

  bool get _isDirty {
    final now = _snapshot();
    return now.config != _baseline.config || now.message != _baseline.message;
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

  @override
  void dispose() {
    _controller
      ..removeListener(_scrollToBottomOnNewLog)
      ..dispose();
    _form.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // ---------- saved requests ----------

  void _toast(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 2)));
  }

  String _suggestedName() {
    final host = Uri.tryParse(_form.url.text.trim())?.host ?? '';
    return host.isEmpty ? 'New request' : host;
  }

  Future<void> _save() async {
    if (_requests.active == null) return _saveNew();
    final saved = await _requests.saveActive(_form.toConfig(), _form.message.text);
    if (!mounted || saved == null) return;
    setState(() => _baseline = _snapshot());
    _toast('Saved "${saved.name}"');
  }

  /// Saves the unsaved request under a name the user picks.
  Future<void> _saveNew() async {
    final name = await showRequestNameDialog(context, title: 'Save request', initialName: _suggestedName());
    if (name == null || !mounted) return;
    final saved = await _requests.saveAs(name, _form.toConfig(), _form.message.text);
    if (!mounted) return;
    setState(() => _baseline = _snapshot());
    _toast('Saved "${saved.name}"');
  }

  Future<void> _rename(SavedRequest request) async {
    final name = await showRequestNameDialog(
      context,
      title: 'Rename request',
      initialName: request.name,
      confirmLabel: 'Rename',
    );
    if (name == null || name == request.name) return;
    await _requests.rename(request, name);
  }

  Future<void> _duplicate(SavedRequest request) async {
    final copy = await _requests.duplicate(request);
    if (mounted) _toast('Created "${copy.name}"');
  }

  Future<void> _delete(SavedRequest request) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete request?',
      message: '"${request.name}" will be permanently removed from this device.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok) return;
    final wasActive = request.id == _requests.activeId;
    await _requests.delete(request);
    if (!mounted) return;
    if (wasActive) {
      // The editor keeps its contents, now as an unsaved request.
      setState(() => _baseline = _blankSnapshot());
    }
    _toast('Deleted "${request.name}"');
  }

  ({ConnectionConfig config, String message}) _blankSnapshot() {
    final blank = RequestForm();
    final snap = (config: blank.toConfig(), message: blank.message.text);
    blank.dispose();
    return snap;
  }

  /// Opens [request] in the editor, or a blank request when null.
  Future<void> _open(SavedRequest? request) async {
    if (request != null && request.id == _requests.activeId) return;
    if (_isDirty) {
      final discard = await showConfirmDialog(
        context,
        title: 'Discard unsaved changes?',
        message: 'Changes to the current request have not been saved.',
        confirmLabel: 'Discard',
        destructive: true,
      );
      if (!discard || !mounted) return;
    }
    if (_controller.status != ConnectionStatus.disconnected) await _controller.disconnect();
    if (!mounted) return;
    _controller.clearLog();
    setState(() {
      if (request == null) {
        _form.reset();
      } else {
        _form.load(request.config, request.message);
      }
      _baseline = _snapshot();
    });
    await _requests.select(request);
  }

  void _onRequestAction(SavedRequest request, RequestAction action) {
    switch (action) {
      case RequestAction.rename:
        _rename(request);
      case RequestAction.duplicate:
        _duplicate(request);
      case RequestAction.delete:
        _delete(request);
    }
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_controller, _requests]),
      builder: (context, _) {
        final connected = _controller.isConnected;
        final active = _requests.active;
        return DefaultTabController(
          length: 4,
          child: Scaffold(
            key: _scaffoldKey,
            drawer: RequestsDrawer(
              controller: _requests,
              isLive: _controller.status != ConnectionStatus.disconnected,
              onNew: () {
                _scaffoldKey.currentState?.closeDrawer();
                _open(null);
              },
              onSelect: (r) {
                _scaffoldKey.currentState?.closeDrawer();
                _open(r);
              },
              onAction: _onRequestAction,
              footer: ThemeModeSelector(controller: widget.themeController),
            ),
            appBar: AppBar(
              title: Tooltip(
                message: active == null ? 'Save request' : 'Rename request',
                child: InkWell(
                  borderRadius: BorderRadius.circular(4),
                  onTap: active == null ? _saveNew : () => _rename(active),
                  child: Text(
                    active?.name ?? 'Untitled request',
                    overflow: TextOverflow.ellipsis,
                    style: active == null ? const TextStyle(fontStyle: FontStyle.italic) : null,
                  ),
                ),
              ),
              actions: [
                StatusChip(status: _controller.status),
                IconButton(tooltip: 'Save', icon: const Icon(Icons.save_outlined), onPressed: _save),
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
                        KeyValueEditor(items: _form.params, onChanged: () => setState(() {})),
                        KeyValueEditor(items: _form.headers, onChanged: () => setState(() {})),
                        MessageTab(
                          controller: _form.message,
                          onSend: connected ? () => _controller.send(_form.message.text) : null,
                        ),
                        SettingsTab(form: _form.settings, onChanged: () => setState(() {})),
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
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _form.url,
            builder: (context, value, _) {
              final editable = _controller.status == ConnectionStatus.disconnected;
              return TextField(
                controller: _form.url,
                enabled: editable,
                decoration: InputDecoration(
                  hintText: 'Enter URL, e.g. wss://echo.websocket.org',
                  border: const OutlineInputBorder(),
                  isDense: true,
                  suffixIcon: editable && value.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear URL',
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: _form.url.clear,
                        )
                      : null,
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: connected || connecting ? _controller.disconnect : () => _controller.connect(_form.toConfig()),
          style: connected || connecting
              ? FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError)
              : null,
          child: Text(connected ? 'Disconnect' : (connecting ? 'Cancel' : 'Connect')),
        ),
      ],
    );
  }
}
