import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:login_rive_animation/models/assistant.dart';
import 'package:login_rive_animation/services/api_service.dart';

http.Response reply() => http.Response(
  jsonEncode({
    'message': 'Opciones del catálogo',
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
  }),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);
void main() {
  test(
    'Un mensaje rechazado permite corregirlo sin enviarlo como historial',
    () async {
      var calls = 0;
      final api = ApiService(
        tokenProvider: () async => 'test',
        client: MockClient((request) async {
          calls++;
          if (calls == 1) {
            return http.Response(
              '{"message":"Comparte solo preferencias"}',
              400,
            );
          }
          expect(jsonDecode(request.body), {
            'message': 'aventura',
            'history': [],
          });
          return reply();
        }),
      );
      addTearDown(api.dispose);
      final chat = AssistantConversation(api);
      addTearDown(chat.dispose);
      await chat.send('mi correo prueba@example.com');
      expect(chat.error, isNotNull);
      expect(chat.hasPending, false);
      expect(chat.messages, isEmpty);
      await chat.send('aventura');
      expect(calls, 2);
      expect(chat.messages.length, 2);
      expect(chat.error, isNull);
    },
  );
  test(
    'Envía token e historial y recibe productos con identificadores reales',
    () async {
      final api = ApiService(
        tokenProvider: () async => 'test-token',
        client: MockClient((r) async {
          expect(r.url.path, '/assistant/messages');
          expect(r.method, 'POST');
          expect(r.headers['Authorization'], 'Bearer test-token');
          expect(jsonDecode(r.body), {'message': 'aventura', 'history': []});
          return reply();
        }),
      );
      addTearDown(api.dispose);
      final chat = AssistantConversation(api);
      addTearDown(chat.dispose);
      await chat.send('aventura');
      expect(chat.messages.length, 2);
      expect(chat.messages.last.products.single.id, 1);
      expect(chat.messages.last.products.single.consoleId, 1);
      expect(chat.busy, false);
    },
  );
  test(
    'Vacíos y mensajes largos no hacen llamadas; el historial está limitado',
    () async {
      var calls = 0;
      final api = ApiService(
        tokenProvider: () async => 'test',
        client: MockClient((r) async {
          calls++;
          return reply();
        }),
      );
      addTearDown(api.dispose);
      final chat = AssistantConversation(api);
      addTearDown(chat.dispose);
      await chat.send(' ');
      await chat.send('x' * 1001);
      expect(calls, 0);
      for (var i = 0; i < 6; i++) {
        await chat.send('aventura');
      }
      expect(calls, 6);
      await chat.send('otro');
      expect(calls, 6);
      expect(chat.error, contains('nueva conversación'));
    },
  );
  test(
    'Errores conservan el mensaje y reintentar no duplica el historial',
    () async {
      var calls = 0;
      final bodies = <String>[];
      final api = ApiService(
        tokenProvider: () async => 'test',
        client: MockClient((r) async {
          bodies.add(r.body);
          calls++;
          if (calls == 1) throw TimeoutException('offline');
          return reply();
        }),
      );
      addTearDown(api.dispose);
      final chat = AssistantConversation(api);
      addTearDown(chat.dispose);
      await chat.send('aventura');
      expect(chat.messages.length, 1);
      expect(chat.error, isNotNull);
      await chat.retry();
      expect(chat.messages.length, 2);
      expect(bodies.first, bodies.last);
      expect(chat.error, isNull);
      chat.reset();
      expect(chat.messages, isEmpty);
      expect(chat.hasPending, false);
    },
  );
  test(
    'Cuota agotada y acceso rechazado no se convierten en respuestas',
    () async {
      for (final status in [429, 403, 502, 503]) {
        final api = ApiService(
          tokenProvider: () async => 'test',
          client: MockClient(
            (_) async => http.Response('{"message":"No disponible"}', status),
          ),
        );
        final chat = AssistantConversation(api);
        await chat.send('aventura');
        expect(chat.messages.length, 1);
        expect(
          chat.error,
          status == 403
              ? 'Tu cuenta no tiene permiso para esta operación.'
              : 'No disponible',
        );
        expect(chat.busy, false);
        chat.dispose();
        api.dispose();
      }
    },
  );
  test(
    'Pulsaciones repetidas envían una sola solicitud mientras se responde',
    () async {
      final waiting = Completer<http.Response>();
      var calls = 0;
      final api = ApiService(
        tokenProvider: () async => 'test',
        client: MockClient((_) async {
          calls++;
          return waiting.future;
        }),
      );
      addTearDown(api.dispose);
      final chat = AssistantConversation(api);
      addTearDown(chat.dispose);
      final first = chat.send('aventura');
      await Future<void>.delayed(Duration.zero);
      await chat.send('otro');
      await chat.retry();
      expect(calls, 1);
      waiting.complete(reply());
      await first;
      expect(chat.messages.length, 2);
    },
  );
}
