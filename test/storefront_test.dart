import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:login_rive_animation/screens/products_screen.dart';
import 'package:login_rive_animation/theme/venus_theme.dart';
import 'package:login_rive_animation/services/api_service.dart';
import 'package:login_rive_animation/widgets/switch_robot.dart';
import 'package:rive/rive.dart' as rive;

ApiService catalogApi({bool admin = false}) => ApiService(
  tokenProvider: () async => 'test',
  client: MockClient((r) async {
    if (r.url.path == '/auth/me') {
      return http.Response(jsonEncode({'canManageCatalog': admin}), 200);
    }
    return http.Response(
      jsonEncode(
        List.generate(
          12,
          (i) => {
            'gameId': i + 1,
            'title': 'Juego ${i + 1}',
            'price': 99.5 + i,
            'stock': i == 11 ? 0 : 3,
            'category': i.isEven ? 'Aventura' : 'Acción',
            'consoleId': 1,
            'consoleName': 'Plataforma',
          },
        ),
      ),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }),
);

Future<void> pumpUi(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> mount(
  WidgetTester tester,
  ApiService api, {
  double scale = 1,
  bool reduced = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: venusTheme(),
      locale: const Locale('es'),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('es')],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reduced,
          textScaler: TextScaler.linear(scale),
        ),
        child: child!,
      ),
      home: ProductsScreen(api: api, accountLabel: 'Cuenta de prueba'),
    ),
  );
  await pumpUi(tester);
}

void main() {
  for (final size in [
    const Size(320, 640),
    const Size(412, 850),
    const Size(800, 700),
  ]) {
    testWidgets('Catálogo nativo sin desbordamientos en $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = catalogApi();
      addTearDown(api.dispose);
      await mount(tester, api, scale: size.width == 320 ? 1.4 : 1);
      expect(find.text('Descubre'), findsOneWidget);
      expect(find.text('Reintentar'), findsNothing);
      expect(find.text('Para descubrir'), findsOneWidget);
      expect(find.byType(SwitchRobot), findsOneWidget);
      expect(find.text('¡Tócame!'), findsNothing);
      expect(tester.getSize(find.byType(NavigationBar)).height, 64);
      expect(
        tester
            .getRect(find.byKey(const ValueKey('catalog-companion')))
            .overlaps(tester.getRect(find.byType(NavigationBar))),
        false,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Mi cuenta'));
      await pumpUi(tester);
      expect(find.text('Permisos sin verificar'), findsNothing);
      expect(find.text('CLIENTE'), findsNothing);
      expect(find.text('Gestionar productos'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets('Búsqueda conserva catálogo y carrito al cambiar de pestaña', (
    tester,
  ) async {
    final api = catalogApi();
    addTearDown(api.dispose);
    await mount(tester, api);
    await tester.enterText(find.byType(TextField), 'Juego 12');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await pumpUi(tester);
    expect(find.text('Resultados'), findsOneWidget);
    await tester.ensureVisible(find.text('Juego 12').last);
    await tester.tap(find.text('Juego 12').last);
    await pumpUi(tester);
    expect(find.text('Agotado'), findsWidgets);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Agotado'))
          .onPressed,
      isNull,
    );
    Navigator.of(tester.element(find.text('Existencias'))).pop();
    await pumpUi(tester);
    await tester.enterText(find.byType(TextField), 'Juego 2');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await pumpUi(tester);
    await tester.ensureVisible(find.text('Juego 2').last);
    await tester.tap(find.text('Juego 2').last);
    await pumpUi(tester);
    await tester.tap(find.text('Agregar al carrito'));
    await pumpUi(tester);
    Navigator.of(tester.element(find.text('Existencias'))).pop();
    await pumpUi(tester);
    await tester.tap(find.text('Carrito'));
    await pumpUi(tester);
    expect(find.text('Juego 2'), findsOneWidget);
    expect(find.text('\$100.50'), findsWidgets);
    await tester.tap(find.text('Mi cuenta'));
    await pumpUi(tester);
    await tester.tap(find.text('Catálogo'));
    await pumpUi(tester);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Juego 2',
    );
    await tester.tap(find.text('Carrito'));
    await pumpUi(tester);
    expect(find.text('Juego 2'), findsOneWidget);
    final clear = find.widgetWithText(OutlinedButton, 'Vaciar carrito');
    await tester.ensureVisible(clear);
    await pumpUi(tester);
    await tester.tap(clear);
    await pumpUi(tester);
    await tester.tap(find.text('Cancelar'));
    await pumpUi(tester);
    expect(find.text('Juego 2'), findsOneWidget);
    await tester.tap(clear);
    await pumpUi(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Vaciar carrito'));
    await pumpUi(tester);
    expect(find.text('Tu próxima aventura te espera.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Filtros en BottomSheet validan precios y aplican el rango', (
    tester,
  ) async {
    final api = catalogApi();
    addTearDown(api.dispose);
    await mount(tester, api);
    await tester.tap(find.byTooltip('Filtros'));
    await pumpUi(tester);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Disponibilidad'), findsOneWidget);
    expect(find.text('Precio mínimo'), findsOneWidget);
    final priceFields = find.byType(TextFormField);
    await tester.enterText(priceFields.at(0), '500');
    await tester.enterText(priceFields.at(1), '100');
    await tester.ensureVisible(find.text('Aplicar filtros'));
    await tester.tap(find.text('Aplicar filtros'));
    await pumpUi(tester);
    expect(find.text('Menor que el mínimo'), findsOneWidget);
    await tester.enterText(priceFields.at(0), '100');
    await tester.enterText(priceFields.at(1), '101');
    await tester.tap(find.text('Aplicar filtros'));
    await pumpUi(tester);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Resultados'), findsOneWidget);
    expect(find.text('Juego 2'), findsOneWidget);
    expect(find.text('Juego 1'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Permiso del servidor habilita gestión solo para ADMIN', (
    tester,
  ) async {
    final api = catalogApi(admin: true);
    addTearDown(api.dispose);
    await mount(tester, api);
    await tester.tap(find.text('Mi cuenta'));
    await pumpUi(tester);
    expect(find.text('Gestionar productos'), findsOneWidget);
    expect(find.text('Nuevo videojuego'), findsOneWidget);
    expect(find.text('Eliminar'), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('La instancia original del secundario conserva 1 → 2 → 1', (
    tester,
  ) async {
    final api = catalogApi();
    addTearDown(api.dispose);
    await mount(tester, api);
    final artwork = find.byKey(const ValueKey('switch-robot-artwork'));
    for (var i = 0; i < 100 && artwork.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(artwork, findsOneWidget);
    final board = tester.widget<rive.Rive>(artwork).artboard;
    final machine =
        board.animationControllers.single as rive.StateMachineController;
    expect(machine.findInput<double>('numButton')!.value, 1);
    for (final next in [2.0, 1.0]) {
      await tester.tap(find.byKey(const ValueKey('switch-robot-tap')));
      await pumpUi(tester);
      expect(machine.findInput<double>('numButton')!.value, next);
      expect(machine.findInput<double>('numHover')!.value, next);
    }
    await tester.tap(find.text('Mi cuenta'));
    await pumpUi(tester);
    await tester.tap(find.text('Catálogo'));
    await pumpUi(tester);
    expect(identical(tester.widget<rive.Rive>(artwork).artboard, board), true);
    expect(find.byType(SwitchRobot), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'El secundario ejecuta el desplazamiento real en su contenedor del catálogo',
    (tester) async {
      final api = catalogApi();
      addTearDown(api.dispose);
      await mount(tester, api, reduced: false);
      final artwork = find.byKey(const ValueKey('switch-robot-artwork'));
      for (var i = 0; i < 100 && artwork.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(artwork, findsOneWidget);
      Future<void> settleMotion() async {
        for (var i = 0; i < 120; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
      }

      await settleMotion();
      final board = tester.widget<rive.Rive>(artwork).artboard;
      final robot = board.component<rive.RuntimeNestedArtboard>('Robot')!;
      final x1 = robot.x;
      for (var i = 0; i < 6; i++) {
        await tester.tap(find.byKey(const ValueKey('switch-robot-tap')));
        await settleMotion();
        expect(
          (robot.x - x1).abs(),
          i.isEven ? greaterThan(500) : lessThan(20),
        );
        expect(robot.worldTransform[4], inInclusiveRange(100, 900));
        expect(robot.worldTransform[5], inInclusiveRange(50, 450));
        expect(board.animationControllers.length, 1);
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
