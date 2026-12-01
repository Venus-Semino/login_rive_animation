import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

<<<<<<< HEAD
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
=======
import '../services/api_service.dart';

class ProductsScreen extends void StatefulWidget {
  const ProductsScreen({super.key});

>>>>>>> parent of c43a212 (merge: preserve local robot and product implementation)
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends void State<ProductsScreen> {
<<<<<<< HEAD
  late final ApiService api =
      widget.apiService ?? ApiService(auth: widget.auth);
  late Future<List<Videogame>> products;
  final search = TextEditingController();
  String? category0;
  String? platform0;
  String sort = 'title';
  bool stockOnly = false;
  bool canManage = false;
  bool signingOut = false;
  int tab = 0;
  FirebaseAuth get auth => widget.auth ?? FirebaseAuth.instance;
=======
  late Future<List<dynamic>> productosFuture;
>>>>>>> parent of c43a212 (merge: preserve local robot and product implementation)

  @override
  void initState() {
    super.initState();
<<<<<<< HEAD
    products = api.obtenerProductos();
    permissions();
  }

  Future<void> permissions() async {
    try {
      final allowed = await api.puedeAdministrarCatalogo();
      if (mounted) setState(() => canManage = allowed);
    } catch (_) {
      if (mounted) setState(() => canManage = false);
    }
  }

  Future<void> reload() async {
    final future = api.obtenerProductos();
    setState(() {
      products = future;
    });
    permissions();
    try {
      await future;
    } catch (_) {
      /* FutureBuilder owns the error state. */
    }
  }

  Future<void> signOut() async {
    if (signingOut) return;
    setState(() => signingOut = true);
    try {
      await auth.signOut();
    } catch (_) {
      if (!mounted) return;
      setState(() => signingOut = false);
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

  Future<void> create() async {
    final changed = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => GameFormScreen(api: api)));
    if (mounted && changed == true) reload();
  }

  Future<void> open(Videogame game) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            GameDetailScreen(api: api, id: game.gameId, canManage: canManage),
      ),
    );
    if (mounted && changed == true) reload();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: AppSurface(
      appBar: AppBar(
        title: const Text('VENUS / PLAY'),
        actions: [
          if (tab == 0)
            IconButton(
              tooltip: 'Actualizar catálogo',
              onPressed: reload,
              icon: const Icon(Icons.refresh),
            ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: signingOut ? null : signOut,
            icon: signingOut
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
        selectedIndex: tab,
        onSelected: (value) => setState(() => tab = value),
      ),
      floatingActionButton: tab == 0 && canManage
          ? FloatingActionButton.extended(
              onPressed: create,
              icon: const Icon(Icons.add),
              label: const Text('Añadir videojuego'),
            )
          : null,
      body: tab == 1
          ? SettingsBody(
              user: auth.currentUser,
              onSignOut: signOut,
              loading: signingOut,
            )
          : FutureBuilder<List<Videogame>>(
              future: products,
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
                      onRetry: reload,
                      icon: Icons.cloud_off_outlined,
                    ),
                  );
                }
                final games = snapshot.data!;
                if (games.isEmpty) {
                  return StatusPanel(
                    title: 'No hay productos disponibles',
                    message: 'El catálogo todavía no contiene videojuegos.',
                    onRetry: reload,
                  );
                }
                return catalog(games);
              },
            ),
    ),
  );

  Widget catalog(List<Videogame> games) {
    final categories =
        games.map((g) => g.category).whereType<String>().toSet().toList()
          ..sort();
    final platforms =
        games.map((g) => g.consoleName).whereType<String>().toSet().toList()
          ..sort();
    final category = categories.contains(category0) ? category0 : null;
    final platform = platforms.contains(platform0) ? platform0 : null;
    final query = search.text.trim().toLowerCase();
    final filtered = games
        .where(
          (g) =>
              (query.isEmpty || g.title.toLowerCase().contains(query)) &&
              (category == null || g.category == category) &&
              (platform == null || g.consoleName == platform) &&
              (!stockOnly || (g.stock ?? 0) > 0),
        )
        .toList();
    filtered.sort(
      (a, b) => switch (sort) {
        'priceAsc' => a.price.compareTo(b.price),
        'priceDesc' => b.price.compareTo(a.price),
        _ => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      },
    );
    return RefreshIndicator(
      onRefresh: reload,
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
                          controller: search,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Buscar videojuego',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: search.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Limpiar búsqueda',
                                    onPressed: () {
                                      search.clear();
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
                                        setState(() => category0 = value),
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
                                        setState(() => platform0 = value),
                                  ),
                                ),
                                SizedBox(
                                  width: fieldWidth,
                                  child: DropdownButtonFormField<String>(
                                    initialValue: sort,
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
                                      () => sort = value ?? 'title',
                                    ),
                                  ),
                                ),
                                FilterChip(
                                  label: const Text('Con existencias'),
                                  selected: stockOnly,
                                  onSelected: (value) =>
                                      setState(() => stockOnly = value),
                                ),
                                if (query.isNotEmpty ||
                                    category != null ||
                                    platform != null ||
                                    stockOnly)
                                  TextButton(
                                    onPressed: () {
                                      search.clear();
                                      setState(() {
                                        category0 = null;
                                        platform0 = null;
                                        stockOnly = false;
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
                                  onTap: () => open(game),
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
    search.dispose();
    if (widget.apiService == null) api.dispose();
    super.dispose();
=======
    productosFuture = ApiService.obtenerProductos();
  }

  void recargarProductos() {
    setState(() {
      productosFuture = ApiService.obtenerProductos();
    });
  }

  Future<void> cerrarSesion() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
        backgroundColor: const Color.fromARGB(255, 255, 139, 45),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: recargarProductos,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: cerrarSesion,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: productosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      'No se pudieron cargar los productos.\n'
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: recargarProductos,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }

          final productos = snapshot.data ?? [];

          if (productos.isEmpty) {
            return const Center(child: Text('No hay productos disponibles'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: productos.length,
            itemBuilder: (context, index) {
              final producto = productos[index] as Map<String, dynamic>;

              final nombre = producto['name']?.toString() ?? 'Sin nombre';
              final precio = producto['price']?.toString() ?? '0';
              final stock = producto['stock']?.toString() ?? '0';

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: Text(nombre),
                  subtitle: Text('Existencias: $stock'),
                  trailing: Text('\$$precio'),
                ),
              );
            },
          );
        },
      ),
    );
>>>>>>> parent of c43a212 (merge: preserve local robot and product implementation)
  }
}

class _GameCard extends void StatefulWidget {
  const _GameCard({required this.game, required this.onTap});
  final Videogame game;
  final VoidCallback onTap;
  @override
  State<_GameCard> createState() => _GameCardState();
}

class _GameCardState extends void State<_GameCard> {
  bool active = false;
  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    return MouseRegion(
      onEnter: (_) => setState(() => active = true),
      onExit: (_) => setState(() => active = false),
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: active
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
              onFocusChange: (value) => setState(() => active = value),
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
