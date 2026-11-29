import 'package:flutter/material.dart';

import '../models/videogame.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_components.dart';
import '../widgets/product_image.dart';
import 'game_form_screen.dart';
import 'products_screen.dart';

class GameDetailScreen extends StatefulWidget {
  const GameDetailScreen({
    super.key,
    required this.api,
    required this.id,
    required this.canManage,
  });
  final ApiService api;
  final int id;
  final bool canManage;
  @override
  State<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends State<GameDetailScreen> {
  late Future<Videogame> _game = widget.api.obtenerVideojuego(widget.id);
  bool _changed = false;
  bool _busy = false;
  Future<void> _edit(Videogame game) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => GameFormScreen(api: widget.api, game: game),
      ),
    );
    if (mounted && saved == true) {
      setState(() {
        _changed = true;
        _game = widget.api.obtenerVideojuego(widget.id);
      });
    }
  }

  Future<void> _delete(Videogame game) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => GlassDialog(
        title: 'Eliminar videojuego',
        content: Text(
          '¿Eliminar «${game.title}» del catálogo? Esta operación no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _busy) return;
    setState(() => _busy = true);
    try {
      await widget.api.eliminarVideojuego(widget.id);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException
                ? error.message
                : 'No se pudo eliminar el videojuego.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<bool>(
    canPop: !_busy && !_changed,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop && !_busy) Navigator.of(context).pop(_changed);
    },
    child: AppSurface(
      appBar: AppBar(title: const Text('Detalle del videojuego')),
      body: SafeArea(
        child: FutureBuilder<Videogame>(
          future: _game,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return SingleChildScrollView(
                child: StatusPanel(
                  title: snapshot.error is ApiException
                      ? (snapshot.error as ApiException).message
                      : 'Servidor no disponible',
                  message: 'No se pudo cargar el detalle.',
                  onRetry: () => setState(() {
                    _game = widget.api.obtenerVideojuego(widget.id);
                  }),
                ),
              );
            }
            final game = snapshot.data!;
            final info = Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    game.consoleName ?? 'Plataforma no disponible',
                    style: const TextStyle(color: AppColors.glow),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    game.title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 18),
                  Text(game.category ?? 'Categoría no disponible'),
                  const SizedBox(height: 28),
                  Text(
                    gamePrice(game.price),
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(color: AppColors.glow),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    game.stock == null
                        ? 'Existencias no disponibles'
                        : 'Existencias: ${game.stock}',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    (game.stock ?? 0) > 0
                        ? 'Disponible'
                        : 'Sin existencias confirmadas',
                    style: TextStyle(
                      color: (game.stock ?? 0) > 0
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                  ),
                  if (widget.canManage) ...[
                    const SizedBox(height: 32),
                    NeonButton(
                      label: 'Editar videojuego',
                      icon: Icons.edit_outlined,
                      onPressed: _busy ? null : () => _edit(game),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : () => _delete(game),
                      icon: _busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(),
                            )
                          : const Icon(Icons.delete_outline),
                      label: const Text('Eliminar videojuego'),
                    ),
                  ],
                ],
              ),
            );
            final image = AspectRatio(
              aspectRatio: 4 / 3,
              child: ProductImage(url: game.imageUrl, title: game.title),
            );
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: GlassPanel(
                    blur: true,
                    padding: EdgeInsets.zero,
                    child: LayoutBuilder(
                      builder: (context, c) => c.maxWidth > 800
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: image),
                                Expanded(child: info),
                              ],
                            )
                          : Column(children: [image, info]),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}
