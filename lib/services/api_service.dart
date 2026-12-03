import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'twitch_auth_service.dart';
import '../models/catalog.dart';
import '../models/assistant.dart';
import '../models/checkout.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final int? statusCode;
  final String message;
  @override
  String toString() => message;
}

class ApiService {
  ApiService({
    http.Client? client,
    Future<String?> Function()? tokenProvider,
    Future<String?> Function()? tokenRefresher,
  }) : _client = client ?? http.Client(),
       _tokenProvider =
           tokenProvider ??
           (() async => TwitchAuthService.active
               ? TwitchAuthService.token()
               : FirebaseAuth.instance.currentUser?.getIdToken()),
       _tokenRefresher =
           tokenRefresher ??
           (tokenProvider == null
               ? (() async => TwitchAuthService.active
                     ? TwitchAuthService.token(refresh: true)
                     : FirebaseAuth.instance.currentUser?.getIdToken(true))
               : null);

  static const _configuredUrl = String.fromEnvironment('API_BASE_URL');
  static String get baseUrl => _configuredUrl.isNotEmpty
      ? _configuredUrl
      : (!kIsWeb && defaultTargetPlatform == TargetPlatform.android
            ? 'http://10.0.2.2:8080'
            : 'http://127.0.0.1:8080');
  final http.Client _client;
  final Future<String?> Function() _tokenProvider;
  final Future<String?> Function()? _tokenRefresher;

  Future<dynamic> _request(
    String method,
    String path, [
    Map<String, dynamic>? body,
    bool retried = false,
  ]) async {
    final token = await _tokenProvider();
    if (token == null) {
      throw const ApiException('Inicia sesión para continuar.');
    }
    final request = http.Request(method, Uri.parse('$baseUrl$path'));
    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final response = await http.Response.fromStream(
      await _client.send(request).timeout(const Duration(seconds: 20)),
    ).timeout(const Duration(seconds: 20));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (response.statusCode == 401 && !retried && _tokenRefresher != null) {
        await _tokenRefresher();
        return _request(method, path, body, true);
      }
      if (response.statusCode == 401) {
        throw const ApiException(
          'Tu sesión no fue aceptada. Vuelve a iniciar sesión.',
          statusCode: 401,
        );
      }
      if (response.statusCode == 403) {
        throw const ApiException(
          'Tu cuenta no tiene permiso para esta operación.',
          statusCode: 403,
        );
      }
      String message =
          'No se pudo completar la operación (${response.statusCode}).';
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data is Map && data['message'] is String) {
          message = data['message'] as String;
        }
      } on FormatException {
        /* Respuesta sin cuerpo JSON. */
      }
      throw ApiException(message, statusCode: response.statusCode);
    }
    return response.body.isEmpty
        ? null
        : jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<List<Game>> getGames() async =>
      (await _request('GET', '/videogames') as List)
          .map((g) => Game.fromJson(g as Map<String, dynamic>))
          .toList();
  Future<bool> canManageCatalog() async =>
      (await _request('GET', '/auth/me')
          as Map<String, dynamic>)['canManageCatalog'] ==
      true;
  Future<void> verifyTwitchSession(String userId) async {
    final session = await _request('GET', '/auth/me');
    if (session is! Map ||
        session['uid'] != 'twitch:$userId' ||
        session['role'] != 'CLIENTE' ||
        session['canManageCatalog'] != false) {
      throw const ApiException('Permisos de Twitch inválidos.');
    }
  }

  Future<List<Map<String, dynamic>>> getConsoles() async =>
      (await _request('GET', '/consoles') as List).cast<Map<String, dynamic>>();
  Future<void> saveGame(Map<String, dynamic> data, {int? id}) async {
    await _request(
      id == null ? 'POST' : 'PUT',
      id == null ? '/videogames' : '/videogames/$id',
      data,
    );
  }

  Future<void> deleteGame(int id) async {
    await _request('DELETE', '/videogames/$id');
  }

  Future<PurchaseReceipt> purchase(CheckoutAttempt attempt) async =>
      PurchaseReceipt.fromJson(
        await _request('POST', '/purchases/simulated', attempt.toJson())
            as Map<String, dynamic>,
      );

  Future<AssistantReply> askAssistant(
    String message,
    List<Map<String, String>> history,
  ) async => AssistantReply.fromJson(
    await _request('POST', '/assistant/messages', {
      'message': message,
      'history': history,
    }) as Map<String, dynamic>,
  );

  void dispose() => _client.close();
}
