import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ws_tester/app.dart';
import 'package:ws_tester/core/di/injection.dart';

Finder _urlField() =>
    find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText?.startsWith('Enter URL') == true);

String _url(WidgetTester t) => t.widget<TextField>(_urlField()).controller!.text;

Future<void> _openDrawer(WidgetTester t) async {
  await t.tap(find.byTooltip('Open navigation menu'));
  await t.pumpAndSettle();
}

Future<void> _drawerAction(WidgetTester t, String requestName, String action) async {
  final tile = find.ancestor(
    of: find.descendant(of: find.byType(Drawer), matching: find.text(requestName)),
    matching: find.byType(ListTile),
  );
  await t.tap(find.descendant(of: tile.first, matching: find.byTooltip('Request actions')));
  await t.pumpAndSettle();
  await t.tap(find.text(action).last);
  await t.pumpAndSettle();
}

Future<void> _start(WidgetTester t) async {
  final deps = await AppDependencies.init();
  await t.pumpWidget(WsTesterApp(dependencies: deps));
  await t.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('save, list, switch, rename, duplicate, delete, restore on restart', (t) async {
    t.view.physicalSize = const Size(1200, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);

    await _start(t);
    expect(find.text('Untitled request'), findsOneWidget);

    // Save a new request with a user-chosen name.
    await t.enterText(_urlField(), 'wss://alpha.example');
    await t.tap(find.byTooltip('Save'));
    await t.pumpAndSettle();
    expect(find.text('Save request'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'alpha.example'), findsOneWidget); // suggested from host
    await t.enterText(find.widgetWithText(TextField, 'alpha.example'), 'Alpha');
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Alpha')), findsOneWidget);

    // New request from the drawer resets the form.
    await _openDrawer(t);
    expect(find.descendant(of: find.byType(Drawer), matching: find.text('Alpha')), findsOneWidget);
    await t.tap(find.text('New'));
    await t.pumpAndSettle();
    expect(_url(t), 'wss://echo.websocket.org');
    await t.enterText(_urlField(), 'wss://beta.example');
    await t.tap(find.byTooltip('Save'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).last, 'Beta');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();

    // Clear button empties the URL field.
    await t.tap(find.byTooltip('Clear URL'));
    await t.pump();
    expect(_url(t), isEmpty);
    expect(find.byTooltip('Clear URL'), findsNothing);

    // Produce a log line, then check that switching clears it.
    await t.tap(find.widgetWithText(FilledButton, 'Connect'));
    await t.pumpAndSettle();
    expect(find.text('Messages (1)'), findsOneWidget);

    // Switching loads the saved URL (discarding the cleared URL) and clears messages.
    await _openDrawer(t);
    await t.tap(find.descendant(of: find.byType(Drawer), matching: find.text('Alpha')));
    await t.pumpAndSettle();
    await t.tap(find.text('Discard'));
    await t.pumpAndSettle();
    expect(_url(t), 'wss://alpha.example');
    expect(find.text('Messages (0)'), findsOneWidget);

    // Unsaved edits prompt before switching; cancel keeps them.
    await t.enterText(_urlField(), 'wss://alpha-edited.example');
    await _openDrawer(t);
    await t.tap(find.descendant(of: find.byType(Drawer), matching: find.text('Beta')));
    await t.pumpAndSettle();
    expect(find.text('Discard unsaved changes?'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(_url(t), 'wss://alpha-edited.example');

    // Save overwrites the active request without asking for a name.
    await t.tap(find.byTooltip('Save'));
    await t.pumpAndSettle();
    expect(find.text('Save request'), findsNothing);

    // Rename via drawer.
    await _openDrawer(t);
    await _drawerAction(t, 'Alpha', 'Rename');
    await t.enterText(find.byType(TextField).last, 'Alpha Prod');
    await t.tap(find.widgetWithText(FilledButton, 'Rename'));
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byType(Drawer), matching: find.text('Alpha Prod')), findsOneWidget);

    // Duplicate.
    await _drawerAction(t, 'Alpha Prod', 'Duplicate');
    expect(find.descendant(of: find.byType(Drawer), matching: find.text('Alpha Prod (copy)')), findsOneWidget);

    // Delete (with confirmation).
    await _drawerAction(t, 'Beta', 'Delete');
    expect(find.text('Delete request?'), findsOneWidget);
    await t.tap(find.widgetWithText(FilledButton, 'Delete'));
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byType(Drawer), matching: find.text('Beta')), findsNothing);

    // Restart: active request and its contents are restored.
    await t.pumpWidget(const SizedBox());
    await _start(t);
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Alpha Prod')), findsOneWidget);
    expect(_url(t), 'wss://alpha-edited.example');
    await _openDrawer(t);
    expect(find.descendant(of: find.byType(Drawer), matching: find.byType(ListTile)).evaluate().length, 2);
  });
}
