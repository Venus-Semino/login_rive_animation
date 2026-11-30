import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:login_rive_animation/models/catalog.dart';
import 'package:login_rive_animation/models/checkout.dart';
import 'package:login_rive_animation/services/api_service.dart';

const game = Game(
  id: 1,
  title: 'Temporal de prueba',
  price: 10.25,
  stock: 3,
  category: 'Prueba',
  consoleId: 1,
  platform: 'Prueba',
);
http.Response receipt() => http.Response(
  '{"purchaseId":9,"subtotal":20.50,"total":20.50,"units":2,"currency":"MXN","simulated":true}',
  200,
);
void main() {
  test('Disponibilidad reactiva, unidades totales y recuperación sin tocar stock real', () {
    final cart = Cart();
    addTearDown(cart.dispose);
    var updates = 0;
    cart.addListener(() => updates++);
    expect(cart.remaining(game), 3);
    cart.add(game);
    expect(cart.remaining(game), 2);
    cart.add(game);
    expect(cart.remaining(game), 1);
    expect(cart.count, 2);
    expect(cart.lines.single.totalCents, 2050);
    expect(cart.total, 20.5);
    cart.add(game);
    expect(cart.remaining(game), 0);
    expect(cart.add(game), false);
    cart.decrease(1);
    expect(cart.remaining(game), 1);
    cart.remove(1);
    expect(cart.remaining(game), 3);
    expect(game.stock, 3);
    expect(updates, 5);
  });
  test('Los filtros usan la disponibilidad restante sin alterar el stock', () {
    final cart = Cart();
    addTearDown(cart.dispose);
    for (var i = 0; i < 3; i++) {
      cart.add(game);
    }
    expect(
      const CatalogFilter(availability: Availability.available)
          .apply([game], '', available: cart.remaining),
      isEmpty,
    );
    expect(
      const CatalogFilter(availability: Availability.unavailable)
          .apply([game], '', available: cart.remaining),
      [game],
    );
    cart.decrease(game.id);
    expect(
      const CatalogFilter(availability: Availability.available)
          .apply([game], '', available: cart.remaining),
      [game],
    );
  });
  test(
    'La compra envía líneas, precio y clave; solo el éxito confirmado vacía',
    () async {
      final cart = Cart()
        ..add(game)
        ..add(game);
      addTearDown(cart.dispose);
      var requests = 0;
      final completer = Completer<http.Response>();
      final api = ApiService(
        tokenProvider: () async => 'test',
        client: MockClient((r) async {
          requests++;
          expect(r.method, 'POST');
          expect(r.url.path, '/purchases/simulated');
          expect(r.headers['Authorization'], 'Bearer test');
          final body = jsonDecode(r.body) as Map;
          expect(body['items'], [
            {'gameId': 1, 'quantity': 2, 'expectedPrice': '10.25'},
          ]);
          expect(body['requestId'], matches(RegExp(r'^[0-9a-f-]{36}$')));
          return completer.future;
        }),
      );
      addTearDown(api.dispose);
      final checkout = CheckoutCoordinator(cart, api);
      addTearDown(checkout.dispose);
      final first = checkout.pay();
      await Future<void>.delayed(Duration.zero);
      expect(checkout.busy, true);
      expect(cart.count, 2);
      expect(await checkout.pay(), null);
      expect(cart.add(game), false);
      cart.clear();
      cart.remove(1);
      expect(cart.count, 2);
      completer.complete(receipt());
      final result = await first;
      expect(result!.id, 9);
      expect(cart.count, 0);
      expect(checkout.locked, false);
      expect(requests, 1);
    },
  );
  test(
    'Respuesta perdida conserva la misma clave y selección hasta confirmar',
    () async {
      final cart = Cart()
        ..add(game)
        ..add(game);
      addTearDown(cart.dispose);
      final bodies = <String>[];
      final api = ApiService(
        tokenProvider: () async => 'test',
        client: MockClient((r) async {
          bodies.add(r.body);
          if (bodies.length == 1) throw TimeoutException('Respuesta perdida');
          return receipt();
        }),
      );
      addTearDown(api.dispose);
      final checkout = CheckoutCoordinator(cart, api);
      addTearDown(checkout.dispose);
      await expectLater(checkout.pay(), throwsA(isA<TimeoutException>()));
      expect(cart.count, 2);
      expect(checkout.locked, true);
      expect(cart.locked, true);
      await checkout.pay();
      expect(bodies[0], bodies[1]);
      expect(cart.count, 0);
    },
  );
  test(
    'Falta de stock conserva el carrito y permite revisarlo sin éxito falso',
    () async {
      final cart = Cart()..add(game);
      addTearDown(cart.dispose);
      final api = ApiService(
        tokenProvider: () async => 'test',
        client: MockClient(
          (_) async => http.Response(
            '{"message":"No hay suficientes existencias."}',
            409,
          ),
        ),
      );
      addTearDown(api.dispose);
      final checkout = CheckoutCoordinator(cart, api);
      addTearDown(checkout.dispose);
      await expectLater(
        checkout.pay(),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 409)),
      );
      expect(cart.count, 1);
      expect(checkout.locked, false);
      expect(cart.locked, false);
    },
  );
  test(
    'Carrito vacío no envía solicitudes y una respuesta inválida no vacía',
    () async {
      final cart = Cart();
      addTearDown(cart.dispose);
      var calls = 0;
      final api = ApiService(
        tokenProvider: () async => 'test',
        client: MockClient((_) async {
          calls++;
          return http.Response('{}', 200);
        }),
      );
      addTearDown(api.dispose);
      final checkout = CheckoutCoordinator(cart, api);
      addTearDown(checkout.dispose);
      await expectLater(checkout.pay(), throwsA(isA<ApiException>()));
      expect(calls, 0);
      cart.add(game);
      await expectLater(checkout.pay(), throwsA(isA<FormatException>()));
      expect(cart.count, 1);
      expect(checkout.locked, true);
    },
  );
}
