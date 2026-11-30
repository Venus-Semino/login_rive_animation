import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:login_rive_animation/services/api_service.dart';

void main() {
  test(
    'Lee el contrato real y envía el token en catálogo y permisos',
    () async {
      final paths = <String>[];
      final api = ApiService(
        tokenProvider: () async => 'token-de-prueba',
        client: MockClient((request) async {
          expect(request.headers['Authorization'], 'Bearer token-de-prueba');
          paths.add(request.url.path);
          if (request.url.path == '/auth/me') {
            return http.Response('{"canManageCatalog":false}', 200);
          }
          return http.Response(
            jsonEncode([
              {
                'gameId': 7,
                'title': 'Juego de prueba',
                'price': 15.25,
                'stock': 4,
                'consoleId': 2,
                'consoleName': 'Consola',
                'category': 'Acción',
                'imageUrl': null,
              },
            ]),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      addTearDown(api.dispose);
      final games = await api.getGames();
      expect(games.single.title, 'Juego de prueba');
      expect(games.single.category, 'Acción');
      expect(games.single.formattedPrice, '\$15.25');
      expect(await api.canManageCatalog(), false);
      expect(paths, ['/videogames', '/auth/me']);
    },
  );
  test(
    'CRUD usa métodos y rutas reales; la denegación del servidor se propaga',
    () async {
      final methods = <String>[];
      final api = ApiService(
        tokenProvider: () async => 'token',
        client: MockClient((r) async {
          methods.add('${r.method} ${r.url.path}');
          if (r.method == 'POST' || r.method == 'PUT') {
            expect(jsonDecode(r.body)['title'], 'Prueba');
          }
          return http.Response('', r.method == 'DELETE' ? 403 : 201);
        }),
      );
      addTearDown(api.dispose);
      await api.saveGame({'title': 'Prueba'});
      await api.saveGame({'title': 'Prueba'}, id: 9);
      await expectLater(
        api.deleteGame(9),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('permiso'),
          ),
        ),
      );
      expect(methods, [
        'POST /videogames',
        'PUT /videogames/9',
        'DELETE /videogames/9',
      ]);
    },
  );
  test('Sin sesión no se realiza ninguna solicitud', () async {
    final api = ApiService(
      tokenProvider: () async => null,
      client: MockClient((_) async {
        fail('No debe consultar sin token');
      }),
    );
    addTearDown(api.dispose);
    await expectLater(api.getGames(), throwsA(isA<ApiException>()));
  });
  test('Un 401 renueva el token una vez y reenvía la solicitud', () async {
    var refreshes = 0, requests = 0;
    final api = ApiService(
      tokenProvider: () async => refreshes == 0 ? 'anterior' : 'nuevo',
      tokenRefresher: () async {
        refreshes++;
        return 'nuevo';
      },
      client: MockClient((request) async {
        requests++;
        return http.Response(
          requests == 1 ? '' : '[]',
          requests == 1 ? 401 : 200,
        );
      }),
    );
    addTearDown(api.dispose);
    expect(await api.getGames(), isEmpty);
    expect(refreshes, 1);
    expect(requests, 2);
  });
  test('Un 401 persistente no provoca un bucle de renovaciones', () async {
    var refreshes = 0, requests = 0;
    final api = ApiService(
      tokenProvider: () async => 'token',
      tokenRefresher: () async {
        refreshes++;
        return 'token';
      },
      client: MockClient((_) async {
        requests++;
        return http.Response('', 401);
      }),
    );
    addTearDown(api.dispose);
    await expectLater(api.getGames(), throwsA(isA<ApiException>()));
    expect(refreshes, 1);
    expect(requests, 2);
  });
}
