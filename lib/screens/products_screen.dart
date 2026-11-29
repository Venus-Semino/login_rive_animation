import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/videogame.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_components.dart';
import '../widgets/product_image.dart';
import 'game_detail_screen.dart';
import 'game_form_screen.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

String gamePrice(num price) => '\$${price.toStringAsFixed(2)} MXN';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, this.auth, this.apiService});
  final FirebaseAuth? auth;
  final ApiService? apiService;
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late final ApiService _api =
      widget.apiService ?? ApiService(auth: widget.auth);
  late Future<List<Videogame>> _products;
  final _search = TextEditingController();
  String? _category;
  String? _platform;
  String _sort = 'title';
  bool _stockOnly = false;
  bool _canManage = false;
  bool _signingOut = false;
  int _tab = 0;
  FirebaseAuth get _auth => widget.auth ?? FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _products = _api.obtenerProductos();
    _permissions();
  }

  Future<void> _permissions() async {
    try {
      final allowed = await _api.puedeAdministrarCatalogo();
      if (mounted) setState(() => _canManage = allowed);
    } catch (_) {
      if (mounted) setState(() => _canManage = false);
    }
  }

  Future<void> _reload() async {
    final future = _api.obtenerProductos();
    setState(() {
      _products = future;
    });
    _permissions();
    try {
      await future;
    } catch (_) {
      /* FutureBuilder owns the error state. */
    }
  }

  Future<void> _signOut() async {
    if (_signingOut) return;
    setState(() => _signingOut = true);
    try {
      await _auth.signOut();
    } catch (_) {
      if (!mounted) return;
      setState(() => _signingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo cerrar sesión. Intenta nuevamente.'),
        ),
      );
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => LoginScreen(auth: widget.auth)),
      (_) => false,
    );
  }

  Future<void> _create() async {
    final changed = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => GameFormScreen(api: _api)));
    if (mounted && changed == true) _reload();
  }

  Future<void> _open(Videogame game) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            GameDetailScreen(api: _api, id: game.gameId, canManage: _canManage),
      ),
    );
    if (mounted && changed == true) _reload();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: AppSurface(
      appBar: AppBar(
        title: const Text('VENUS / PLAY'),
        actions: [
          if (_tab == 0)
            IconButton(
              tooltip: 'Actualizar catálogo',
              onPressed: _reload,
              icon: const Icon(Icons.refresh),
            ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: _signingOut ? null : _signOut,
            icon: _signingOut
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(),
                  )
                : const Icon(Icons.logout),
          ),
        ],
      ),
      bottomNavigationBar: GlassNavigation(
        selectedIndex: _tab,
        onSelected: (value) => setState(() => _tab = value),
      ),
      floatingActionButton: _tab == 0 && _canManage
          ? FloatingActionButton.extended(
              onPressed: _create,
              icon: const Icon(Icons.add),
              label: const Text('Añadir videojuego'),
            )
          : null,
      body: _tab == 1
          ? SettingsBody(
              user: _auth.currentUser,
              onSignOut: _signOut,
              loading: _signingOut,
            )
          : FutureBuilder<List<Videogame>>(
              future: _products,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  final error = snapshot.error;
                  final unavailable =
                      error is! ApiException || error.serverUnavailable;
                  return SingleChildScrollView(
                    child: StatusPanel(
                      title: unavailable
                          ? 'Servidor no disponible'
                          : 'No se pudo cargar el catálogo',
                      message: error is ApiException
                          ? error.message
                          : 'Comprueba la conexión e intenta nuevamente.',
                      onRetry: _reload,
                      icon: Icons.cloud_off_outlined,
                    ),
                  );
                }
                final games = snapshot.data!;
                if (games.isEmpty) {
                  return StatusPanel(
                    title: 'No hay productos disponibles',
                    message: 'El catálogo todavía no contiene videojuegos.',
                    onRetry: _reload,
                  );
                }
                return _catalog(games);
              },
            ),
    ),
  );

  Widget _catalog(List<Videogame> games) {
    final categories =
        games.map((g) => g.category).whereType<String>().toSet().toList()
          ..sort();
    final platforms =
        games.map((g) => g.consoleName).whereType<String>().toSet().toList()
          ..sort();
    final category = categories.contains(_category) ? _category : null;
    final platform = platforms.contains(_platform) ? _platform : null;
    final query = _search.text.trim().toLowerCase();
    final filtered = games
        .where(
          (g) =>
              (query.isEmpty || g.title.toLowerCase().contains(query)) &&
              (category == null || g.category == category) &&
              (platform == null || g.consoleName == platform) &&
              (!_stockOnly || (g.stock ?? 0) > 0),
        )
        .toList();
    filtered.sort(
      (a, b) => switch (_sort) {
        'priceAsc' => a.price.compareTo(b.price),
        'priceDesc' => b.price.compareTo(a.price),
        _ => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      },
    );
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const BrandHeading(
                    title: 'Elige tu próxima aventura',
                    subtitle: 'Explora el catálogo de videojuegos.',
                  ),
                  const SizedBox(height: 28),
                  GlassPanel(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        TextField(
                          key: const ValueKey('catalog-search'),
                          controller: _search,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Buscar videojuego',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _search.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Limpiar búsqueda',
                                    onPressed: () {
                                      _search.clear();
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.close),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final fieldWidth = constraints.maxWidth < 600
                                ? constraints.maxWidth
                                : (constraints.maxWidth - 32) / 3;
                            return Wrap(
                              spacing: 16,
                              runSpacing: 16,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                SizedBox(
                                  width: fieldWidth,
                                  child: DropdownButtonFormField<String>(
                                    key: ValueKey('category-$category'),
                                    initialValue: category,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Categoría',
                                    ),
                                    items: [
                                      const DropdownMenuItem(
                                        value: null,
                                        child: Text('Todas'),
                                      ),
                                      ...categories.map(
                                        (c) => DropdownMenuItem(
                                          value: c,
                                          child: Text(
                                            c,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ],
                                    onChanged: (value) =>
                                        setState(() => _category = value),
                                  ),
                                ),
                                SizedBox(
                                  width: fieldWidth,
                                  child: DropdownButtonFormField<String>(
                                    key: ValueKey('platform-$platform'),
                                    initialValue: platform,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Plataforma',
                                    ),
                                    items: [
                                      const DropdownMenuItem(
                                        value: null,
                                        child: Text('Todas'),
                                      ),
                                      ...platforms.map(
                                        (c) => DropdownMenuItem(
                                          value: c,
                                          child: Text(
                                            c,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ],
                                    onChanged: (value) =>
                                        setState(() => _platform = value),
                                  ),
                                ),
                                SizedBox(
                                  width: fieldWidth,
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _sort,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Ordenar',
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'title',
                                        child: Text('Nombre'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'priceAsc',
                                        child: Text('Menor precio'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'priceDesc',
                                        child: Text('Mayor precio'),
                                      ),
                                    ],
                                    onChanged: (value) => setState(
                                      () => _sort = value ?? 'title',
                                    ),
                                  ),
                                ),
                                FilterChip(
                                  label: const Text('Con existencias'),
                                  selected: _stockOnly,
                                  onSelected: (value) =>
                                      setState(() => _stockOnly = value),
                                ),
                                if (query.isNotEmpty ||
                                    category != null ||
                                    platform != null ||
                                    _stockOnly)
                                  TextButton(
                                    onPressed: () {
                                      _search.clear();
                                      setState(() {
                                        _category = null;
                                        _platform = null;
                                        _stockOnly = false;
                                      });
                                    },
                                    child: const Text('Limpiar filtros'),
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    '${filtered.length} de ${games.length} videojuegos',
                    style: const TextStyle(color: AppColors.glow),
                  ),
                  const SizedBox(height: 16),
                  if (filtered.isEmpty)
                    const StatusPanel(
                      title: 'Sin coincidencias',
                      message: 'Prueba con otra búsqueda o cambia los filtros.',
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 1100
                            ? 4
                            : constraints.maxWidth >= 780
                            ? 3
                            : constraints.maxWidth >= 540
                            ? 2
                            : 1;
                        final width =
                            (constraints.maxWidth - (columns - 1) * 18) /
                            columns;
                        return Wrap(
                          spacing: 18,
                          runSpacing: 18,
                          children: [
                            for (final game in filtered)
                              SizedBox(
                                width: width,
                                child: _GameCard(
                                  game: game,
                                  onTap: () => _open(game),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _search.dispose();
    if (widget.apiService == null) _api.dispose();
    super.dispose();
  }
}

class _GameCard extends StatefulWidget {
  const _GameCard({required this.game, required this.onTap});
  final Videogame game;
  final VoidCallback onTap;
  @override
  State<_GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<_GameCard> {
  bool _active = false;
  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    return MouseRegion(
      onEnter: (_) => setState(() => _active = true),
      onExit: (_) => setState(() => _active = false),
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: _active
              ? [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: .22),
                    blurRadius: 18,
                  ),
                ]
              : [],
        ),
        child: GlassPanel(
          padding: EdgeInsets.zero,
          child: Material(
            color: AppColors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              onFocusChange: (value) => setState(() => _active = value),
              borderRadius: BorderRadius.circular(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 10,
                    child: ProductImage(url: g.imageUrl, title: g.title),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          g.consoleName ?? 'Plataforma no disponible',
                          style: const TextStyle(color: AppColors.glow),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          g.title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 10),
                        Text(g.category ?? 'Categoría no disponible'),
                        const SizedBox(height: 16),
                        Text(
                          gamePrice(g.price),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: AppColors.glow,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          g.stock == null
                              ? 'Existencias no disponibles'
                              : g.stock == 0
                              ? 'Agotado · Existencias: 0'
                              : 'Existencias: ${g.stock}',
                          style: TextStyle(
                            color: (g.stock ?? 0) > 0
                                ? AppColors.success
                                : AppColors.warning,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Row(
                          children: [
                            Expanded(child: Text('Ver detalle')),
                            Icon(
                              Icons.arrow_forward,
                              size: 20,
                              color: AppColors.glow,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
