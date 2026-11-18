import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/connection_status.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final ConnectionStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = StatusColors.of(context);
    final (label, color) = switch (status) {
      ConnectionStatus.connected => ('Connected', colors.connected),
      ConnectionStatus.connecting => ('Connecting', colors.connecting),
      ConnectionStatus.disconnected => ('Disconnected', colors.disconnected),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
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
