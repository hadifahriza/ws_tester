# ws_tester

A Postman-style WebSocket tester built with Flutter.

## Architecture

Feature-first clean architecture. Dependencies point inward: `presentation → domain ← data`.
The domain layer is plain Dart (no Flutter or package imports).

```
lib/
├── main.dart                 # bootstraps AppDependencies, runs the app
├── app.dart                  # MaterialApp, light/dark themes
├── core/
│   ├── di/injection.dart     # composition root (wires data → domain → presentation)
│   └── theme/app_theme.dart  # light & dark ThemeData
└── features/
    ├── ws_tester/
    │   ├── domain/           # entities, failures, repository interfaces, use cases
    │   ├── data/             # web_socket_channel data source + repository impl
    │   └── presentation/     # WsTesterController (ChangeNotifier), page, widgets
    └── theme/
        ├── domain/           # AppThemeMode, ThemeRepository, Get/SaveThemeMode
        ├── data/             # shared_preferences data source + repository impl
        └── presentation/     # ThemeController, ThemeModeButton (System / Light / Dark)
```

## Theme

Use the icon in the app bar to pick System, Light or Dark. The choice is saved with
`shared_preferences` and restored on launch.

## Tests

```
flutter test
```
