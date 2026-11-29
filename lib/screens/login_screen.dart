import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/glass_components.dart';
import '../widgets/switch_robot.dart';
import '../services/google_auth_service.dart';

import 'package:login_rive_animation/widgets/login_robot.dart';

import 'dart:async'; // 3.1 importar variable

import 'package:firebase_auth/firebase_auth.dart';

import 'package:login_rive_animation/screens/products_screen.dart';
import 'package:login_rive_animation/screens/signup_screen.dart';
import 'package:login_rive_animation/widgets/password_reset_dialog.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.auth, this.googleAuth});

  final FirebaseAuth? auth;
  final GoogleAuthService? googleAuth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  //control para mostrar y ocultar contraseña
  bool _isObscure = true;

  final _robot = LoginRobotController();
  late final _google = widget.googleAuth ?? GoogleAuthService();

  //3.2 timer para detener el recorrido de la mirada
  Timer? _typingDebounce;

  // 2.1 Crear variables para FocusNode
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode(); // focusNode, ciclo de vida de un widget

  /// 4.1 Controllers para manipular lo que escribe el usuario
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  String? loginError;
  bool isLoading = false;

  FirebaseAuth get _auth => widget.auth ?? FirebaseAuth.instance;

  Future<void> _onLogin() async {
    if (isLoading) return;
    final email = emailCtrl.text.trim();
    final password = passCtrl.text;
    FocusScope.of(context).unfocus();
    _typingDebounce?.cancel();
    _robot.reset();

    // Login only checks presence. Firebase validates the credentials.
    if (email.isEmpty || password.isEmpty) {
      setState(() => loginError = 'Completa el correo y la contraseña.');
      return;
    }
    setState(() {
      isLoading = true;
      loginError = null;
    });
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        loginError = 'Credenciales inválidas';
      });
      _robot.fail();
      return;
    }
    await _celebrateAndNavigate();
  }

  Future<void> _celebrateAndNavigate() async {
    if (!mounted) return;
    _robot.succeed();
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ProductsScreen(auth: widget.auth),
      ),
    );
  }

  Future<void> _onGoogleLogin() async {
    if (isLoading) return;
    FocusScope.of(context).unfocus();
    _typingDebounce?.cancel();
    _robot.reset();
    setState(() {
      isLoading = true;
      loginError = null;
    });
    try {
      final result = await _google.signIn(_auth);
      if (!mounted) return;
      if (result == null) {
        setState(() => isLoading = false);
        return;
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        loginError =
            'No se pudo iniciar sesión con Google. Intenta nuevamente.';
      });
      _robot.fail();
      return;
    }
    await _celebrateAndNavigate();
  }

  Future<void> _openSignUp() async {
    if (isLoading) return;
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => SignUpScreen(auth: widget.auth)),
    );
    if (!mounted || created != true) return;
    setState(() => loginError = null);
    passCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Registro exitoso. Inicia sesión para continuar.'),
      ),
    );
  }

  Future<void> _forgotPassword() async {
    if (isLoading) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          PasswordResetDialog(auth: _auth, initialEmail: emailCtrl.text.trim()),
    );
  }

  // 2.2 Crear los oyentes (listeners)
  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(() {
      _typingDebounce?.cancel();
      if (_emailFocus.hasFocus) {
        _robot.focusEmail();
      } else {
        _robot.clearFocus();
      }
    });
    _passwordFocus.addListener(() {
      _typingDebounce?.cancel();
      if (_passwordFocus.hasFocus) {
        _robot.focusPassword(hidden: _isObscure);
      } else {
        _robot.clearFocus();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final hero = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const BrandHeading(
          title: 'Tu próxima partida empieza aquí.',
          subtitle: 'Entra a tu cuenta y descubre el catálogo.',
        ),
        SizedBox(height: 230, child: LoginRobot(controller: _robot)),
        GlassPanel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: SwitchRobot(authRobot: _robot, enabled: !isLoading),
        ),
      ],
    );
    final form = GlassPanel(
      blur: true,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Bienvenido de nuevo',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text('Inicia sesión para continuar.'),
            const SizedBox(height: 28),
            TextField(
              key: const ValueKey('login-email'),
              controller: emailCtrl,
              focusNode: _emailFocus,
              enabled: !isLoading,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              onSubmitted: (_) => _passwordFocus.requestFocus(),
              onChanged: (value) {
                _robot.trackEmail(value.length);
                _typingDebounce?.cancel();
                _typingDebounce = Timer(const Duration(seconds: 3), () {
                  if (mounted && !isLoading) _robot.reset();
                });
              },
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
                prefixIcon: Icon(Icons.alternate_email),
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              key: const ValueKey('login-password'),
              controller: passCtrl,
              focusNode: _passwordFocus,
              enabled: !isLoading,
              autofillHints: const [AutofillHints.password],
              obscureText: _isObscure,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _onLogin(),
              onChanged: (_) => _robot.focusPassword(hidden: _isObscure),
              decoration: InputDecoration(
                labelText: 'Contraseña',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: _isObscure
                      ? 'Mostrar contraseña'
                      : 'Ocultar contraseña',
                  onPressed: isLoading
                      ? null
                      : () {
                          setState(() => _isObscure = !_isObscure);
                          if (_passwordFocus.hasFocus) {
                            _robot.focusPassword(hidden: _isObscure);
                          }
                        },
                  icon: Icon(
                    _isObscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: isLoading ? null : _forgotPassword,
                child: const Text('Forgot password?'),
              ),
            ),
            if (loginError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    loginError!,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
              ),
            NeonButton(
              key: const ValueKey('login-submit'),
              label: 'Login',
              icon: Icons.login,
              loading: isLoading,
              onPressed: isLoading ? null : _onLogin,
            ),
            if (_google.supported) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: Text('o'),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
              ),
              OutlinedButton.icon(
                key: const ValueKey('google-login'),
                onPressed: isLoading ? null : _onGoogleLogin,
                icon: const Icon(Icons.account_circle_outlined),
                label: const Text('Continuar con Google'),
              ),
            ],
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                const Text('¿Todavía no tienes cuenta?'),
                TextButton(
                  onPressed: isLoading ? null : _openSignUp,
                  child: const Text('Sign up'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    return AppSurface(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: constraints.maxWidth < 600 ? 20 : 40,
              vertical: 32,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: constraints.maxWidth >= 900
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(child: hero),
                          const SizedBox(width: 64),
                          Expanded(child: form),
                        ],
                      )
                    : ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 500),
                        child: Column(
                          children: [hero, const SizedBox(height: 28), form],
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _typingDebounce?.cancel();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
    _robot.dispose();
    super.dispose();
  }
}
