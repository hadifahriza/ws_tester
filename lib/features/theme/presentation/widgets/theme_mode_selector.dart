import 'package:flutter/material.dart';

import '../../domain/entities/app_theme_mode.dart';
import '../controllers/theme_controller.dart';

/// System / Light / Dark segmented switch.
class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({super.key, required this.controller});

  final ThemeController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Row(
        children: [
          Text('Theme', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(width: 12),
          Expanded(
            child: SegmentedButton<AppThemeMode>(
              showSelectedIcon: false,
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
              segments: const [
                ButtonSegment(value: AppThemeMode.system, icon: Icon(Icons.brightness_auto), tooltip: 'System'),
                ButtonSegment(value: AppThemeMode.light, icon: Icon(Icons.light_mode), tooltip: 'Light'),
                ButtonSegment(value: AppThemeMode.dark, icon: Icon(Icons.dark_mode), tooltip: 'Dark'),
              ],
              selected: {controller.mode},
              onSelectionChanged: (s) => controller.setMode(s.first),
            ),
          ),
        ],
      ),
    );
  }
}
