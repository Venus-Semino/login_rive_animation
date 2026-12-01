import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_rive_animation/screens/login_screen.dart';
import 'package:login_rive_animation/screens/products_screen.dart';
import 'package:login_rive_animation/theme/venus_theme.dart';

import 'storefront_test.dart' show catalogApi, pumpUi;

void main() {
  testWidgets(
    'Logout desde catálogo raíz vuelve al login y retira rutas privadas',
    (tester) async {
      final api = catalogApi();
      addTearDown(api.dispose);
      var signedOut = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: venusTheme(),
          home: ProductsScreen(
            api: api,
            accountLabel: 'Cuenta de prueba',
            onSignOut: () async {
              signedOut++;
            },
          ),
        ),
      );
      await pumpUi(tester);
      await tester.tap(find.text('Mi cuenta'));
      await pumpUi(tester);
      await tester.ensureVisible(find.text('Cerrar sesión'));
      await tester.tap(find.text('Cerrar sesión'));
      await pumpUi(tester);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(signedOut, 1);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(ProductsScreen), findsNothing);
      expect(
        Navigator.of(tester.element(find.byType(LoginScreen))).canPop(),
        false,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 4));
      expect(tester.takeException(), isNull);
    },
  );
}
