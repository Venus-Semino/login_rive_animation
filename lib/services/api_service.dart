import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/videogame.dart';
import '../models/console_platform.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  bool get serverUnavailable => statusCode == null || statusCode! >= 500;
  @override
  String toString() => message;
}

class ApiService {
  ApiService({this.auth, http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _ownsClient = client == null,
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;
  final FirebaseAuth? auth;
  final http.Client _client;
  final bool _ownsClient;
  final String _baseUrl;

  Future<http.Response> _send(
    String method,
    String path,
    Map<String, dynamic>? body,
    bool refresh,
  ) async {
    final user = (auth ?? FirebaseAuth.instance).currentUser;
    if (user == null) {
      throw const ApiException(
        'Inicia sesión para consultar el catálogo.',
        statusCode: 401,
      );
    }
    String? token;
    try {
      token = await user.getIdToken(refresh);
    } catch (_) {
      throw const ApiException(
        'Tu sesión no es válida. Inicia sesión nuevamente.',
        statusCode: 401,
      );
    }
    if (token == null || token.isEmpty) {
      throw const ApiException(
        'Tu sesión no es válida. Inicia sesión nuevamente.',
        statusCode: 401,
      );
    }
    final request = http.Request(method, Uri.parse('$_baseUrl$path'));
    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    return _client
        .send(request)
        .then(http.Response.fromStream)
        .timeout(const Duration(seconds: 15));
  }

  Future<http.Response> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    http.Response response;
    try {
      response = await _send(method, path, body, false);
      if (response.statusCode == 401) {
        response = await _send(method, path, body, true);
      }
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Servidor no disponible');
    } on http.ClientException {
      throw const ApiException('Servidor no disponible');
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }
    final status = response.statusCode;
    if (status >= 500) {
      throw ApiException('Servidor no disponible', statusCode: status);
    }
    if (status == 401) {
      throw const ApiException(
        'La API no pudo validar tu sesión. Inicia sesión nuevamente.',
        statusCode: 401,
      );
    }
    if (status == 403) {
      throw const ApiException(
        'No tienes permiso para realizar esta operación.',
        statusCode: 403,
      );
    }
    if (status == 404) {
      throw const ApiException(
        'El registro ya no está disponible.',
        statusCode: 404,
      );
    }
    String message = status == 409
        ? 'El registro ya existe o tiene información relacionada.'
        : 'Revisa los datos ingresados.';
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is Map &&
          data['message'] is String &&
          (data['message'] as String).length <= 500) {
        message = data['message'] as String;
      }
    } on FormatException {
      /* Do not expose server HTML or traces. */
    }
    throw ApiException(message, statusCode: status);
  }

  dynamic _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ApiException(
        'La API devolvió información con un formato inesperado.',
        statusCode: 502,
      );
    }
  }

  Future<List<Videogame>> obtenerProductos() async {
    final data = _decode(await _request('GET', '/videogames'));
    try {
      if (data is! List) throw const FormatException();
      return data
          .map((item) => Videogame.fromJson(item as Map<String, dynamic>))
          .toList(growable: false);
    } catch (_) {
      throw const ApiException(
        'La API devolvió un catálogo con un formato inesperado.',
        statusCode: 502,
      );
    }
  }

  Future<Videogame> obtenerVideojuego(int id) async =>
      _game(_decode(await _request('GET', '/videogames/$id')));

  Videogame _game(dynamic data) {
    try {
      return Videogame.fromJson(data as Map<String, dynamic>);
    } catch (_) {
      throw const ApiException(
        'La API devolvió un videojuego inválido.',
        statusCode: 502,
      );
    }
  }

  Future<List<ConsolePlatform>> obtenerPlataformas() async {
    final data = _decode(await _request('GET', '/consoles'));
    try {
      return (data as List)
          .map((item) => ConsolePlatform.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw const ApiException(
        'La API devolvió plataformas inválidas.',
        statusCode: 502,
      );
    }
  }

  Future<bool> puedeAdministrarCatalogo() async {
    final data = _decode(await _request('GET', '/auth/me'));
    return data is Map && data['canManageCatalog'] == true;
  }

  Future<Videogame> crearVideojuego(Map<String, dynamic> data) async =>
      _game(_decode(await _request('POST', '/videogames', body: data)));
  Future<Videogame> actualizarVideojuego(
    int id,
    Map<String, dynamic> data,
  ) async =>
      _game(_decode(await _request('PUT', '/videogames/$id', body: data)));
  Future<void> eliminarVideojuego(int id) async {
    await _request('DELETE', '/videogames/$id');
  }

  void dispose() {
    if (_ownsClient) _client.close();
  }
}
