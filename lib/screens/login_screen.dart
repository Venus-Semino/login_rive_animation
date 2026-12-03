import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../services/google_auth_service.dart';
import '../services/twitch_auth_service.dart';
import '../services/api_service.dart';
import '../widgets/login_robot.dart';
import 'auth_support_screen.dart';

import '../widgets/ambient_background.dart';
import '../theme/venus_theme.dart';

import 'dart:async'; // 3.1 importar variable

import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthState, AuthChangeEvent;

import 'package:login_rive_animation/screens/products_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.twitchLogin});

  final Future<void> Function()? twitchLogin;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  //control para mostrar y ocultar contraseña
  bool _isObscure = true;

  final _robot = LoginRobotController();
  final _google = GoogleAuthService();

  //3.2 timer para detener el recorrido de la mirada
  Timer? _typingDebounce;
  StreamSubscription<AuthState>? _twitchAuthSubscription;

  // 2.1 Crear variables para FocusNode
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode(); // focusNode, ciclo de vida de un widget

  /// 4.1 Controllers para manipular lo que escribe el usuario
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  //4.2 Errores para mostrar en la UI
  //para que se conecte
  String? loginError;
  bool isLoading = false;

  Future<void> _onLogin() async {
    if (isLoading) return;
    final email = emailCtrl.text.trim();
    final password = passCtrl.text;
    FocusScope.of(context).unfocus();
    _typingDebounce?.cancel();
    _robot.reset();

    // Login only checks presence. Firebase validates the credentials.
    if (email.isEmpty || password.isEmpty) {
      setState(() => loginError = 'Credenciales inválidas');
      _robot.fail();
      return;
    }
    setState(() {
      isLoading = true;
      loginError = null;
    });
    try {
      await TwitchAuthService.signOut();
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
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
    if (kDebugMode) debugPrint('VenusAuth stage=happy');
    _robot.succeed();
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const ProductsScreen()),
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
      await TwitchAuthService.signOut();
      final result = await _google.signIn(FirebaseAuth.instance);
      if (!mounted) return;
      if (result == null) {
        if (kDebugMode) debugPrint('GoogleAuth stage=canceled');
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
    if (kDebugMode) debugPrint('GoogleAuth stage=navigation_requested');
    await _celebrateAndNavigate();
  }

  Future<void> _onTwitchLogin() async {
    if (isLoading) return;
    FocusScope.of(context).unfocus();
    _typingDebounce?.cancel();
    _robot.reset();
    setState(() {
      isLoading = true;
      loginError = null;
    });
    try {
      if (widget.twitchLogin != null) {
        await widget.twitchLogin!();
      } else {
        await TwitchAuthService.signIn();
      }
      await _validateTwitchSession();
      await _celebrateAndNavigate();
    } catch (_) {
      try {
        await TwitchAuthService.signOut();
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        isLoading = false;
        loginError = TwitchAuthService.configured
            ? 'No se pudo iniciar sesión con Twitch. Intenta nuevamente.'
            : 'Falta configurar la clave pública de Supabase.';
      });
      _robot.fail();
    }
  }

  Future<void> _validateTwitchSession() async {
    final user = TwitchAuthService.client?.auth.currentUser;
    if (!TwitchAuthService.active || user == null) {
      throw StateError('No hay una sesión válida de Twitch.');
    }
    final api = ApiService();
    try {
      await api.verifyTwitchSession(user.id);
      if (kDebugMode) debugPrint('VenusAuth stage=client_validated');
    } finally {
      api.dispose();
    }
    await FirebaseAuth.instance.signOut();
  }

  Future<void> _restoreTwitchSession() async {
    if (!mounted || isLoading) return;
    setState(() => isLoading = true);
    try {
      await _validateTwitchSession();
      await _celebrateAndNavigate();
    } catch (_) {
      try {
        await TwitchAuthService.signOut();
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        isLoading = false;
        loginError =
            'Tu sesión de Twitch no fue aceptada. Vuelve a iniciar sesión.';
      });
      _robot.fail();
    }
  }

  Future<void> _openAuthSupport(bool registration) async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AuthSupportScreen(
          registration: registration,
          initialEmail: emailCtrl.text.trim(),
        ),
      ),
    );
    if (mounted && created == true) {
      passCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cuenta creada. Inicia sesión para continuar.'),
        ),
      );
    }
  }

  // 2.2 Crear los oyentes (listeners)
  @override
  void initState() {
    super.initState();
    // Android can deliver the OAuth callback after the initial frame.
    _twitchAuthSubscription = TwitchAuthService.client?.auth.onAuthStateChange
        .listen(
          (state) {
            if (state.event == AuthChangeEvent.signedIn &&
                TwitchAuthService.active &&
                mounted &&
                !isLoading) {
              unawaited(_restoreTwitchSession());
            }
          },
          onError: (
            Object _,
          ) {}, // The active OAuth flow displays callback errors.
        );
    if (TwitchAuthService.active) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_restoreTwitchSession());
      });
    }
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
  Widget build(BuildContext context) => Scaffold(
    body: AmbientBackground(
      child: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'VENUS / PLAY',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3,
                        color: venusBlue,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Bienvenido de vuelta',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: venusInk,
                      ),
                    ),
                    SizedBox(
                      height: 300,
                      child: Transform.scale(
                        key: const ValueKey('login-robot-scale'),
                        scale: 1.25,
                        child: LoginRobot(controller: _robot),
                      ),
                    ),
                    TextField(
                      key: const ValueKey('login-email'),
                      controller: emailCtrl,
                      focusNode: _emailFocus,
                      enabled: !isLoading,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.username],
                      textInputAction: TextInputAction.next,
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
                    const SizedBox(height: 16),
                    TextField(
                      key: const ValueKey('login-password'),
                      controller: passCtrl,
                      focusNode: _passwordFocus,
                      enabled: !isLoading,
                      obscureText: _isObscure,
                      autofillHints: const [AutofillHints.password],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _onLogin(),
                      onChanged: (_) =>
                          _robot.focusPassword(hidden: _isObscure),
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
                        onPressed: isLoading
                            ? null
                            : () => _openAuthSupport(false),
                        child: const Text('¿Olvidaste tu contraseña?'),
                      ),
                    ),
                    if (loginError != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            loginError!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    FilledButton(
                      key: const ValueKey('login-submit'),
                      onPressed: isLoading ? null : _onLogin,
                      child: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Iniciar sesión'),
                    ),
                    TextButton(
                      onPressed: isLoading
                          ? null
                          : () => _openAuthSupport(true),
                      child: const Text('Crear una cuenta'),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('login-twitch'),
                      onPressed: isLoading ? null : _onTwitchLogin,
                      icon: const Icon(Icons.videogame_asset_outlined),
                      label: const Text('Continuar con Twitch'),
                    ),
                    if (_google.supported) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: isLoading ? null : _onGoogleLogin,
                        icon: const Icon(Icons.account_circle_outlined),
                        label: const Text('Continuar con Google'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  void dispose() {
    unawaited(_twitchAuthSubscription?.cancel());
    _typingDebounce?.cancel();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
    _robot.dispose();
    super.dispose();
  }
}
