import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Only a publishable/anon key belongs in the application binary.
class TwitchAuthService {
  static const projectUrl = 'https://ahyvwepvaergvxopyfjt.supabase.co';
  static const redirectUrl = 'com.example.loginriveanimation://login-callback/';

  /// A stable origin and trailing slash keep PKCE storage and the allowlist aligned.
  static String webRedirectUrl(Uri location) => '${location.origin}/';

  static const publicKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: String.fromEnvironment(
      'SUPABASE_PUBLIC_KEY',
      defaultValue: 'sb_publishable_PmQ7tCw1V4SBl3eXW4dnZA_cyRPF7KP',
    ),
  );
  static SupabaseClient? _client;
  static SupabaseClient? get client => _client;
  static bool get configured => _client != null;
  static bool get active =>
      _client?.auth.currentSession?.user.appMetadata['provider'] == 'twitch';

  static bool isPublicKey(String key) {
    if (key.startsWith('sb_publishable_')) return key.length > 20;
    try {
      final parts = key.split('.');
      if (parts.length != 3) return false;
      final claims = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      return claims is Map && claims['role'] == 'anon';
    } catch (_) {
      return false;
    }
  }

  static Future<void> initialize({
    http.Client? httpClient,
    LocalStorage? localStorage,
  }) async {
    if (publicKey.isEmpty) return;
    if (!isPublicKey(publicKey)) {
      throw ArgumentError('SUPABASE_PUBLIC_KEY debe ser publishable o anon.');
    }
    await Supabase.initialize(
      url: projectUrl,
      publishableKey: publicKey,
      httpClient: httpClient,
      authOptions: FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        localStorage: localStorage,
      ),
    );
    _client = Supabase.instance.client;
  }

  static Future<void> signIn({Future<bool> Function()? launch}) async {
    final supabase = _client;
    if (supabase == null) {
      throw StateError('Falta configurar la clave pública de Supabase.');
    }
    await TwitchOAuthFlow.run(
      changes: supabase.auth.onAuthStateChange,
      launch:
          launch ??
          () => supabase.auth.signInWithOAuth(
            OAuthProvider.twitch,
            redirectTo: kIsWeb ? webRedirectUrl(Uri.base) : redirectUrl,
            authScreenLaunchMode: LaunchMode.externalApplication,
          ),
    );
  }

  static Future<String?> token({bool refresh = false}) async {
    final auth = _client?.auth;
    if (auth?.currentSession == null) return null;
    if (refresh) return (await auth!.refreshSession()).session?.accessToken;
    return auth!.currentSession!.accessToken;
  }

  static Future<void> signOut() async {
    if (_client?.auth.currentSession != null) {
      await _client!.auth.signOut(scope: SignOutScope.local);
      if (kDebugMode) debugPrint('VenusAuth stage=signed_out');
    }
  }
}

/// Subscribes before opening the browser, including OAuth callback errors.
class TwitchOAuthFlow {
  static Future<void> run({
    required Stream<AuthState> changes,
    required Future<bool> Function() launch,
    Duration timeout = const Duration(minutes: 3),
  }) async {
    final completed = Completer<void>();
    // A callback can fail while the browser launcher is still completing.
    completed.future.ignore();
    final subscription = changes.listen(
      (state) {
        if (state.event != AuthChangeEvent.signedIn ||
            state.session == null ||
            completed.isCompleted) {
          return;
        }
        if (state.session!.user.appMetadata['provider'] != 'twitch') {
          completed.completeError(
            StateError('La sesión no pertenece a Twitch.'),
          );
        } else {
          completed.complete();
        }
      },
      onError: (Object error) {
        if (!completed.isCompleted) completed.completeError(error);
      },
    );
    try {
      if (!await launch()) throw StateError('No se pudo abrir Twitch.');
      await completed.future.timeout(timeout);
    } finally {
      await subscription.cancel();
    }
  }
}
