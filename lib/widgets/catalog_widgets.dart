import 'package:flutter/material.dart';

import '../models/catalog.dart';
import '../theme/venus_theme.dart';

class GameCover extends StatelessWidget {
  const GameCover(this.game, {super.key, this.width = 64, this.height = 78});
  final Game game;
  final double width, height;
  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: venusIce.withValues(alpha: .3),
      child: const Center(
        child: Icon(Icons.sports_esports_outlined, color: venusBlue, size: 32),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: width,
        height: height,
        child: game.imageUrl == null || game.imageUrl!.isEmpty
            ? fallback
            : Image.network(
                game.imageUrl!,
                fit: BoxFit.cover,
                semanticLabel: 'Portada de ${game.title}',
                errorBuilder: (_, _, _) => fallback,
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : fallback,
              ),
      ),
    );
  }
}

class GameRow extends StatelessWidget {
  const GameRow({
    super.key,
    required this.game,
    required this.onTap,
    this.trailing,
    this.stockLabel,
  });
  final Game game;
  final VoidCallback onTap;
  final Widget? trailing;
  final String? stockLabel;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          GameCover(game),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  game.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${game.platform} · ${game.category}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: venusBlue),
                ),
                const SizedBox(height: 4),
                Text(
                  stockLabel ??
                      (game.stock > 0
                          ? '${game.stock} disponibles'
                          : 'Agotado'),
                  style: TextStyle(
                    fontSize: 12,
                    color: game.stock > 0
                        ? venusBlue
                        : Colors.deepOrange.shade800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing ??
              Text(
                game.formattedPrice,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
        ],
      ),
    ),
  );
}

Future<CatalogFilter?> showCatalogFilters(
  BuildContext context,
  List<Game> games,
  CatalogFilter initial,
) {
  return showModalBottomSheet<CatalogFilter>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _Filters(games: games, initial: initial),
  );
}

class _Filters extends StatefulWidget {
  const _Filters({required this.games, required this.initial});
  final List<Game> games;
  final CatalogFilter initial;
  @override
  State<_Filters> createState() => _FiltersState();
}

class _FiltersState extends State<_Filters> {
  final _form = GlobalKey<FormState>();
  late String? _category = widget.initial.category;
  late int? _platform = widget.initial.platformId;
  late Availability _availability = widget.initial.availability;
  late CatalogOrder _order = widget.initial.order;
  late final _min = TextEditingController(
    text: widget.initial.minPrice?.toString() ?? '',
  );
  late final _max = TextEditingController(
    text: widget.initial.maxPrice?.toString() ?? '',
  );
  double? _price(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));
  String? _validate(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final price = _price(value);
    return price == null || !price.isFinite || price < 0
        ? 'Precio inválido'
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.games.map((g) => g.category).toSet().toList()
      ..sort();
    final platforms = {for (final g in widget.games) g.consoleId: g.platform};
    // Un filtro sigue siendo visible aunque su producto haya sido eliminado.
    if (_category != null && !categories.contains(_category)) {
      categories.add(_category!);
    }
    if (_platform != null) {
      platforms.putIfAbsent(_platform!, () => 'Plataforma $_platform');
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Filtros',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      _category = null;
                      _platform = null;
                      _min.clear();
                      _max.clear();
                      _availability = Availability.all;
                      _order = CatalogOrder.original;
                    }),
                    child: const Text('Limpiar'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: ValueKey('category-$_category'),
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: [
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text('Todas'),
                  ),
                  ...categories.map(
                    (c) => DropdownMenuItem(value: c, child: Text(c)),
                  ),
                ],
                onChanged: (v) => setState(() => _category = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                key: ValueKey('platform-$_platform'),
                initialValue: _platform,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Plataforma'),
                items: [
                  const DropdownMenuItem<int>(
                    value: null,
                    child: Text('Todas'),
                  ),
                  ...platforms.entries.map(
                    (p) => DropdownMenuItem(value: p.key, child: Text(p.value)),
                  ),
                ],
                onChanged: (v) => setState(() => _platform = v),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _min,
                      validator: _validate,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Precio mínimo',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _max,
                      validator: (value) {
                        final error = _validate(value);
                        if (error != null) return error;
                        if (_price(_min.text) != null &&
                            _price(value ?? '') != null &&
                            _price(_min.text)! > _price(value!)!) {
                          return 'Menor que el mínimo';
                        }
                        return null;
                      },
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Precio máximo',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Availability>(
                key: ValueKey(_availability),
                initialValue: _availability,
                decoration: const InputDecoration(labelText: 'Disponibilidad'),
                items: const [
                  DropdownMenuItem(
                    value: Availability.all,
                    child: Text('Todas'),
                  ),
                  DropdownMenuItem(
                    value: Availability.available,
                    child: Text('En existencia'),
                  ),
                  DropdownMenuItem(
                    value: Availability.unavailable,
                    child: Text('Agotados'),
                  ),
                ],
                onChanged: (v) => setState(() => _availability = v!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<CatalogOrder>(
                key: ValueKey(_order),
                initialValue: _order,
                decoration: const InputDecoration(labelText: 'Ordenar por'),
                items: const [
                  DropdownMenuItem(
                    value: CatalogOrder.original,
                    child: Text('Orden del catálogo'),
                  ),
                  DropdownMenuItem(
                    value: CatalogOrder.priceAscending,
                    child: Text('Menor precio'),
                  ),
                  DropdownMenuItem(
                    value: CatalogOrder.priceDescending,
                    child: Text('Mayor precio'),
                  ),
                  DropdownMenuItem(
                    value: CatalogOrder.name,
                    child: Text('Nombre'),
                  ),
                ],
                onChanged: (v) => setState(() => _order = v!),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  if (!_form.currentState!.validate()) return;
                  Navigator.pop(
                    context,
                    CatalogFilter(
                      category: _category,
                      platformId: _platform,
                      minPrice: _price(_min.text),
                      maxPrice: _price(_max.text),
                      availability: _availability,
                      order: _order,
                    ),
                  );
                },
                child: const Text('Aplicar filtros'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }
}
