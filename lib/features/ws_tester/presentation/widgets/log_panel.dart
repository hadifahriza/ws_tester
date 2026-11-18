import 'package:flutter/material.dart';

import '../../domain/entities/log_entry.dart';
import 'log_tile.dart';

class LogPanel extends StatelessWidget {
  const LogPanel({super.key, required this.entries, required this.scrollController, required this.onClear});

  final List<LogEntry> entries;
  final ScrollController scrollController;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Text('Messages (${entries.length})', style: theme.textTheme.titleSmall),
              const Spacer(),
              TextButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Clear'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: theme.dividerColor),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListView.separated(
              controller: scrollController,
              itemCount: entries.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, i) => LogTile(entry: entries[i]),
            ),
          ),
        ),
      ],
    );
  }
}
