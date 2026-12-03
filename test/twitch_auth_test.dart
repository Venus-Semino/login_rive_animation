import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:login_rive_animation/services/api_service.dart';
import 'package:login_rive_animation/services/twitch_auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

AuthState signedIn([String provider = 'twitch']) => AuthState(
  AuthChangeEvent.signedIn,
  Session(
    accessToken: 'test-only',
    tokenType: 'bearer',
    user: User(
      id: 'test-id',
      appMetadata: {'provider': provider},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '',
    ),
  ),
);

void main() {
  test('Web conserva el origen y elimina parámetros OAuth de la redirección', () {
    expect(
      TwitchAuthService.webRedirectUrl(
        Uri.parse(
          'http://localhost:3000/?code=private-code#access_token=private-token',
        ),
      ),
      'http://localhost:3000/',
    );
    expect(
      TwitchAuthService.webRedirectUrl(Uri.parse('https://venus.example/app')),
      'https://venus.example/',
    );
  });
  test('La redirección Android es un URI válido y conserva host y ruta', () {
    final uri = Uri.parse(TwitchAuthService.redirectUrl);
    expect(uri.scheme, 'com.example.loginriveanimation');
    expect(uri.host, 'login-callback');
    expect(uri.path, '/');
  });
  test('Solo acepta claves públicas; rechaza service_role y claves secretas', () {
    String jwt(String role) =>
        'header.${base64Url.encode(utf8.encode(jsonEncode({'role': role})))}.signature';
    expect(TwitchAuthService.isPublicKey(TwitchAuthService.publicKey), isTrue);
    expect(TwitchAuthService.isPublicKey(jwt('anon')), isTrue);
    for (final key in ['', 'sb_secret_test', jwt('service_role'), 'invalid']) {
      expect(TwitchAuthService.isPublicKey(key), isFalse);
    }
  });

  test(
    'Escucha antes de abrir navegador y libera el listener tras éxito',
    () async {
      final changes = StreamController<AuthState>.broadcast(sync: true);
      addTearDown(changes.close);
      await TwitchOAuthFlow.run(
        changes: changes.stream,
        launch: () async {
          expect(changes.hasListener, isTrue);
          changes.add(signedIn());
          return true;
        },
      );
      expect(changes.hasListener, isFalse);
    },
  );

  for (final scenario in ['cancel', 'error', 'timeout', 'provider']) {
    test('OAuth $scenario no autentica y libera el listener', () async {
      final changes = StreamController<AuthState>.broadcast(sync: true);
      addTearDown(changes.close);
      await expectLater(
        TwitchOAuthFlow.run(
          changes: changes.stream,
          timeout: const Duration(milliseconds: 20),
          launch: () async {
            if (scenario == 'error') {
              changes.addError(const AuthException('denied'));
            }
            if (scenario == 'provider') changes.add(signedIn('google'));
            return scenario != 'cancel';
          },
        ),
        throwsA(
          anyOf(
            isA<StateError>(),
            isA<AuthException>(),
            isA<TimeoutException>(),
          ),
        ),
      );
      expect(changes.hasListener, isFalse);
    });
  }

  test(
    'Ignora sesión inicial y refresh; exige nuevo signedIn de Twitch',
    () async {
      final changes = StreamController<AuthState>.broadcast(sync: true);
      addTearDown(changes.close);
      var complete = false;
      final flow = TwitchOAuthFlow.run(
        changes: changes.stream,
        launch: () async {
          changes.add(
            AuthState(AuthChangeEvent.initialSession, signedIn().session),
          );
          changes.add(
            AuthState(AuthChangeEvent.tokenRefreshed, signedIn().session),
          );
          return true;
        },
      ).then((_) => complete = true);
      await Future<void>.delayed(Duration.zero);
      expect(complete, isFalse);
      changes.add(signedIn());
      await flow;
      expect(complete, isTrue);
    },
  );

  for (final data in [
    {'uid': 'twitch:test-id', 'role': 'CLIENTE', 'canManageCatalog': false},
    {'uid': 'firebase:test-id', 'role': 'CLIENTE', 'canManageCatalog': false},
    {'uid': 'twitch:test-id', 'role': 'ADMIN', 'canManageCatalog': true},
    {'canManageCatalog': false},
  ]) {
    test('Valida identidad y permisos completos de Spring: $data', () async {
      final api = ApiService(
        tokenProvider: () async => 'supabase-token',
        client: MockClient((request) async {
          expect(request.url.path, '/auth/me');
          expect(request.headers['Authorization'], 'Bearer supabase-token');
          return http.Response(jsonEncode(data), 200);
        }),
      );
      addTearDown(api.dispose);
      if (data['uid'] == 'twitch:test-id' && data['role'] == 'CLIENTE') {
        await api.verifyTwitchSession('test-id');
      } else {
        await expectLater(
          api.verifyTwitchSession('test-id'),
          throwsA(isA<ApiException>()),
        );
      }
    });
  }
}
