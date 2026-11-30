import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/assistant_widget_test.dart' show fixture, robot;
import '../test/storefront_test.dart' show mount, pumpUi;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Teclado Android real, envío y navegación', (tester) async {
    final api = fixture();
    addTearDown(api.dispose);
    await mount(tester, api);
    await robot(tester);
    await tester.tap(find.byKey(const ValueKey('switch-robot-tap')));
    await pumpUi(tester);
    final input = find.byKey(const ValueKey('assistant-input'));
    await tester.tap(input);
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
    }
    // El script anfitrión captura el compositor Android mientras el IME está visible.
    debugPrint('PLAY_NATIVE_KEYBOARD_READY');
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 12)),
    );
    expect(
      tester.view.viewInsets.bottom,
      greaterThan(0),
    );
    await tester.enterText(input, 'Recomiéndame un videojuego');
    await tester.tap(find.byTooltip('Enviar mensaje'));
    await pumpUi(tester);
    expect(find.text('Juego real de prueba'), findsOneWidget);
    await tester.tap(find.text('Carrito'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 2)),
    );
    await tester.pump();
    expect(
      tester.view.viewInsets.bottom,
      0,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
