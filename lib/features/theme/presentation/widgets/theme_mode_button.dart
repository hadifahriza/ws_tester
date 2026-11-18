import 'package:flutter/material.dart';

import '../../domain/entities/app_theme_mode.dart';
import '../controllers/theme_controller.dart';

/// App-bar action that switches between system, light and dark themes.
class ThemeModeButton extends StatelessWidget {
  const ThemeModeButton({super.key, required this.controller});

  final ThemeController controller;

  static IconData _icon(AppThemeMode mode) => switch (mode) {
    AppThemeMode.system => Icons.brightness_auto,
    AppThemeMode.light => Icons.light_mode,
    AppThemeMode.dark => Icons.dark_mode,
  };

  static String _label(AppThemeMode mode) => switch (mode) {
    AppThemeMode.system => 'System',
    AppThemeMode.light => 'Light',
    AppThemeMode.dark => 'Dark',
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => PopupMenuButton<AppThemeMode>(
        tooltip: 'Theme: ${_label(controller.mode)}',
        icon: Icon(_icon(controller.mode)),
        initialValue: controller.mode,
        onSelected: controller.setMode,
        itemBuilder: (_) => [
          for (final mode in AppThemeMode.values)
            PopupMenuItem(
              value: mode,
              child: Row(
                children: [
                  Icon(_icon(mode), size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Text(_label(mode))),
                  if (mode == controller.mode) const Icon(Icons.check, size: 18),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
