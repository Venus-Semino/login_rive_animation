import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:login_rive_animation/services/api_service.dart';
import 'package:rive/rive.dart' as rive;

import 'storefront_test.dart' show mount, pumpUi;

http.Response json(Object data, [int status = 200]) => http.Response(
  jsonEncode(data),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);
ApiService fixture({bool admin = false, bool error = false}) => ApiService(
  tokenProvider: () async => 'test',
  client: MockClient((r) async {
    if (r.url.path == '/auth/me') return json({'canManageCatalog': admin});
    if (r.url.path == '/assistant/messages') {
      if (error) {
        return json({
          'message': 'No se pudo conectar. Puedes reintentar.',
        }, 503);
      }
      return json({
        'message': 'Estas opciones del catálogo coinciden con tu consulta.',
        'products': [
          {
            'id': 1,
            'name': 'Juego real de prueba',
            'price': 350,
            'stock': 2,
            'category': 'Aventura',
            'platform': 'PlayStation 5',
            'consoleId': 1,
            'imageUrl': null,
          },
        ],
      });
    }
    return json([
      {
        'gameId': 1,
        'title': 'Juego real de prueba',
        'price': 350,
        'stock': 2,
        'category': 'Aventura',
        'consoleName': 'PlayStation 5',
        'consoleId': 1,
        'imageUrl': null,
      },
    ]);
  }),
);
Future<rive.Artboard> robot(WidgetTester tester) async {
  final art = find.byKey(const ValueKey('switch-robot-artwork'));
  for (var i = 0; i < 100 && art.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  expect(art, findsOneWidget);
  return tester.widget<rive.Rive>(art).artboard;
}

void main() {
  testWidgets(
    'El mismo robot abre el asistente de cliente y conserva 1 → 2 → 1',
    (tester) async {
      final api = fixture();
      addTearDown(api.dispose);
      await mount(tester, api);
      final board = await robot(tester);
      final machine =
          board.animationControllers.single as rive.StateMachineController;
      expect(machine.findInput<double>('numButton')!.value, 1);
      await tester.tap(find.byKey(const ValueKey('switch-robot-tap')));
      await pumpUi(tester);
      expect(find.text('PLAY Assistant'), findsOneWidget);
      expect(machine.findInput<double>('numButton')!.value, 2);
      expect(identical(await robot(tester), board), true);
      await tester.tap(find.byKey(const ValueKey('switch-robot-tap')));
      await pumpUi(tester);
      expect(machine.findInput<double>('numButton')!.value, 1);
      await tester.tap(find.byTooltip('Volver al catálogo'));
      await pumpUi(tester);
      expect(find.text('Descubre'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Recomendación real agrega al carrito, actualiza disponibilidad y permite reiniciar',
    (tester) async {
      final api = fixture();
      addTearDown(api.dispose);
      await mount(tester, api);
      await robot(tester);
      await tester.tap(find.byKey(const ValueKey('switch-robot-tap')));
      await pumpUi(tester);
      await tester.tap(find.text('Juegos por menos de \$500'));
      await pumpUi(tester);
      expect(find.text('Juego real de prueba'), findsOneWidget);
      expect(find.text('2 disponibles'), findsOneWidget);
      await tester.ensureVisible(find.text('Agregar al carrito'));
      await pumpUi(tester);
      await tester.tap(find.text('Agregar al carrito'));
      await pumpUi(tester);
      expect(find.text('Producto agregado al carrito'), findsOneWidget);
      expect(find.text('1 disponibles'), findsOneWidget);
      await tester.tap(find.byTooltip('Nueva conversación'));
      await pumpUi(tester);
      expect(find.text('Juegos por menos de \$500'), findsOneWidget);
      await tester.tap(find.text('Carrito'));
      await pumpUi(tester);
      expect(find.text('Juego real de prueba'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('Administrador conserva la mascota sin acceso al chat', (
    tester,
  ) async {
    final api = fixture(admin: true);
    addTearDown(api.dispose);
    await mount(tester, api);
    await robot(tester);
    await tester.tap(find.byKey(const ValueKey('switch-robot-tap')));
    await pumpUi(tester);
    expect(find.text('PLAY Assistant'), findsNothing);
    expect(find.text('Descubre'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Errores muestran reintento y teclado cabe en pantalla pequeña', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = fixture(error: true);
    addTearDown(api.dispose);
    await mount(tester, api);
    await robot(tester);
    await tester.tap(find.byKey(const ValueKey('switch-robot-tap')));
    await pumpUi(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    addTearDown(tester.view.resetViewInsets);
    await pumpUi(tester);
    await tester.enterText(
      find.byKey(const ValueKey('assistant-input')),
      'aventura',
    );
    await tester.tap(find.byTooltip('Enviar mensaje'));
    await pumpUi(tester);
    expect(
      find.text('No se pudo conectar. Puedes reintentar.'),
      findsOneWidget,
    );
    expect(find.text('Reintentar'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
