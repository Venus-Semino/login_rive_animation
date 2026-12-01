import 'package:flutter/foundation.dart';

import '../services/api_service.dart';
import 'catalog.dart';

class AssistantReply {
  const AssistantReply(this.message, this.products);
  factory AssistantReply.fromJson(Map<String, dynamic> json) => AssistantReply(
    json['message'] as String,
    (json['products'] as List)
        .map(
          (p) => Game(
            id: (p['id'] as num).toInt(),
            title: p['name'] as String,
            price: (p['price'] as num).toDouble(),
            stock: (p['stock'] as num).toInt(),
            category: p['category'] as String,
            platform: p['platform'] as String,
            consoleId: (p['consoleId'] as num).toInt(),
            imageUrl: p['imageUrl'] as String?,
          ),
        )
        .toList(),
  );
  final String message;
  final List<Game> products;
}

class ChatMessage {
  ChatMessage(this.text, {this.user = false, this.products = const []});
  final String text;
  final bool user;
  final List<Game> products;
}

class AssistantConversation extends ChangeNotifier {
  AssistantConversation(this.api, {this.onProducts});
  final void Function(List<Game>)? onProducts;
  final ApiService api;
  final List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool busy = false;
  bool get hasPending => _pending != null;
  int generation = 0;
  String? error;
  String? _pending;
  bool _disposed = false;
  Future<void> send(String text) async {
    if (busy || _pending != null) return;
    text = text.trim();
    if (text.isEmpty || text.length > 1000) {
      error = 'Escribe un mensaje de entre 1 y 1000 caracteres.';
      notifyListeners();
      return;
    }
    if (_messages.length >= 12 ||
        _messages.fold(0, (n, m) => n + m.text.length) + text.length > 6000) {
      error = 'Inicia una nueva conversación para continuar.';
      notifyListeners();
      return;
    }
    _pending = text;
    _messages.add(ChatMessage(text, user: true));
    await _request();
  }

  Future<void> retry() async {
    if (!busy && _pending != null) await _request();
  }

  Future<void> _request() async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      final history = _messages
          .take(_messages.length - 1)
          .map((m) => {'role': m.user ? 'user' : 'assistant', 'text': m.text})
          .toList();
      final reply = await api.askAssistant(_pending!, history);
      if (_disposed) return;
      onProducts?.call(reply.products);
      _messages.add(ChatMessage(reply.message, products: reply.products));
      _pending = null;
    } catch (e) {
      if (_disposed) return;
      if (e is ApiException && e.statusCode == 400) {
        // El texto rechazado tampoco debe bloquear el siguiente historial.
        _messages.removeLast();
        _pending = null;
      }
      error = e is ApiException
          ? e.message
          : 'No se pudo conectar con PLAY Assistant. Puedes reintentar.';
    } finally {
      if (!_disposed) {
        busy = false;
        notifyListeners();
      }
    }
  }

  void reset() {
    if (busy) return;
    generation++;
    _messages.clear();
    _pending = null;
    error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
