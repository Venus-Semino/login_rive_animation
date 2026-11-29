import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../widgets/ambient_background.dart';

/// Registro y recuperación reales, con las reglas institucionales del Hito 2.
class AuthSupportScreen extends StatefulWidget {
  const AuthSupportScreen({
    super.key,
    required this.registration,
    this.auth,
    this.initialEmail = '',
  });
  final bool registration;
  final FirebaseAuth? auth;
  final String initialEmail;
  @override
  State<AuthSupportScreen> createState() => _AuthSupportScreenState();
}

class _AuthSupportScreenState extends State<AuthSupportScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  final _password = TextEditingController(),
      _confirmation = TextEditingController();
  bool _busy = false, _created = false, _sent = false, _hidden = true;
  String? _error;
  FirebaseAuth get _auth => widget.auth ?? FirebaseAuth.instance;
  Future<void> _submit() async {
    if (_busy || (!_created && !_form.currentState!.validate())) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (widget.registration) {
        if (!_created) {
          await _auth.createUserWithEmailAndPassword(
            email: _email.text.trim().toLowerCase(),
            password: _password.text,
          );
          _created = true;
        }
        await _auth.signOut();
        if (mounted) Navigator.pop(context, true);
      } else {
        try {
          await _auth.sendPasswordResetEmail(email: _email.text.trim());
        } on FirebaseAuthException catch (e) {
          if (e.code != 'user-not-found') rethrow;
        }
        if (mounted) setState(() => _sent = true);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = _created
              ? 'La cuenta se creó. Reintenta para cerrar la sesión y volver al inicio.'
              : 'No se pudo completar la solicitud. Revisa los datos e inténtalo de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy && !_created,
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          widget.registration ? 'Crear cuenta' : 'Recuperar contraseña',
        ),
      ),
      body: AmbientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_sent) ...[
                        const Text(
                          'Si el correo corresponde a una cuenta, recibirás instrucciones para restablecer tu contraseña.',
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Volver al inicio'),
                        ),
                      ] else ...[
                        if (widget.registration)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 24),
                            child: Text(
                              'Regístrate con tu correo institucional.',
                            ),
                          ),
                        TextFormField(
                          controller: _email,
                          enabled: !_busy && !_created,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          decoration: InputDecoration(
                            labelText: widget.registration
                                ? 'Correo institucional'
                                : 'Correo electrónico',
                          ),
                          validator: (v) {
                            final pattern = widget.registration
                                ? r'^[^\s@]+@tecdesoftware\.edu\.mx$'
                                : r'^[^\s@]+@[^\s@]+\.[^\s@]+$';
                            return RegExp(
                                  pattern,
                                  caseSensitive: false,
                                ).hasMatch((v ?? '').trim())
                                ? null
                                : widget.registration
                                ? 'Usa un correo @tecdesoftware.edu.mx.'
                                : 'Ingresa un correo válido.';
                          },
                        ),
                        if (widget.registration) ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _password,
                            enabled: !_busy && !_created,
                            obscureText: _hidden,
                            autofillHints: const [AutofillHints.newPassword],
                            decoration: InputDecoration(
                              labelText: 'Contraseña',
                              helperText: '8 caracteres, mayúscula, minúscula, número y símbolo.',
                              helperMaxLines: 2,
                              suffixIcon: IconButton(
                                tooltip: _hidden
                                    ? 'Mostrar contraseña'
                                    : 'Ocultar contraseña',
                                onPressed: _busy || _created
                                    ? null
                                    : () => setState(() => _hidden = !_hidden),
                                icon: Icon(
                                  _hidden
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                            validator: (v) =>
                                RegExp(
                                  r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9\s]).{8,}$',
                                ).hasMatch(v ?? '')
                                ? null
                                : 'La contraseña no cumple los requisitos.',
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _confirmation,
                            enabled: !_busy && !_created,
                            obscureText: _hidden,
                            decoration: const InputDecoration(
                              labelText: 'Confirmar contraseña',
                            ),
                            validator: (v) => v == _password.text
                                ? null
                                : 'Las contraseñas no coinciden.',
                          ),
                        ],
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: _busy ? null : _submit,
                          child: _busy
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  _created
                                      ? 'Volver al inicio'
                                      : widget.registration
                                      ? 'Crear cuenta'
                                      : 'Enviar instrucciones',
                                ),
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
    ),
  );
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }
}
