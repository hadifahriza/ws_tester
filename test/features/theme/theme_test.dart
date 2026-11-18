import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ws_tester/app.dart';
import 'package:ws_tester/core/di/injection.dart';
import 'package:ws_tester/features/theme/data/datasources/theme_local_data_source.dart';
import 'package:ws_tester/features/theme/data/repositories/theme_repository_impl.dart';
import 'package:ws_tester/features/theme/domain/entities/app_theme_mode.dart';

void main() {
  test('repository round-trips and defaults to system', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = ThemeRepositoryImpl(SharedPrefsThemeDataSource(await SharedPreferences.getInstance()));
    expect(await repo.getThemeMode(), AppThemeMode.system);
    await repo.saveThemeMode(AppThemeMode.dark);
    expect(await repo.getThemeMode(), AppThemeMode.dark);
  });

  testWidgets('drawer theme selector changes and persists theme mode', (tester) async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'light'});
    final deps = await AppDependencies.init();
    await tester.pumpWidget(WsTesterApp(dependencies: deps));

    MaterialApp app() => tester.widget(find.byType(MaterialApp));
    expect(app().themeMode, ThemeMode.light);

    // Not in the app bar any more.
    expect(find.descendant(of: find.byType(AppBar), matching: find.byIcon(Icons.light_mode)), findsNothing);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(Drawer), matching: find.byIcon(Icons.dark_mode)));
    await tester.pumpAndSettle();

    expect(app().themeMode, ThemeMode.dark);
    expect((await SharedPreferences.getInstance()).getString('theme_mode'), 'dark');
  });
}
