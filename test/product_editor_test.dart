import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:login_rive_animation/models/catalog.dart';
import 'package:login_rive_animation/screens/product_editor.dart';
import 'package:login_rive_animation/services/api_service.dart';
import 'package:login_rive_animation/theme/venus_theme.dart';

void main() {
  for (final editing in [false, true]) {
    testWidgets(
      editing
          ? 'Editar conserva identificador y guarda cambios reales'
          : 'Registrar valida los campos y envía datos completos',
      (tester) async {
        http.Request? saved;
        final api = ApiService(
          tokenProvider: () async => 'test',
          client: MockClient((r) async {
            if (r.method == 'GET') {
              return http.Response(
                '[{"consoleId":1,"name":"Consola de prueba"}]',
                200,
              );
            }
            saved = r;
            return http.Response('{}', 201);
          }),
        );
        addTearDown(api.dispose);
        const game = Game(
          id: 9,
          title: 'Juego anterior',
          price: 150,
          stock: 3,
          category: 'Aventura',
          consoleId: 1,
          platform: 'Consola de prueba',
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: venusTheme(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ProductEditor(api: api, game: editing ? game : null),
                    ),
                  ),
                  child: const Text('Abrir editor'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Abrir editor'));
        await tester.pumpAndSettle();
        final save = find.text('Guardar videojuego');
        if (!editing) {
          await tester.ensureVisible(save);
          await tester.tap(save);
          await tester.pumpAndSettle();
          expect(saved, isNull);
          expect(
            find.text('Selecciona una plataforma existente'),
            findsOneWidget,
          );
        }
        final title = find.widgetWithText(
          TextFormField,
          'Nombre del videojuego',
        );
        await tester.ensureVisible(title);
        await tester.enterText(title, 'Juego actualizado');
        final price = find.widgetWithText(TextFormField, 'Precio');
        await tester.enterText(price, '250.50');
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Existencias'),
          '8',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Categoría'),
          'Acción',
        );
        if (!editing) {
          final platform = find.byType(DropdownButtonFormField<int>);
          await tester.ensureVisible(platform);
          await tester.tap(platform);
          await tester.pumpAndSettle();
          await tester.tap(find.text('Consola de prueba').last);
          await tester.pumpAndSettle();
        }
        final image = find.widgetWithText(
          TextFormField,
          'URL pública de la portada',
        );
        await tester.ensureVisible(image);
        await tester.enterText(
          image,
          'https://test.supabase.co/storage/v1/object/public/productos/juego.jpg',
        );
        tester.testTextInput.hide();
        await tester.pumpAndSettle();
        await tester.ensureVisible(save);
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(saved, isNotNull);
        expect(saved!.method, editing ? 'PUT' : 'POST');
        expect(saved!.url.path, editing ? '/videogames/9' : '/videogames');
        expect(jsonDecode(saved!.body), {
          'title': 'Juego actualizado',
          'price': 250.5,
          'stock': 8,
          'category': 'Acción',
          'consoleId': 1,
          'imageUrl': 'https://test.supabase.co/storage/v1/object/public/productos/juego.jpg',
        });
        expect(find.text('Abrir editor'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
