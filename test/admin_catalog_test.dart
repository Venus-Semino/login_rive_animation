import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:login_rive_animation/services/api_service.dart';

import 'storefront_test.dart' show mount, pumpUi, catalogApi;

void main() {
  testWidgets('ADMIN consulta y gestiona sin carrito ni opciones de compra', (
    tester,
  ) async {
    final api = catalogApi(admin: true);
    addTearDown(api.dispose);
    await mount(tester, api);
    expect(find.text('Carrito'), findsNothing);
    expect(
      tester
          .widget<NavigationBar>(find.byType(NavigationBar))
          .destinations
          .length,
      2,
    );
    await tester.tap(find.text('Juego 1').first);
    await pumpUi(tester);
    expect(find.text('Agregar al carrito'), findsNothing);
    expect(find.byIcon(Icons.add_shopping_cart_outlined), findsNothing);
    expect(find.text('Pagar'), findsNothing);
    Navigator.of(tester.element(find.text('Existencias'))).pop();
    await pumpUi(tester);
    await tester.tap(find.text('Mi cuenta'));
    await pumpUi(tester);
    expect(find.text('Eliminar'), findsWidgets);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
    await tester.tap(find.text('Catálogo'));
    await pumpUi(tester);
    expect(find.text('Descubre'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  for (final linked in [false, true]) {
    testWidgets(
      linked
          ? 'Eliminar conserva producto e informa de compras relacionadas'
          : 'Eliminar pide confirmación y actualiza administrador y catálogo',
      (tester) async {
        var exists = true, deletes = 0;
        final api = ApiService(
          tokenProvider: () async => 'test',
          client: MockClient((r) async {
            if (r.url.path == '/auth/me') {
              return http.Response('{"canManageCatalog":true}', 200);
            }
            if (r.method == 'DELETE') {
              deletes++;
              if (linked) {
                return http.Response(
                  jsonEncode({
                    'message': 'No se puede eliminar el videojuego porque está asociado a compras existentes.',
                  }),
                  409,
                  headers: {'content-type': 'application/json; charset=utf-8'},
                );
              }
              exists = false;
              return http.Response('', 200);
            }
            return http.Response(
              jsonEncode(
                exists
                    ? [
                        {
                          'gameId': 50,
                          'title': 'Temporal CRUD',
                          'price': 10,
                          'stock': 2,
                          'category': 'Prueba',
                          'consoleId': 1,
                          'consoleName': 'Prueba',
                        },
                      ]
                    : [],
              ),
              200,
            );
          }),
        );
        addTearDown(api.dispose);
        await mount(tester, api);
        await tester.tap(find.text('Mi cuenta'));
        await pumpUi(tester);
        expect(find.text('Nuevo videojuego'), findsOneWidget);
        expect(find.text('Editar'), findsOneWidget);
        await tester.tap(find.text('Eliminar'));
        await pumpUi(tester);
        expect(deletes, 0);
        expect(find.text('¿Eliminar videojuego?'), findsOneWidget);
        await tester.tap(find.text('Cancelar'));
        await pumpUi(tester);
        expect(deletes, 0);
        await tester.tap(find.text('Eliminar'));
        await pumpUi(tester);
        await tester.tap(find.widgetWithText(TextButton, 'Eliminar').last);
        await pumpUi(tester);
        expect(deletes, 1);
        expect(
          find.text('Temporal CRUD'),
          linked ? findsOneWidget : findsNothing,
        );
        if (linked) {
          expect(
            find.textContaining('asociado a compras existentes'),
            findsOneWidget,
          );
        }
        await tester.tap(find.text('Catálogo'));
        await pumpUi(tester);
        expect(
          find.text('Temporal CRUD'),
          linked ? findsWidgets : findsNothing,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
