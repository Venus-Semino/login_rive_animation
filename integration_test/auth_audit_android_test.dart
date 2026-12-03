import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:login_rive_animation/services/api_service.dart';

import '../test/storefront_test.dart' show mount;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:login_rive_animation/firebase_options.dart';
import 'package:login_rive_animation/main.dart';
import 'package:login_rive_animation/screens/login_screen.dart';
import 'package:login_rive_animation/screens/products_screen.dart';
import 'package:rive/rive.dart' as rive;

import '../test/auth_support_test.dart' as forms;
import '../test/login_robot_test.dart' show loadRobot;

class LocalTransport extends http.BaseClient {
  LocalTransport(this.port);
  final int port;
  final http.Client inner = http.Client();
  @override
  Future<http.StreamedResponse> send(http.BaseRequest original) {
    final request = http.Request(
      original.method,
      Uri.parse('http://127.0.0.1:$port${original.url.path}'),
    );
    request.headers.addAll(original.headers);
    return inner.send(request);
  }

  @override
  void close() => inner.close();
}

Future<void> until(WidgetTester tester, bool Function() ready) async {
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    if (ready()) return;
  }
  fail('La transición esperada no finalizó.');
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  forms.main();
  testWidgets(
    'TCP real: servidor apagado, mensaje amigable y recuperación con Reintentar',
    (tester) async {
      final reservation = await HttpServer.bind(
        InternetAddress.loopbackIPv4,
        0,
      );
      final port = reservation.port;
      await reservation.close(force: true);
      final api = ApiService(
        client: LocalTransport(port),
        tokenProvider: () async => 'test-only',
      );
      addTearDown(api.dispose);
      await mount(tester, api);
      await until(
        tester,
        () => find.text('Servidor no disponible').evaluate().isNotEmpty,
      );
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        request.response.headers.contentType = ContentType.json;
        request.response.write(
          jsonEncode(
            request.uri.path == '/auth/me'
                ? {'canManageCatalog': false}
                : [
                    {
                      'gameId': 99,
                      'title': 'Catálogo de prueba recuperado',
                      'price': 100,
                      'stock': 3,
                      'category': 'Prueba',
                      'consoleId': 1,
                      'consoleName': 'PC',
                    },
                  ],
          ),
        );
        await request.response.close();
      });
      await tester.ensureVisible(find.text('Reintentar'));
      await tester.tap(find.text('Reintentar'));
      await until(
        tester,
        () => find.text('Catálogo de prueba recuperado').evaluate().isNotEmpty,
      );
      expect(find.text('Servidor no disponible'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'Login SDK Firebase emulado, sad/happy originales, reemplazo y logout real',
    (tester) async {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      final auth = FirebaseAuth.instance;
      await auth.useAuthEmulator(
        const String.fromEnvironment(
          'AUTH_EMULATOR_HOST',
          defaultValue: '10.0.2.2',
        ),
        9099,
        automaticHostMapping: false,
      );
      final email =
          'audit-${DateTime.now().microsecondsSinceEpoch}@tecdesoftware.edu.mx';
      const password = 'TemporalSegura1!';
      await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await auth.signOut();
      addTearDown(() async {
        // Solo la cuenta emulada creada por esta prueba; nunca cuentas de producción.
        if (auth.currentUser == null) {
          await auth.signInWithEmailAndPassword(
            email: email,
            password: password,
          );
        }
        await auth.currentUser!.delete();
        await auth.signOut();
      });
      await tester.pumpWidget(const MainApp());
      await loadRobot(tester);
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), email);
      await tester.enterText(fields.at(1), 'Incorrecta1!');
      await tester.ensureVisible(find.byKey(const ValueKey('login-submit')));
      await tester.tap(find.byKey(const ValueKey('login-submit')));
      await until(
        tester,
        () => find.text('Credenciales inválidas').evaluate().isNotEmpty,
      );
      final board = tester
          .widget<rive.Rive>(find.byKey(const ValueKey('login-robot-artwork')))
          .artboard;
      expect(
        (board.animationControllers.singleWhere(
          (c) => c.isActive,
        ) as rive.SimpleAnimation).animationName,
        'sad',
      );
      // Tras deshabilitar/habilitar el campo, el stub TestTextInput nativo puede
      // conservar un cliente obsoleto. Esta prueba comprueba auth y navegación;
      // el IME real se comprueba en keyboard_android_test.dart.
      tester
              .widget<TextField>(find.byKey(const ValueKey('login-password')))
              .controller!
              .text =
          password;
      await tester.pump();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('login-password')))
            .controller!
            .text,
        password,
      );
      await tester.ensureVisible(find.byKey(const ValueKey('login-submit')));
      await tester.tap(find.byKey(const ValueKey('login-submit')));
      await until(tester, () => auth.currentUser != null);
      await tester.pump();
      expect(
        (board.animationControllers.singleWhere(
          (c) => c.isActive,
        ) as rive.SimpleAnimation).animationName,
        'happy',
      );
      await until(
        tester,
        () => find.byType(ProductsScreen).evaluate().isNotEmpty,
      );
      await until(tester, () => find.byType(LoginScreen).evaluate().isEmpty);
      expect(
        Navigator.of(tester.element(find.byType(ProductsScreen))).canPop(),
        false,
      );
      await tester.tap(find.text('Mi cuenta'));
      await tester.pump();
      expect(find.text(email), findsOneWidget);
      await tester.ensureVisible(find.text('Información de la cuenta'));
      await tester.tap(find.text('Información de la cuenta'));
      await tester.pump();
      expect(find.text('UID: ${auth.currentUser!.uid}'), findsOneWidget);
      await tester.ensureVisible(find.text('Cerrar sesión'));
      await tester.tap(find.text('Cerrar sesión'));
      await until(tester, () => find.byType(LoginScreen).evaluate().isNotEmpty);
      expect(auth.currentUser, isNull);
      expect(
        Navigator.of(tester.element(find.byType(LoginScreen))).canPop(),
        false,
      );
      await binding.convertFlutterSurfaceToImage();
      await tester.pump();
      await binding.takeScreenshot('13-auth-audit-login');
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('Google: SDK Firebase acepta credencial exclusivamente emulada', (
    tester,
  ) async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    final auth = FirebaseAuth.instance;
    await auth.useAuthEmulator(
      const String.fromEnvironment(
        'AUTH_EMULATOR_HOST',
        defaultValue: '10.0.2.2',
      ),
      9099,
      automaticHostMapping: false,
    );
    String encode(Map<String, dynamic> value) =>
        base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final token =
        '${encode({'alg': 'none', 'typ': 'JWT'})}.${encode({'iss': 'https://accounts.google.com', 'aud': 'emulator-only', 'sub': 'google-emulator-$now', 'email': 'google-$now@correo.test', 'email_verified': true, 'iat': now, 'exp': now + 3600})}.';
    try {
      final signed = await auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: token),
      );
      expect(
        signed.user!.providerData.any(
          (provider) => provider.providerId == 'google.com',
        ),
        isTrue,
      );
    } finally {
      if (auth.currentUser != null) await auth.currentUser!.delete();
      await auth.signOut();
    }
  });
}
