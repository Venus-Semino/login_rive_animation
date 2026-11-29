import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_rive_animation/screens/login_screen.dart';
import 'package:login_rive_animation/screens/signup_screen.dart';
import 'package:login_rive_animation/services/google_auth_service.dart';
import 'package:login_rive_animation/widgets/login_robot.dart';
import 'package:login_rive_animation/widgets/password_reset_dialog.dart';
import 'package:login_rive_animation/theme/app_theme.dart';

class Credential extends Fake implements UserCredential {}

class Auth extends Fake implements FirebaseAuth {
  final signedIn = Completer<UserCredential>();
  String? registeredEmail;
  String? resetEmail;
  int signouts = 0;
  @override
  User? get currentUser => null;
  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) => signedIn.future;
  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    registeredEmail = email;
    return Credential();
  }

  @override
  Future<void> signOut() async {
    signouts++;
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    ActionCodeSettings? actionCodeSettings,
  }) async {
    resetEmail = email;
  }
}

class Google extends Fake implements GoogleAuthService {
  final result = Completer<UserCredential?>();
  @override
  bool get supported => true;
  @override
  Future<UserCredential?> signIn(FirebaseAuth auth) => result.future;
}

Future<void> mount(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(MaterialApp(theme: AppTheme.dark, home: screen));
  await tester.pump();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump();
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(finder);
  await tester.pump();
}

void main() {
  testWidgets(
    'Login failure remains global and plays sad after Firebase rejects',
    (tester) async {
      final auth = Auth();
      await mount(tester, LoginScreen(auth: auth));
      await tester.enterText(
        find.byKey(const ValueKey('login-email')),
        'test@contract.test',
      );
      await tester.enterText(
        find.byKey(const ValueKey('login-password')),
        'test',
      );
      await tapVisible(tester, find.byKey(const ValueKey('login-submit')));
      expect(find.byType(CircularProgressIndicator), findsWidgets);
      auth.signedIn.completeError(
        FirebaseAuthException(code: 'user-not-found'),
      );
      await tester.pump();
      expect(find.text('Credenciales inválidas'), findsOneWidget);
      expect(
        tester.widget<LoginRobot>(find.byType(LoginRobot)).controller.reaction,
        RobotReaction.failure,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );
  for (final googleLogin in [false, true]) {
    testWidgets(
      'Firebase confirmation precedes happy and 1200ms navigation (${googleLogin ? 'Google' : 'password'})',
      (tester) async {
        final auth = Auth();
        final google = Google();
        await mount(tester, LoginScreen(auth: auth, googleAuth: google));
        if (googleLogin) {
          await tapVisible(tester, find.byKey(const ValueKey('google-login')));
        } else {
          await tester.enterText(
            find.byKey(const ValueKey('login-email')),
            'test@contract.test',
          );
          await tester.enterText(
            find.byKey(const ValueKey('login-password')),
            'test',
          );
          await tapVisible(tester, find.byKey(const ValueKey('login-submit')));
        }
        final robot = tester
            .widget<LoginRobot>(find.byType(LoginRobot))
            .controller;
        expect(robot.reaction, isNot(RobotReaction.success));
        if (googleLogin) {
          google.result.complete(Credential());
        } else {
          auth.signedIn.complete(Credential());
        }
        await tester.pump();
        expect(robot.reaction, RobotReaction.success);
        await tester.pump(const Duration(milliseconds: 1199));
        expect(find.byType(LoginScreen), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 2));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byType(LoginScreen), findsNothing);
        expect(
          tester.state<NavigatorState>(find.byType(Navigator)).canPop(),
          isFalse,
        );
        await tester.pumpWidget(const SizedBox());
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'Google cancellation stays in login without revealing an auth error',
    (tester) async {
      final google = Google();
      await mount(tester, LoginScreen(auth: Auth(), googleAuth: google));
      await tapVisible(tester, find.byKey(const ValueKey('google-login')));
      google.result.complete(null);
      await tester.pump();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Credenciales inválidas'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Institutional registration validates, creates account and signs out',
    (tester) async {
      final auth = Auth();
      await mount(tester, SignUpScreen(auth: auth));
      await tester.enterText(
        find.byKey(const ValueKey('signup-email')),
        'outside@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('signup-password')),
        'weak',
      );
      await tapVisible(tester, find.byKey(const ValueKey('signup-submit')));
      expect(
        find.text('Usa un correo terminado en @tecdesoftware.edu.mx.'),
        findsOneWidget,
      );
      expect(auth.registeredEmail, isNull);
      await tester.enterText(
        find.byKey(const ValueKey('signup-email')),
        'STUDENT@tecdesoftware.edu.mx',
      );
      await tester.enterText(
        find.byKey(const ValueKey('signup-password')),
        'Secure123!',
      );
      await tester.enterText(
        find.byKey(const ValueKey('signup-confirm-password')),
        'Secure123!',
      );
      await tapVisible(tester, find.byKey(const ValueKey('signup-submit')));
      await tester.pump();
      expect(auth.registeredEmail, 'student@tecdesoftware.edu.mx');
      expect(auth.signouts, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('Reset uses Firebase and a generic confirmation', (tester) async {
    final auth = Auth();
    await mount(
      tester,
      Scaffold(
        body: PasswordResetDialog(
          auth: auth,
          initialEmail: 'test@contract.test',
        ),
      ),
    );
    await tester.tap(find.text('Enviar'));
    await tester.pump();
    expect(auth.resetEmail, 'test@contract.test');
    expect(find.textContaining('Si el correo corresponde'), findsOneWidget);
    expect(find.text('Cerrar'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'Google authentication failure plays sad and shows a generic message',
    (tester) async {
      final google = Google();
      await mount(tester, LoginScreen(auth: Auth(), googleAuth: google));
      await tapVisible(tester, find.byKey(const ValueKey('google-login')));
      google.result.completeError(
        FirebaseAuthException(code: 'operation-not-allowed'),
      );
      await tester.pump();
      expect(
        find.text('No se pudo iniciar sesión con Google. Intenta nuevamente.'),
        findsOneWidget,
      );
      expect(
        tester.widget<LoginRobot>(find.byType(LoginRobot)).controller.reaction,
        RobotReaction.failure,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );
}
