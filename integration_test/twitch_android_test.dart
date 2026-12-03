import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:login_rive_animation/firebase_options.dart';
import 'package:login_rive_animation/screens/login_screen.dart';
import 'package:login_rive_animation/screens/products_screen.dart';
import 'package:login_rive_animation/services/twitch_auth_service.dart';
import 'package:login_rive_animation/theme/venus_theme.dart';
import 'package:rive/rive.dart' as rive;
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../test/twitch_auth_test.dart' as oauth;
import '../test/login_robot_test.dart' show loadRobot;

const uid = '67eff522-5650-4690-abab-1e85b38475b2';
const email = 'twitch-fixture@correo.test';

Future<void> until(WidgetTester tester, bool Function() ready) async {
  for (var i = 0; i < 300; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    if (ready()) return;
  }
  fail('No finalizó la transición de Twitch.');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  late HttpServer backend;
  late String token;
  var role = 'CLIENTE';
  var pkceExchanges = 0;
  var backendValidations = 0;
  var logouts = 0;
  final user = {
    'id': uid,
    'aud': 'authenticated',
    'role': 'authenticated',
    'email': email,
    'created_at': '2026-12-01T12:00:00Z',
    'app_metadata': {
      'provider': 'twitch',
      'providers': ['twitch'],
    },
    'user_metadata': {'full_name': 'Twitch Android Fixture'},
  };

  setUpAll(() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    await FirebaseAuth.instance.useAuthEmulator(
      '127.0.0.1',
      9099,
      automaticHostMapping: false,
    );
    String encode(Object value) =>
        base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    token =
        '${encode({'alg': 'HS256', 'typ': 'JWT'})}.${encode({'sub': uid, 'exp': now + 3600, 'iat': now, 'role': 'authenticated', 'aud': 'authenticated', 'iss': '${TwitchAuthService.projectUrl}/auth/v1'})}.test-signature';
    await TwitchAuthService.initialize(
      localStorage: const sb.EmptyLocalStorage(),
      httpClient: MockClient((request) async {
        expectSync(request.headers['apikey'], TwitchAuthService.publicKey);
        if (request.url.path.endsWith('/token')) {
          final body = jsonDecode(request.body) as Map;
          expectSync(body['auth_code'], 'controlled-android-code');
          expectSync(body['code_verifier'], isNotEmpty);
          pkceExchanges++;
          return http.Response(
            jsonEncode({
              'access_token': token,
              'refresh_token': 'controlled-refresh-token',
              'token_type': 'bearer',
              'expires_in': 3600,
              'user': user,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/logout')) {
          logouts++;
          return http.Response('', 204);
        }
        return http.Response(
          jsonEncode(user),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    backend = await HttpServer.bind(InternetAddress.loopbackIPv4, 8765);
    backend.listen((request) async {
      expectSync(request.headers.value('authorization'), 'Bearer $token');
      request.response.headers.contentType = ContentType.json;
      if (request.uri.path == '/auth/me') {
        backendValidations++;
        request.response.write(
          jsonEncode({
            'uid': 'twitch:$uid',
            'role': role,
            'canManageCatalog': role != 'CLIENTE',
          }),
        );
      } else {
        request.response.write(
          jsonEncode([
            {
              'gameId': 1,
              'title': 'Catálogo Twitch verificado',
              'price': 99.5,
              'stock': 3,
              'category': 'Aventura',
              'consoleId': 1,
              'consoleName': 'PC',
            },
          ]),
        );
      }
      await request.response.close();
    });
  });
  tearDownAll(() async {
    await backend.close(force: true);
    await sb.Supabase.instance.dispose();
  });
  oauth.main();

  Future<void> mount(
    WidgetTester tester, {
    required bool nativeCallback,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: venusTheme(),
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: LoginScreen(
          twitchLogin: () => TwitchAuthService.signIn(
            launch: () async {
              await TwitchAuthService.client!.auth.getOAuthSignInUrl(
                provider: sb.OAuthProvider.twitch,
                redirectTo: TwitchAuthService.redirectUrl,
              );
              if (nativeCallback) {
                // The host injects an Android VIEW intent, handled by app_links + SDK.
                debugPrint('TWITCH_ANDROID_WAITING_CALLBACK');
              } else {
                await TwitchAuthService.client!.auth.getSessionFromUrl(
                  Uri.parse(
                    '${TwitchAuthService.redirectUrl}?code=controlled-android-code',
                  ),
                );
              }
              return true;
            },
          ),
        ),
      ),
    );
    await loadRobot(tester);
  }

  testWidgets(
    'Android VIEW → PKCE → CLIENTE → happy → catálogo → perfil → logout',
    (tester) async {
      role = 'CLIENTE';
      await mount(tester, nativeCallback: true);
      final board = tester
          .widget<rive.Rive>(find.byKey(const ValueKey('login-robot-artwork')))
          .artboard;
      final button = find.byKey(const ValueKey('login-twitch'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await until(
        tester,
        () => board.animationControllers.whereType<rive.SimpleAnimation>().any(
          (controller) =>
              controller.isActive && controller.animationName == 'happy',
        ),
      );
      expect(backendValidations, greaterThan(0));
      expect(TwitchAuthService.active, isTrue);
      expect(pkceExchanges, 1);
      expect(
        board.animationControllers
            .whereType<rive.SimpleAnimation>()
            .where((c) => c.isActive)
            .map((c) => c.animationName),
        contains('happy'),
      );
      await until(
        tester,
        () => find.text('Catálogo Twitch verificado').evaluate().isNotEmpty,
      );
      expect(find.byType(ProductsScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.text('Nuevo videojuego'), findsNothing);
      expect(find.text('Carrito'), findsOneWidget);
      await tester.tap(find.text('Mi cuenta'));
      await tester.pump();
      expect(find.text(email), findsOneWidget);
      expect(find.text('Twitch Android Fixture'), findsOneWidget);
      await tester.ensureVisible(find.text('Información de la cuenta'));
      await tester.tap(find.text('Información de la cuenta'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('UID: twitch:$uid'), findsOneWidget);
      await tester.ensureVisible(find.text('Cerrar sesión'));
      await tester.tap(find.text('Cerrar sesión'));
      await until(tester, () => find.byType(LoginScreen).evaluate().isNotEmpty);
      expect(TwitchAuthService.active, isFalse);
      expect(TwitchAuthService.client!.auth.currentSession, isNull);
      expect(FirebaseAuth.instance.currentUser, isNull);
      expect(logouts, 1);
      expect(
        Navigator.of(tester.element(find.byType(LoginScreen))).canPop(),
        isFalse,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('Un rol ADMIN recibido se rechaza antes de happy y catálogo', (
    tester,
  ) async {
    role = 'ADMIN';
    await mount(tester, nativeCallback: false);
    final board = tester
        .widget<rive.Rive>(find.byKey(const ValueKey('login-robot-artwork')))
        .artboard;
    final button = find.byKey(const ValueKey('login-twitch'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await until(
      tester,
      () => find
          .text('No se pudo iniciar sesión con Twitch. Intenta nuevamente.')
          .evaluate()
          .isNotEmpty,
    );
    expect(TwitchAuthService.active, isFalse);
    expect(find.byType(ProductsScreen), findsNothing);
    expect(
      board.animationControllers
          .whereType<rive.SimpleAnimation>()
          .where((c) => c.isActive)
          .map((c) => c.animationName),
      contains('sad'),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
