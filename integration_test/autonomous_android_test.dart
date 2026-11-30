import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:login_rive_animation/firebase_options.dart';
import 'package:login_rive_animation/screens/login_screen.dart';
import 'package:login_rive_animation/theme/venus_theme.dart';

import '../test/storefront_checkout_test.dart' as checkout;
import '../test/assistant_widget_test.dart' as assistant;
import '../test/storefront_test.dart' show mount, pumpUi;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  checkout.main();
  assistant.main();
  testWidgets(
    'Firebase Authentication Emulator: registro, login, recuperación y cierre reales en SDK Android',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Text('Verificación de autenticación emulada')),
        ),
      );
      await tester.pump();
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      final auth = FirebaseAuth.instance;
      await auth.useAuthEmulator('10.0.2.2', 9099);
      final email =
          'android-${DateTime.now().microsecondsSinceEpoch}@tecdesoftware.edu.mx';
      const password = 'TemporalSegura1!';
      final created = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      expect(created.user, isNotNull);
      final uid = created.user!.uid;
      await auth.signOut();
      expect(auth.currentUser, isNull);
      await expectLater(
        auth.signInWithEmailAndPassword(email: email, password: 'incorrecta'),
        throwsA(isA<FirebaseAuthException>()),
      );
      final signed = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      expect(signed.user!.uid, uid);
      await auth.sendPasswordResetEmail(email: email);
      await auth.currentUser!.delete();
      await auth.signOut();
      expect(auth.currentUser, isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('Capturas autónomas y navegación con teclado', (tester) async {
    await captureEvidence(tester, binding);
  });
}

Future<void> captureEvidence(
  WidgetTester tester,
  IntegrationTestWidgetsFlutterBinding binding,
) async {
  await binding.convertFlutterSurfaceToImage();
  await tester.pumpWidget(
    MaterialApp(
      theme: venusTheme(),
      debugShowCheckedModeBanner: false,
      home: const LoginScreen(),
    ),
  );
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await binding.takeScreenshot('01-inicio-sesion');
  final api = assistant.fixture();
  addTearDown(api.dispose);
  await mount(tester, api);
  await assistant.robot(tester);
  await binding.takeScreenshot('02-catalogo');
  await tester.tap(find.byKey(const ValueKey('switch-robot-tap')));
  await pumpUi(tester);
  await binding.takeScreenshot('03-play-assistant');
  await tester.tap(find.text('Juegos por menos de \$500'));
  await pumpUi(tester);
  await binding.takeScreenshot('04-recomendaciones');
  await tester.ensureVisible(find.text('Agregar al carrito'));
  await pumpUi(tester);
  await tester.tap(find.text('Agregar al carrito'));
  await pumpUi(tester);
  await tester.tap(find.text('Carrito'));
  await pumpUi(tester);
  await binding.takeScreenshot('05-carrito');
  await tester.tap(find.text('Mi cuenta'));
  await pumpUi(tester);
  await binding.takeScreenshot('06-mi-cuenta');
  await tester.tap(find.text('Catálogo'));
  await pumpUi(tester);
  await tester.tap(find.byKey(const ValueKey('assistant-input')));
  await pumpUi(tester);
  // El IME vive en otro proceso: necesita tiempo real, no solo frames de prueba.
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 3)));
  await tester.pump();
  expect(
    tester.view.viewInsets.bottom,
    greaterThan(0),
  );
  await binding.takeScreenshot('07-teclado-chat');
  expect(tester.takeException(), isNull);
  await tester.pumpWidget(const SizedBox());
}
