import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:login_rive_animation/screens/products_screen.dart';
import 'package:login_rive_animation/services/api_service.dart';
import 'package:login_rive_animation/theme/venus_theme.dart';
import 'package:rive/rive.dart' as rive;

import 'storefront_test.dart' show mount, pumpUi;

http.Response jsonResponse(Object data, [int status = 200]) => http.Response(
  jsonEncode(data),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

class _Store {
  int stock = 3, posts = 0;
  final payloads = <Map<String, dynamic>>[];
  Completer<http.Response>? pending;
  int purchaseStatus = 200;
  late final api = ApiService(
    tokenProvider: () async => 'test',
    client: MockClient((r) async {
      if (r.url.path == '/auth/me') {
        return jsonResponse({'canManageCatalog': false});
      }
      if (r.method == 'POST') {
        posts++;
        payloads.add(jsonDecode(r.body) as Map<String, dynamic>);
        if (pending != null) return pending!.future;
        if (purchaseStatus != 200) {
          stock = 0;
          return jsonResponse({
            'message': 'No hay suficientes existencias.',
          }, purchaseStatus);
        }
        stock -= ((payloads.last['items'] as List).single['quantity'] as int);
        return receipt();
      }
      return jsonResponse([
        {
          'gameId': 2,
          'title': 'Juego temporal',
          'price': 100.50,
          'stock': stock,
          'category': 'Aventura',
          'consoleId': 1,
          'consoleName': 'Prueba',
        },
      ]);
    }),
  );
  http.Response receipt() => jsonResponse({
    'purchaseId': 12,
    'subtotal': 100.50,
    'total': 100.50,
    'units': 1,
    'currency': 'MXN',
    'simulated': true,
  });
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await pumpUi(tester);
  await tester.tap(finder);
  await pumpUi(tester);
}

Future<void> add(WidgetTester tester) async {
  await tester.tap(find.text('Juego temporal').first);
  await pumpUi(tester);
  await tester.tap(find.text('Agregar al carrito'));
  await pumpUi(tester);
}

Future<void> closeDetails(WidgetTester tester) async {
  Navigator.of(tester.element(find.text('Existencias'))).pop();
  await pumpUi(tester);
}

class _User extends Fake implements User {
  @override
  String get uid => 'uid-academico';
  @override
  String get email => 'cliente@correo.test';
  @override
  String get displayName => 'Cliente de prueba';
  @override
  String? get photoURL => null;
  @override
  UserMetadata get metadata => UserMetadata(1700000000000, 1700000000000);
}

void main() {
  testWidgets(
    'Aviso visible, badge de unidades, stock reactivo y compra confirmada sin duplicados',
    (tester) async {
      final store = _Store();
      addTearDown(store.api.dispose);
      await mount(tester, store.api);
      await add(tester);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Producto agregado al carrito'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('2 disponibles'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Agregar al carrito'));
      await pumpUi(tester);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('1 disponibles'),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widgetList<Badge>(find.byType(Badge))
            .any((b) => b.label is Text && (b.label! as Text).data == '2'),
        true,
      );
      await closeDetails(tester);
      expect(find.text('1 disponibles'), findsWidgets);
      await tester.tap(find.text('Carrito'));
      await pumpUi(tester);
      expect(find.text('\$201.00'), findsWidgets);
      await tester.tap(find.byTooltip('Disminuir cantidad de Juego temporal'));
      await pumpUi(tester);
      expect(find.text('2 disponibles'), findsWidgets);
      expect(find.text('\$100.50'), findsWidgets);
      await tapVisible(tester, find.text('Pagar'));
      // This first purchase succeeds immediately; its confirmed receipt is the only success trigger.
      expect(store.posts, 1);
      expect(store.payloads.single['items'], [
        {'gameId': 2, 'quantity': 1, 'expectedPrice': '100.50'},
      ]);
      expect(find.text('¡Gracias por tu compra!'), findsOneWidget);
      final artwork = find.byKey(const ValueKey('login-robot-artwork'));
      for (var i = 0; i < 100 && artwork.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(artwork, findsOneWidget);
      await tester.pump(const Duration(milliseconds: 16));
      final board = tester.widget<rive.Rive>(artwork).artboard;
      expect(
        board.animationControllers
            .where((c) => c.isActive)
            .cast<rive.SimpleAnimation>()
            .any((c) => c.animationName == 'happy'),
        true,
      );
      await tester.pump(const Duration(seconds: 4));
      await pumpUi(tester);
      expect(find.text('¡Gracias por tu compra!'), findsNothing);
      expect(find.text('Descubre'), findsOneWidget);
      expect(store.stock, 2);
      await tester.tap(find.text('Carrito'));
      await pumpUi(tester);
      expect(find.text('Tu próxima aventura te espera.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Pulsaciones repetidas envían una sola compra mientras está pendiente',
    (tester) async {
      final store = _Store()..pending = Completer<http.Response>();
      addTearDown(store.api.dispose);
      await mount(tester, store.api);
      await add(tester);
      await closeDetails(tester);
      await tester.tap(find.text('Carrito'));
      await pumpUi(tester);
      final pay = find.text('Pagar');
      await tester.ensureVisible(pay);
      await pumpUi(tester);
      await tester.tap(pay);
      await tester.tap(pay);
      await pumpUi(tester);
      expect(store.posts, 1);
      expect(find.text('Procesando…'), findsOneWidget);
      expect(find.text('¡Gracias por tu compra!'), findsNothing);
      store.stock = 2;
      store.pending!.complete(store.receipt());
      await pumpUi(tester);
      expect(find.text('¡Gracias por tu compra!'), findsOneWidget);
      await tester.tap(find.text('Seguir explorando'));
      await pumpUi(tester);
      expect(find.text('Descubre'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Stock rechazado conserva la selección y no muestra felicidad ni éxito',
    (tester) async {
      final store = _Store()..purchaseStatus = 409;
      addTearDown(store.api.dispose);
      await mount(tester, store.api);
      await add(tester);
      await closeDetails(tester);
      await tester.tap(find.text('Carrito'));
      await pumpUi(tester);
      await tapVisible(tester, find.text('Pagar'));
      expect(store.posts, 1);
      expect(find.text('¡Gracias por tu compra!'), findsNothing);
      expect(find.text('Juego temporal'), findsOneWidget);
      expect(find.text('No hay suficientes existencias.'), findsOneWidget);
      expect(
        find.text('Revisa las existencias de tu selección.'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Perfil sin diagnósticos con UID únicamente dentro del desplegable',
    (tester) async {
      final api = ApiService(
        tokenProvider: () async => 'test',
        client: MockClient(
          (r) async => r.url.path == '/auth/me'
              ? jsonResponse({
                  'message': 'Diagnóstico privado de permisos',
                }, 503)
              : jsonResponse([]),
        ),
      );
      addTearDown(api.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: venusTheme(),
          locale: const Locale('es'),
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [Locale('es')],
          home: ProductsScreen(
            api: api,
            accountLabel: 'cliente@correo.test',
            accountUser: _User(),
          ),
        ),
      );
      await pumpUi(tester);
      await tester.tap(find.text('Mi cuenta'));
      await pumpUi(tester);
      expect(find.text('Cliente de prueba'), findsOneWidget);
      expect(find.text('cliente@correo.test'), findsOneWidget);
      expect(find.textContaining('Cuenta creada el'), findsOneWidget);
      for (final text in [
        'Permisos sin verificar',
        'Verificando cuenta…',
        'Verificar cuenta',
        'CLIENTE',
        'ADMIN · Gestión de catálogo',
        'Diagnóstico privado de permisos',
        'Nuevo videojuego',
      ]) {
        expect(find.text(text), findsNothing);
      }
      expect(find.text('UID: uid-academico'), findsNothing);
      await tester.tap(find.text('Información de la cuenta'));
      await pumpUi(tester);
      expect(find.text('UID: uid-academico'), findsOneWidget);
      expect(find.text('Cerrar sesión'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
