import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/saved_request.dart';
import '../controllers/requests_controller.dart';

enum RequestAction { rename, duplicate, delete }

/// Drawer listing saved requests, with the active one highlighted.
class RequestsDrawer extends StatelessWidget {
  const RequestsDrawer({
    super.key,
    required this.controller,
    required this.isLive,
    required this.onSelect,
    required this.onNew,
    required this.onAction,
    this.footer,
  });

  final RequestsController controller;

  /// Whether the active request currently has an open (or opening) connection.
  final bool isLive;
  final ValueChanged<SavedRequest> onSelect;
  final VoidCallback onNew;
  final void Function(SavedRequest request, RequestAction action) onAction;

  /// Pinned to the bottom of the drawer (e.g. app preferences).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Drawer(
      child: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final requests = controller.requests;
            final unsavedActive = controller.active == null;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
                  child: Row(
                    children: [
                      Expanded(child: Text('Requests', style: theme.textTheme.titleLarge)),
                      FilledButton.tonalIcon(
                        onPressed: onNew,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('New'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                if (unsavedActive)
                  ListTile(
                    selected: true,
                    leading: _LiveIcon(live: isLive),
                    title: const Text('Untitled request', style: TextStyle(fontStyle: FontStyle.italic)),
                    subtitle: const Text('Unsaved'),
                  ),
                Expanded(
                  child: requests.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'No saved requests yet.\nUse the save button to keep the current request.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        )
                      : ListView.builder(
                          itemCount: requests.length,
                          itemBuilder: (context, i) {
                            final r = requests[i];
                            final selected = r.id == controller.activeId;
                            return ListTile(
                              key: ValueKey(r.id),
                              selected: selected,
                              leading: _LiveIcon(live: selected && isLive),
                              title: Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                              subtitle: Text(r.config.url, maxLines: 1, overflow: TextOverflow.ellipsis),
                              onTap: () => onSelect(r),
                              trailing: PopupMenuButton<RequestAction>(
                                tooltip: 'Request actions',
                                onSelected: (a) => onAction(r, a),
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: RequestAction.rename,
                                    child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Rename')),
                                  ),
                                  PopupMenuItem(
                                    value: RequestAction.duplicate,
                                    child: ListTile(leading: Icon(Icons.copy_outlined), title: Text('Duplicate')),
                                  ),
                                  PopupMenuItem(
                                    value: RequestAction.delete,
                                    child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Delete')),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                if (footer case final footer?) ...[
                  const Divider(height: 1),
                  Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 12), child: footer),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LiveIcon extends StatelessWidget {
  const _LiveIcon({required this.live});
  final bool live;

  @override
  Widget build(BuildContext context) {
    return Icon(
      live ? Icons.link : Icons.cable,
      color: live ? StatusColors.of(context).connected : null,
      semanticLabel: live ? 'Connected' : null,
    );
  }
}
