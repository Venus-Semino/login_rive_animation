import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_rive_animation/screens/auth_support_screen.dart';
import 'package:login_rive_animation/theme/venus_theme.dart';

class _Credential extends Fake implements UserCredential {}

class _Auth extends Fake implements FirebaseAuth {
  int created = 0, signedOut = 0, sent = 0;
  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    expect(email, 'estudiante@tecdesoftware.edu.mx');
    created++;
    return _Credential();
  }

  @override
  Future<void> signOut() async {
    signedOut++;
    if (signedOut == 1) {
      throw FirebaseAuthException(code: 'network-request-failed');
    }
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    ActionCodeSettings? actionCodeSettings,
  }) async {
    sent++;
    throw FirebaseAuthException(code: 'user-not-found');
  }
}

Future<void> _mount(WidgetTester tester, _Auth auth, bool registration) async {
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
                    AuthSupportScreen(auth: auth, registration: registration),
              ),
            ),
            child: const Text('Abrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Abrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Registro valida y reintenta cerrar sesión sin duplicar la cuenta',
    (tester) async {
      final auth = _Auth();
      await _mount(tester, auth, true);
      await tester.tap(find.widgetWithText(FilledButton, 'Crear cuenta'));
      await tester.pumpAndSettle();
      expect(auth.created, 0);
      expect(find.text('Usa un correo @tecdesoftware.edu.mx.'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'ESTUDIANTE@tecdesoftware.edu.mx',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'ClaveSegura1!');
      await tester.enterText(find.byType(TextFormField).at(2), 'OtraClave1!');
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Crear cuenta'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Crear cuenta'));
      await tester.pumpAndSettle();
      expect(find.text('Las contraseñas no coinciden.'), findsOneWidget);
      expect(auth.created, 0);
      await tester.enterText(find.byType(TextFormField).at(2), 'ClaveSegura1!');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Crear cuenta'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Crear cuenta'));
      await tester.pumpAndSettle();
      expect(auth.created, 1);
      expect(auth.signedOut, 1);
      await tester.tap(find.text('Volver al inicio'));
      await tester.pumpAndSettle();
      expect(auth.created, 1);
      expect(auth.signedOut, 2);
      expect(find.text('Abrir'), findsOneWidget);
    },
  );
  testWidgets(
    'Recuperación valida y confirma sin revelar si existe la cuenta',
    (tester) async {
      final auth = _Auth();
      await _mount(tester, auth, false);
      await tester.tap(find.text('Enviar instrucciones'));
      await tester.pumpAndSettle();
      expect(auth.sent, 0);
      await tester.enterText(find.byType(TextFormField), 'ejemplo@correo.test');
      await tester.tap(find.text('Enviar instrucciones'));
      await tester.pumpAndSettle();
      expect(auth.sent, 1);
      expect(
        find.textContaining('Si el correo corresponde a una cuenta'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
