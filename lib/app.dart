import 'package:flutter/material.dart';

import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'features/ws_tester/presentation/pages/ws_tester_page.dart';

class WsTesterApp extends StatelessWidget {
  const WsTesterApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    final themeController = dependencies.themeController;
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) => MaterialApp(
        title: 'WebSocket Tester',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeController.themeMode,
        home: WsTesterPage(
          createController: dependencies.createWsTesterController,
          themeController: themeController,
          requestsController: dependencies.requestsController,
        ),
      ),
    );
  }
}
