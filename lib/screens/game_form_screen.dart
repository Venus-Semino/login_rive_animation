import 'package:flutter/material.dart';

import '../models/console_platform.dart';
import '../models/videogame.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_components.dart';
import '../widgets/product_image.dart';

class GameFormScreen extends StatefulWidget {
  const GameFormScreen({super.key, required this.api, this.game});
  final ApiService api;
  final Videogame? game;
  @override
  State<GameFormScreen> createState() => _GameFormScreenState();
}

class _GameFormScreenState extends State<GameFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.game?.title);
  late final _price = TextEditingController(
    text: widget.game?.price.toStringAsFixed(2),
  );
  late final _stock = TextEditingController(
    text: widget.game?.stock?.toString(),
  );
  late final _category = TextEditingController(text: widget.game?.category);
  late final _image = TextEditingController(text: widget.game?.imageUrl);
  late int? _console = widget.game?.consoleId;
  late Future<List<ConsolePlatform>> _platforms = widget.api
      .obtenerPlataformas();
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    final data = <String, dynamic>{
      'title': _title.text.trim(),
      'price': double.parse(_price.text.trim()),
      'stock': int.parse(_stock.text.trim()),
      'consoleId': _console,
      'category': _category.text.trim(),
      'imageUrl': _image.text.trim().isEmpty ? null : _image.text.trim(),
    };
    try {
      final game = widget.game;
      if (game == null) {
        await widget.api.crearVideojuego(data);
      } else {
        await widget.api.actualizarVideojuego(game.gameId, data);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error is ApiException
              ? error.message
              : 'No se pudo guardar. Intenta nuevamente.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AppSurface(
      appBar: AppBar(
        title: Text(
          widget.game == null ? 'Añadir videojuego' : 'Editar videojuego',
        ),
      ),
      body: SafeArea(
        child: FutureBuilder<List<ConsolePlatform>>(
          future: _platforms,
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
                  message: 'No se pudieron consultar las plataformas.',
                  onRetry: () => setState(() {
                    _platforms = widget.api.obtenerPlataformas();
                  }),
                ),
              );
            }
            final platforms = snapshot.data!;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: GlassPanel(
                    blur: true,
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            widget.game == null
                                ? 'Una nueva aventura'
                                : 'Datos del videojuego',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 24),
                          TextFormField(
                            key: const ValueKey('game-title'),
                            controller: _title,
                            enabled: !_saving,
                            maxLength: 255,
                            decoration: const InputDecoration(
                              labelText: 'Nombre',
                            ),
                            validator: (v) => (v ?? '').trim().isEmpty
                                ? 'Ingresa el nombre.'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<int>(
                            initialValue:
                                platforms.any((p) => p.consoleId == _console)
                                ? _console
                                : null,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Plataforma',
                            ),
                            items: [
                              for (final p in platforms)
                                DropdownMenuItem(
                                  value: p.consoleId,
                                  child: Text(p.name),
                                ),
                            ],
                            onChanged: _saving
                                ? null
                                : (v) => setState(() => _console = v),
                            validator: (v) => v == null
                                ? 'Selecciona una plataforma existente.'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const ValueKey('game-category'),
                            controller: _category,
                            enabled: !_saving,
                            maxLength: 120,
                            decoration: const InputDecoration(
                              labelText: 'Categoría',
                            ),
                            validator: (v) => (v ?? '').trim().isEmpty
                                ? 'Ingresa la categoría.'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const ValueKey('game-price'),
                            controller: _price,
                            enabled: !_saving,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Precio en MXN',
                              prefixText: '\$ ',
                            ),
                            validator: (v) {
                              final price = double.tryParse((v ?? '').trim());
                              return price == null ||
                                      !price.isFinite ||
                                      price < 0 ||
                                      price > 99999999.99 ||
                                      !RegExp(r'^\d+(\.\d{1,2})?$')
                                          .hasMatch((v ?? '').trim())
                                  ? 'Ingresa un precio válido con hasta dos decimales.'
                                  : null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const ValueKey('game-stock'),
                            controller: _stock,
                            enabled: !_saving,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Existencias',
                            ),
                            validator: (v) {
                              final stock = int.tryParse((v ?? '').trim());
                              return stock == null ||
                                      stock < 0 ||
                                      stock > 2147483647
                                  ? 'Ingresa existencias enteras entre 0 y 2147483647.'
                                  : null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const ValueKey('game-image'),
                            controller: _image,
                            enabled: !_saving,
                            maxLength: 2048,
                            keyboardType: TextInputType.url,
                            decoration: const InputDecoration(
                              labelText: 'URL pública de la portada',
                              helperText: 'Opcional · Supabase Storage · bucket productos',
                              helperMaxLines: 2,
                            ),
                            validator: (v) =>
                                (v ?? '').trim().isEmpty ||
                                    isPublicProductImage((v ?? '').trim())
                                ? null
                                : 'Usa una URL HTTPS pública de Supabase del bucket productos.',
                          ),
                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Semantics(
                                liveRegion: true,
                                child: Text(
                                  _error!,
                                  style: const TextStyle(
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 24),
                          NeonButton(
                            key: const ValueKey('game-save'),
                            label: 'Guardar videojuego',
                            icon: Icons.save_outlined,
                            loading: _saving,
                            onPressed: _saving ? null : _save,
                          ),
                        ],
                      ),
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

  @override
  void dispose() {
    for (final c in [_title, _price, _stock, _category, _image]) {
      c.dispose();
    }
    super.dispose();
  }
}
