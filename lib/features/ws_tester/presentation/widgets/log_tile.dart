import 'package:flutter/material.dart';

import '../../domain/entities/log_entry.dart';

class LogTile extends StatelessWidget {
  const LogTile({super.key, required this.entry});

  final LogEntry entry;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (icon, color) = switch (entry.direction) {
      LogDirection.sent => (Icons.arrow_upward, dark ? Colors.greenAccent : Colors.green),
      LogDirection.received => (Icons.arrow_downward, dark ? Colors.lightBlueAccent : Colors.blue),
      LogDirection.system => (Icons.info_outline, Theme.of(context).colorScheme.outline),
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
