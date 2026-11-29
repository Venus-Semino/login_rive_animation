import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:login_rive_animation/models/console_platform.dart';
import 'package:login_rive_animation/models/videogame.dart';
import 'package:login_rive_animation/screens/game_detail_screen.dart';
import 'package:login_rive_animation/screens/game_form_screen.dart';
import 'package:login_rive_animation/screens/products_screen.dart';
import 'package:login_rive_animation/screens/settings_screen.dart';
import 'package:login_rive_animation/services/api_service.dart';
import 'package:login_rive_animation/theme/app_theme.dart';
import 'package:login_rive_animation/widgets/product_image.dart';

// All fixture values in this file are isolated test data.
class TestUser extends Fake implements User {
  @override
  String get uid => 'fixture-uid';
  @override
  String? get email => 'fixture@tecdesoftware.edu.mx';
  @override
  String? get displayName => null;
  @override
  String? get photoURL => null;
  @override
  UserMetadata get metadata => UserMetadata(1609459200000, 1609459201000);
  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async =>
      'fixture-token';
}

class TestAuth extends Fake implements FirebaseAuth {
  @override
  User? get currentUser => TestUser();
}

const image =
    'https://fixture.supabase.co/storage/v1/object/public/productos/cover.jpg';
const fixture = {
  'gameId': 1,
  'title': 'Contrato de prueba',
  'price': 99.99,
  'stock': 4,
  'category': 'Puzles',
  'consoleId': 1,
  'consoleName': 'PC',
  'imageUrl': image,
};

class CatalogApi extends Fake implements ApiService {
  bool admin = false;
  Map<String, dynamic>? saved;
  int? updatedId;
  int? deletedId;
  @override
  Future<bool> puedeAdministrarCatalogo() async => admin;
  @override
  Future<List<ConsolePlatform>> obtenerPlataformas() async => const [
    ConsolePlatform(consoleId: 1, name: 'PC'),
  ];
  @override
  Future<List<Videogame>> obtenerProductos() async => [
    Videogame.fromJson({...fixture, 'imageUrl': null}),
    const Videogame(
      gameId: 2,
      title: 'Otra prueba',
      price: 10,
      consoleName: 'Otra plataforma',
      category: 'Estrategia',
      stock: 0,
    ),
  ];
  @override
  Future<Videogame> obtenerVideojuego(int id) async =>
      Videogame.fromJson({...fixture, 'imageUrl': null});
  @override
  Future<Videogame> crearVideojuego(Map<String, dynamic> data) async {
    saved = data;
    return Videogame.fromJson({...fixture, ...data});
  }

  @override
  Future<Videogame> actualizarVideojuego(
    int id,
    Map<String, dynamic> data,
  ) async {
    updatedId = id;
    saved = data;
    return Videogame.fromJson({...fixture, ...data});
  }

  @override
  Future<void> eliminarVideojuego(int id) async {
    deletedId = id;
  }
}

Future<void> mount(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(MaterialApp(theme: AppTheme.dark, home: screen));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  test(
    'Authenticated CRUD uses real paths, verbs and image contract',
    () async {
      final calls = <String>[];
      final api = ApiService(
        auth: TestAuth(),
        client: MockClient((request) async {
          calls.add('${request.method} ${request.url.path}');
          expect(request.headers['Authorization'], 'Bearer fixture-token');
          if (request.method == 'DELETE') return http.Response('', 200);
          if (request.method == 'POST' || request.method == 'PUT') {
            expect(jsonDecode(request.body)['imageUrl'], image);
            expect(
              request.headers['content-type'],
              contains('application/json'),
            );
          }
          return http.Response(
            jsonEncode(
              request.url.path == '/auth/me'
                  ? {'canManageCatalog': true}
                  : request.url.path == '/consoles'
                  ? [
                      {'consoleId': 1, 'name': 'PC'},
                    ]
                  : fixture,
            ),
            200,
          );
        }),
      );
      expect((await api.obtenerVideojuego(1)).imageUrl, image);
      expect(await api.puedeAdministrarCatalogo(), isTrue);
      expect((await api.obtenerPlataformas()).single.name, 'PC');
      await api.crearVideojuego(fixture);
      await api.actualizarVideojuego(1, fixture);
      await api.eliminarVideojuego(1);
      expect(calls, [
        'GET /videogames/1',
        'GET /auth/me',
        'GET /consoles',
        'POST /videogames',
        'PUT /videogames/1',
        'DELETE /videogames/1',
      ]);
    },
  );
  test('Image URL rejects private, invalid and traversal URLs', () {
    expect(isPublicProductImage(image), isTrue);
    for (final value in [
      '',
      'http://fixture.supabase.co/storage/v1/object/public/productos/a.jpg',
      'https://elsewhere.test/a.jpg',
      'https://fixture.supabase.co/storage/v1/object/sign/productos/a.jpg?token=secret',
      'https://fixture.supabase.co/storage/v1/object/public/productos/../private/a.jpg',
    ]) {
      expect(isPublicProductImage(value), isFalse);
    }
  });
  testWidgets('Image.network handles a failed image with a visible fallback', (
    tester,
  ) async {
    await mount(
      tester,
      const SizedBox(
        height: 200,
        child: ProductImage(url: image, title: 'Contrato'),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Imagen no disponible'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'Search and stock filter act on service results; admin is server gated',
    (tester) async {
      final api = CatalogApi();
      await mount(tester, ProductsScreen(apiService: api, auth: TestAuth()));
      expect(find.text('Añadir videojuego'), findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('catalog-search')),
        'Contrato',
      );
      await tester.pump();
      expect(find.text('1 de 2 videojuegos'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('catalog-search')),
        'missing',
      );
      await tester.pump();
      expect(find.text('Sin coincidencias'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('catalog-search')), '');
      await tester.pump();
      await tester.tap(find.text('Con existencias'));
      await tester.pump();
      expect(find.text('1 de 2 videojuegos'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      api.admin = true;
      await mount(tester, ProductsScreen(apiService: api, auth: TestAuth()));
      expect(find.text('Añadir videojuego'), findsOneWidget);
    },
  );
  testWidgets(
    'Create and edit validate fields and submit persisted image URLs',
    (tester) async {
      final api = CatalogApi();
      for (final editing in [false, true]) {
        await mount(
          tester,
          GameFormScreen(
            api: api,
            game: editing ? Videogame.fromJson(fixture) : null,
          ),
        );
        for (final entry in {
          'game-title': 'Contrato guardado',
          'game-category': 'Puzles',
          'game-price': '129.99',
          'game-stock': '5',
          'game-image': image,
        }.entries) {
          final field = find.byKey(ValueKey(entry.key));
          await tester.ensureVisible(field);
          await tester.enterText(field, entry.value);
        }
        if (!editing) {
          final dropdown = find.byType(DropdownButtonFormField<int>);
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();
          await tester.ensureVisible(dropdown);
          await tester.pumpAndSettle();
          await tester.tap(dropdown);
          await tester.pumpAndSettle();
          await tester.tap(find.text('PC').last);
          await tester.pumpAndSettle();
        }
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const ValueKey('game-save')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('game-save')));
        await tester.pump();
        expect(api.saved?['imageUrl'], image);
        expect(api.saved?['stock'], 5);
        if (editing) expect(api.updatedId, 1);
        await tester.pumpWidget(const SizedBox());
      }
    },
  );
  testWidgets('Delete requires confirmation then calls the API', (
    tester,
  ) async {
    final api = CatalogApi();
    await mount(tester, GameDetailScreen(api: api, id: 1, canManage: true));
    await tester.ensureVisible(find.text('Eliminar videojuego'));
    await tester.tap(find.text('Eliminar videojuego'));
    await tester.pumpAndSettle();
    expect(api.deletedId, isNull);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(api.deletedId, isNull);
    await tester.tap(find.text('Eliminar videojuego'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pump();
    expect(api.deletedId, 1);
  });
  testWidgets('Profile displays actual Firebase account fields', (
    tester,
  ) async {
    await mount(
      tester,
      Scaffold(
        body: SettingsBody(user: TestUser(), onSignOut: () {}),
      ),
    );
    expect(find.text('fixture-uid'), findsOneWidget);
    expect(find.text('fixture@tecdesoftware.edu.mx'), findsOneWidget);
    expect(find.textContaining('202'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Category and platform filters combine and reset', (
    tester,
  ) async {
    await mount(
      tester,
      ProductsScreen(apiService: CatalogApi(), auth: TestAuth()),
    );
    final dropdowns = find.byType(DropdownButtonFormField<String>);
    await tester.tap(dropdowns.at(0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Puzles').last);
    await tester.pumpAndSettle();
    expect(find.text('1 de 2 videojuegos'), findsOneWidget);
    await tester.tap(dropdowns.at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Otra plataforma').last);
    await tester.pumpAndSettle();
    expect(find.text('Sin coincidencias'), findsOneWidget);
    await tester.tap(find.text('Limpiar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('2 de 2 videojuegos'), findsOneWidget);
  });
  testWidgets('Missing image does not block CRUD while Supabase is pending', (
    tester,
  ) async {
    final api = CatalogApi();
    await mount(
      tester,
      GameFormScreen(api: api, game: Videogame.fromJson(fixture)),
    );
    final field = find.byKey(const ValueKey('game-image'));
    await tester.ensureVisible(field);
    await tester.enterText(field, '');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final save = find.byKey(const ValueKey('game-save'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pump();
    expect(api.updatedId, 1);
    expect(api.saved?['imageUrl'], isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
