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
    ├── requests/
    │   ├── domain/           # SavedRequest, RequestRepository, create/update/rename/duplicate/delete use cases
    │   ├── data/             # JSON model + shared_preferences storage
    │   └── presentation/     # RequestsController, drawer, name/confirm dialogs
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

## Saved requests

Open the drawer (☰) to see saved requests; the open one is highlighted, with a green link
icon while connected. Use the save icon to save (you'll be asked for a name the first time;
later saves overwrite it), or the ⋮ menu for Save as / Rename / Duplicate / Delete. Each
request in the drawer also has Rename, Duplicate and Delete. Tap the title to rename.

Requests (URL, params, headers, message draft and all settings) are stored on the device with
`shared_preferences`, and the last open request is reopened on launch. Switching requests
with unsaved changes asks before discarding them, and disconnects any open connection.
