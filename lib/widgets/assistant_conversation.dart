import 'package:flutter/material.dart';

import '../models/assistant.dart';
import '../models/catalog.dart';
import '../theme/venus_theme.dart';
import 'catalog_widgets.dart';

class AssistantConversationView extends StatefulWidget {
  const AssistantConversationView({
    super.key,
    required this.conversation,
    required this.cart,
    required this.onDetails,
    required this.onAdd,
    required this.resolve,
  });
  final AssistantConversation conversation;
  final Cart cart;
  final ValueChanged<Game> onDetails, onAdd;
  final Game Function(Game) resolve;
  @override
  State<AssistantConversationView> createState() =>
      _AssistantConversationViewState();
}

class _AssistantConversationViewState extends State<AssistantConversationView> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  int _revision = -1;
  int _generation = 0;
  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    widget.conversation.addListener(_changed);
    widget.cart.addListener(_changed);
  }

  void _send([String? suggestion]) {
    final text = suggestion ?? _input.text;
    if (text.trim().isEmpty) return;
    if (!widget.conversation.busy && !widget.conversation.hasPending) {
      _input.clear();
      widget.conversation.send(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final chat = widget.conversation;
    if (_generation != chat.generation) {
      _generation = chat.generation;
      _input.clear();
    }
    final revision =
        chat.messages.length * 10 +
        (chat.busy ? 1 : 0) +
        (chat.error != null ? 2 : 0);
    if (_revision != revision) {
      _revision = revision;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) {
          _scroll.animateTo(
            _scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    }
    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            children: [
              const Text(
                'Tu guía para elegir tu próxima aventura.',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                '¡Hola! Soy PLAY Assistant. Cuéntame qué te gusta, tu plataforma o tu presupuesto y exploraré el catálogo contigo.',
                style: TextStyle(color: venusBlue),
              ),
              const SizedBox(height: 8),
              const Text(
                'Comparte solo preferencias de videojuegos, sin datos personales.',
                style: TextStyle(fontSize: 12, color: venusBlue),
              ),
              if (chat.messages.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final suggestion in [
                        'Recomiéndame un videojuego',
                        'Juegos por menos de \$500',
                        '¿Qué juegos tienen para PlayStation?',
                        'Videojuegos de aventura',
                        '¿Qué juegos están disponibles?',
                      ])
                        ActionChip(
                          label: Text(suggestion),
                          onPressed: chat.busy ? null : () => _send(suggestion),
                        ),
                    ],
                  ),
                ),
              for (final message in chat.messages)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: message.user
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: message.user
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 520),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: message.user ? venusNavy : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            message.text,
                            style: TextStyle(
                              color: message.user ? Colors.white : venusInk,
                            ),
                          ),
                        ),
                      ),
                      for (final recommendation in message.products)
                        _card(widget.resolve(recommendation)),
                    ],
                  ),
                ),
              if (chat.busy)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 12),
                      Text('Consultando el catálogo…'),
                    ],
                  ),
                ),
              if (chat.error != null)
                Semantics(
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        chat.error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: chat.busy || !chat.hasPending
                            ? null
                            : chat.retry,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('assistant-input'),
                    controller: _input,
                    enabled: !chat.busy && !chat.hasPending,
                    maxLength: 1000,
                    maxLines: 3,
                    minLines: 1,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(
                      hintText: 'Pregunta sobre videojuegos',
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Enviar mensaje',
                  onPressed: chat.busy || chat.hasPending ? null : _send,
                  icon: const Icon(Icons.arrow_upward),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _card(Game game) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GameRow(
          game: game,
          onTap: () => widget.onDetails(game),
          stockLabel: '${widget.cart.remaining(game)} disponibles',
        ),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => widget.onDetails(game),
                child: const Text('Ver producto'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                onPressed:
                    widget.cart.remaining(game) > 0 && !widget.cart.locked
                    ? () => widget.onAdd(game)
                    : null,
                child: Text(
                  widget.cart.remaining(game) > 0
                      ? 'Agregar al carrito'
                      : 'Agotado',
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  @override
  void dispose() {
    widget.conversation.removeListener(_changed);
    widget.cart.removeListener(_changed);
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }
}
