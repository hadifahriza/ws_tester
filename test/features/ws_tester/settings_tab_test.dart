import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ws_tester/features/ws_tester/presentation/models/connection_settings_form.dart';
import 'package:ws_tester/features/ws_tester/presentation/widgets/settings_tab.dart';

void main() {
  testWidgets('shows all settings with defaults and toggles cert verification', (tester) async {
    final form = ConnectionSettingsForm();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (_, setState) => SettingsTab(form: form, onChanged: () => setState(() {})),
          ),
        ),
      ),
    );

    for (final title in [
      'Enable server certificate verification',
      'Handshake request timeout',
      'Reconnection attempts',
      'Reconnection intervals',
      'Maximum message size',
    ]) {
      expect(find.text(title), findsOneWidget);
    }
    expect(form.reconnectInterval, const Duration(milliseconds: 5000));
    expect(form.maxMessageSize, 10);
    expect(find.text('OFF'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(form.verifyCertificate, isTrue);
    expect(find.text('ON'), findsOneWidget);
  });
}
