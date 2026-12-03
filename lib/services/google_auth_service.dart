import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  static Future<void>? _initialization;
  bool get supported =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  Future<UserCredential?> signIn(FirebaseAuth auth) async {
    try {
      if (kIsWeb) {
        return await auth.signInWithPopup(
          GoogleAuthProvider()
            ..setCustomParameters({'prompt': 'select_account'}),
        );
      }
      const serverClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
      _initialization ??= GoogleSignIn.instance.initialize(
        serverClientId: serverClientId.isEmpty ? null : serverClientId,
      );
      try {
        await _initialization;
      } catch (_) {
        _initialization = null;
        rethrow;
      }
      if (kDebugMode) debugPrint('GoogleAuth stage=initialized');
      final account = await GoogleSignIn.instance.authenticate();
      if (kDebugMode) debugPrint('GoogleAuth stage=account_received');
      final token = account.authentication.idToken;
      if (token == null) {
        throw FirebaseAuthException(code: 'missing-google-id-token');
      }
      final result = await auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: token),
      );
      if (kDebugMode) debugPrint('GoogleAuth stage=firebase_authenticated');
      return result;
    } on GoogleSignInException catch (error) {
      if (kDebugMode) {
        // Record only error categories and numeric native codes: no account,
        // description, credential or token is written to the debug log.
        final nativeCodes = RegExp(r'\b\d{1,5}\b')
            .allMatches(error.description ?? '')
            .map((match) => match.group(0))
            .join(',');
        debugPrint(
          'GoogleSignIn: ${error.code.name}; nativeCodes=$nativeCodes',
        );
      }
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    } on FirebaseAuthException catch (error) {
      if (kDebugMode) debugPrint('GoogleAuth firebase_error=${error.code}');
      if (error.code == 'popup-closed-by-user' ||
          error.code == 'cancelled-popup-request') {
        return null;
      }
      rethrow;
    }
  }
}
