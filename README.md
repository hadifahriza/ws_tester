# ws_tester

A Postman-style WebSocket tester built with Flutter.

## Architecture

Feature-first clean architecture. Dependencies point inward: `presentation → domain ← data`.
The domain layer is plain Dart: no Flutter imports, and only `equatable` as a package.

```
lib/
├── main.dart                 # bootstraps AppDependencies, runs the app
├── app.dart                  # MaterialApp, light/dark themes
├── core/
│   ├── di/injection.dart     # composition root (wires data → domain → presentation)
│   ├── domain/               # Failure base class, Clock, IdGenerator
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
        └── presentation/     # ThemeController, ThemeModeSelector (System / Light / Dark)
```

### Conventions

- **Entities** extend `Equatable`; collections inside them are compared by value.
- **Use cases**: one class per file, a `call` method, `const` constructor taking dependencies
  positionally (repository first, then `IdGenerator` / `Clock` when needed).
- **Presentation talks only to use cases**, never to repositories, even when a use case just
  forwards the call.
- **Errors**: expected failures extend `core/domain/failure.dart` and are thrown; controllers
  catch them and show `failure.message`.
- **Data sources** expose an `async` API even when the backing store is synchronous.
- **Wiring** happens only in `core/di/injection.dart`.

## Theme

Use the Theme switch at the bottom of the drawer to pick System, Light or Dark. The choice is saved with
`shared_preferences` and restored on launch.

## Tests

```
flutter test
```

## Saved requests

Open the drawer (☰) to see saved requests; the open one is highlighted, with a green link
icon while connected. Use the save icon to save (you'll be asked for a name the first time;
later saves overwrite it). Each
request in the drawer has Rename, Duplicate and Delete in its menu. Tap the title to rename.

Requests (URL, params, headers, message draft and all settings) are stored on the device with
`shared_preferences`, and the last open request is reopened on launch. Switching requests
with unsaved changes asks before discarding them, disconnects any open connection, and
clears the message log.
