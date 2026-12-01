import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/admin_catalog_test.dart' as admin;
import '../test/assistant_widget_test.dart' show robot;
import '../test/storefront_test.dart' show catalogApi, mount, pumpUi;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  admin.main();
  testWidgets('Capturas ADMIN sin carrito ni compra', (tester) async {
    await binding.convertFlutterSurfaceToImage();
    final api = catalogApi(admin: true);
    addTearDown(api.dispose);
    await mount(tester, api);
    await robot(tester);
    expect(find.text('Carrito'), findsNothing);
    await binding.takeScreenshot('10-admin-catalogo');
    await tester.tap(find.text('Juego 1').first);
    await pumpUi(tester);
    expect(find.text('Agregar al carrito'), findsNothing);
    await binding.takeScreenshot('11-admin-detalle');
    Navigator.of(tester.element(find.text('Existencias'))).pop();
    await pumpUi(tester);
    await tester.tap(find.text('Mi cuenta'));
    await pumpUi(tester);
    await binding.takeScreenshot('12-admin-gestion');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
