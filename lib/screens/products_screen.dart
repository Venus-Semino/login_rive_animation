import '../services/twitch_auth_service.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/catalog.dart';
import '../models/assistant.dart';
import '../widgets/assistant_conversation.dart';
import '../models/checkout.dart';
import '../widgets/purchase_confirmation.dart';
import '../services/api_service.dart';
import '../theme/venus_theme.dart';
import '../widgets/ambient_background.dart';
import '../widgets/catalog_widgets.dart';
import 'product_editor.dart';
import 'login_screen.dart';
import '../widgets/login_robot.dart';
import '../widgets/switch_robot.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({
    super.key,
    this.api,
    this.accountLabel,
    this.onSignOut,
    this.accountUser,
  });
  final ApiService? api;
  final String? accountLabel;
  final User? accountUser;
  final Future<void> Function()? onSignOut;
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late final ApiService _api = widget.api ?? ApiService();
  final _cart = Cart();
  final _companionController = LoginRobotController();
  late final _checkout = CheckoutCoordinator(_cart, _api);
  final _notice = ValueNotifier<String?>(null);
  Timer? _noticeTimer;
  final _search = TextEditingController();
  final _scroll = ScrollController();
  List<Game> _games = [];
  CatalogFilter _filter = const CatalogFilter();
  bool _loading = true, _admin = false, _signingOut = false;
  String? _error;
  int _tab = 0;
  final _deleting = <int>{};
  late final _conversation = AssistantConversation(
    _api,
    onProducts: _acceptRecommendations,
  );
  bool _clientAccess = false, _chatOpen = false;
  DateTime? _robotDown;
  Offset? _robotPointer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _acceptRecommendations(List<Game> products) {
    if (!mounted || products.isEmpty) return;
    final latest = {for (final game in _games) game.id: game};
    for (final game in products) {
      latest[game.id] = game;
    }
    setState(() => _games = latest.values.toList());
    _cart.reconcile(_games);
  }

  Future<void> _loadRole() async {
    try {
      final admin = await _api.canManageCatalog();
      if (mounted) {
        setState(() {
          _admin = admin;
          _clientAccess = !admin;
          if (admin) {
            _chatOpen = false;
            if (_tab == 1) _tab = 0;
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _admin = false;
          _clientAccess = false;
          _chatOpen = false;
          if (_tab == 1) _tab = 0;
        });
      }
    }
  }

  Future<void> _load() async {
    unawaited(_loadRole());
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final games = await _api.getGames();
      if (!mounted) return;
      _cart.reconcile(games);
      setState(() {
        _games = games;
        _loading = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error is ApiException
              ? error.message
              : 'Servidor no disponible';
        });
      }
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        content: Text(text),
      ),
    );
  }

  void _add(Game game) {
    if (!_clientAccess) return;
    final added = _cart.add(game);
    final message = _checkout.locked
        ? 'Confirma el estado de la compra antes de modificar el carrito.'
        : added
        ? 'Producto agregado al carrito'
        : 'No hay más unidades disponibles.';
    _noticeTimer?.cancel();
    _notice.value = message;
    _noticeTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) _notice.value = null;
    });
    _message(message);
  }

  Future<void> _pay() async {
    if (!_clientAccess || _checkout.busy) return;
    try {
      final receipt = await _checkout.pay();
      if (receipt == null || !mounted) return;
      setState(() {
        _tab = 0;
        _chatOpen = false;
      });
      unawaited(_load());
      await showDialog<void>(
        context: context,
        builder: (_) => PurchaseConfirmation(receipt: receipt),
      );
    } catch (error) {
      if (!mounted) return;
      _message(
        _checkout.locked
            ? 'No se pudo confirmar la compra. Pulsa Pagar para comprobar su estado sin duplicarla.'
            : error is ApiException
            ? error.message
            : 'No se pudo completar la compra.',
      );
      if (!_checkout.locked) unawaited(_load());
    }
  }

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    try {
      await (widget.onSignOut?.call() ?? (() async {
        await TwitchAuthService.signOut();
        await FirebaseAuth.instance.signOut();
      })());
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
          (_) => false,
        );
      }
    } catch (_) {
      if (mounted) _message('No se pudo cerrar la sesión. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  Future<void> _edit([Game? game]) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProductEditor(api: _api, game: game),
      ),
    );
    if (changed == true && mounted) await _load();
  }

  Future<void> _delete(Game game) async {
    if (_deleting.contains(game.id)) return;
    setState(() => _deleting.add(game.id));
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('¿Eliminar videojuego?'),
          content: Text('Se eliminará ${game.title} del catálogo.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      try {
        await _api.deleteGame(game.id);
        if (mounted) {
          _message('Videojuego eliminado');
          await _load();
        }
      } catch (e) {
        if (mounted) {
          _message(
            e is ApiException
                ? e.message
                : 'No se pudo eliminar el videojuego.',
          );
        }
      }
    } finally {
      if (mounted) setState(() => _deleting.remove(game.id));
    }
  }

  Future<void> _clearCart() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Vaciar el carrito?'),
        content: const Text(
          'Se quitarán todos los videojuegos de tu selección.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Vaciar carrito'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) _cart.clear();
  }

  void _details(Game game) {
    _notice.value = null;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => ListenableBuilder(
        listenable: Listenable.merge([_cart, _notice]),
        builder: (context, _) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            24,
            0,
            24,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GameCover(game, width: 96, height: 124),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          game.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          game.formattedPrice,
                          style: const TextStyle(
                            fontSize: 22,
                            color: venusBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _detail('Plataforma', game.platform),
              _detail('Categoría', game.category),
              _detail('Existencias', '${_cart.remaining(game)} disponibles'),
              const SizedBox(height: 20),
              if (_clientAccess)
                ListenableBuilder(
                  listenable: _cart,
                  builder: (_, _) => FilledButton.icon(
                    onPressed: !_checkout.locked && _cart.remaining(game) > 0
                        ? () => _add(game)
                        : null,
                    icon: const Icon(Icons.add_shopping_cart_outlined),
                    label: Text(
                      _cart.available(game) <= 0
                          ? 'Agotado'
                          : _cart.remaining(game) <= 0
                          ? 'Límite de existencias'
                          : 'Agregar al carrito',
                    ),
                  ),
                ),
              if (_notice.value != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(_notice.value!, textAlign: TextAlign.center),
                  ),
                ),
              if (_cart.remaining(game) == 0)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'No hay más unidades disponibles.',
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detail(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: venusBlue)),
        ),
        const SizedBox(width: 16),
        Flexible(child: Text(value, textAlign: TextAlign.right)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_cart, _checkout]),
    builder: (context, _) => PopScope(
      canPop: !_checkout.locked && !_chatOpen,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _chatOpen) {
          FocusScope.of(context).unfocus();
          setState(() => _chatOpen = false);
        }
      },
      child: Scaffold(
        body: AmbientBackground(
          child: SafeArea(
            bottom: false,
            child: IndexedStack(
              index: _tab,
              children: [
                _catalog(),
                _clientAccess ? _cartPage() : const SizedBox.shrink(),
                _account(),
              ],
            ),
          ),
        ),
        bottomNavigationBar: ListenableBuilder(
          listenable: _cart,
          builder: (_, _) => NavigationBar(
            selectedIndex: _clientAccess ? _tab : (_tab == 2 ? 1 : 0),
            onDestinationSelected: (index) {
              FocusScope.of(context).unfocus();
              setState(() => _tab = !_clientAccess && index == 1 ? 2 : index);
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore),
                label: 'Catálogo',
              ),
              if (_clientAccess)
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: _cart.count > 0,
                    label: Text('${_cart.count}'),
                    child: const Icon(Icons.shopping_bag_outlined),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: _cart.count > 0,
                    label: Text('${_cart.count}'),
                    child: const Icon(Icons.shopping_bag),
                  ),
                  label: 'Carrito',
                ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Mi cuenta',
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _catalog() => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Row(
          children: [
            SizedBox(
              width: 32,
              child: _chatOpen
                  ? IconButton(
                      tooltip: 'Volver al catálogo',
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        FocusScope.of(context).unfocus();
                        setState(() => _chatOpen = false);
                      },
                      icon: const Icon(Icons.arrow_back),
                    )
                  : const Icon(
                      Icons.sports_esports,
                      size: 22,
                      color: venusBlue,
                    ),
            ),
            Expanded(
              child: Text(
                _chatOpen ? 'PLAY Assistant' : 'VENUS / PLAY',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                  fontSize: 13,
                ),
              ),
            ),
            Listener(
              onPointerDown: (event) {
                _robotDown = DateTime.now();
                _robotPointer = event.position;
              },
              onPointerUp: (event) {
                final tap =
                    _robotDown != null &&
                    DateTime.now().difference(_robotDown!).inMilliseconds <
                        500 &&
                    _robotPointer != null &&
                    (event.position - _robotPointer!).distance < 18;
                if (tap && _clientAccess && !_chatOpen) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) setState(() => _chatOpen = true);
                  });
                }
              },
              child: Tooltip(
                message: _clientAccess
                    ? 'Abrir PLAY Assistant'
                    : 'Mascota de VENUS / PLAY',
                child: SizedBox(
                  key: const ValueKey('catalog-companion'),
                  width: 96,
                  height: 48,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: 340,
                      child: SwitchRobot(authRobot: _companionController),
                    ),
                  ),
                ),
              ),
            ),
            if (_chatOpen)
              IconButton(
                tooltip: 'Nueva conversación',
                onPressed: _conversation.reset,
                icon: const Icon(Icons.edit_square),
              )
            else
              IconButton(
                tooltip: 'Actualizar catálogo',
                onPressed: _loading ? null : _load,
                icon: const Icon(Icons.refresh, size: 22),
              ),
          ],
        ),
      ),
      Expanded(
        child: IndexedStack(
          index: _chatOpen ? 1 : 0,
          children: [
            _catalogContent(),
            AssistantConversationView(
              conversation: _conversation,
              cart: _cart,
              onDetails: _details,
              onAdd: _add,
              resolve: (game) =>
                  _games.where((g) => g.id == game.id).firstOrNull ?? game,
            ),
          ],
        ),
      ),
    ],
  );

  Widget _catalogContent() {
    final games = _filter.apply(
      _games,
      _search.text,
      available: _cart.remaining,
    );
    final categories = _games.map((g) => g.category).toSet().toList()..sort();
    final browsing = _search.text.trim().isEmpty && !_filter.isActive;
    return RefreshIndicator(
      onRefresh: _load,
      child: CustomScrollView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Descubre',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tu próxima aventura empieza aquí.',
                    style: TextStyle(color: venusBlue),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _search,
                          onChanged: (_) => setState(() {}),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'Buscar videojuegos',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _search.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Borrar búsqueda',
                                    onPressed: () => setState(_search.clear),
                                    icon: const Icon(Icons.close),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Badge(
                        isLabelVisible: _filter.isActive,
                        child: IconButton.filledTonal(
                          tooltip: 'Filtros',
                          onPressed: () async {
                            final filter = await showCatalogFilters(
                              context,
                              _games,
                              _filter,
                            );
                            if (filter != null && mounted) {
                              setState(() => _filter = filter);
                            }
                          },
                          icon: const Icon(Icons.tune),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Todos'),
                      selected: _filter.category == null,
                      onSelected: (_) =>
                          setState(() => _filter = _filter.withCategory(null)),
                    ),
                  ),
                  ...categories.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c),
                        selected: _filter.category == c,
                        onSelected: (selected) => setState(
                          () => _filter = _filter.withCategory(
                            selected ? c : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_loading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          if (_error != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(Icons.cloud_off_outlined, size: 36),
                    const SizedBox(height: 12),
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _load,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            ),
          if (!_loading && _error == null && browsing && games.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 24, 24, 14),
                child: Text(
                  'Para descubrir',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height:
                    186 +
                    MediaQuery.textScalerOf(context).scale(12) * 1.5 +
                    MediaQuery.textScalerOf(context).scale(16) * 1.4 +
                    MediaQuery.textScalerOf(context).scale(12) * 1.5 +
                    MediaQuery.textScalerOf(context).scale(14) * 1.5,
                child: LayoutBuilder(
                  builder: (context, constraints) => ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: games.take(5).length,
                    separatorBuilder: (_, _) => const SizedBox(width: 16),
                    itemBuilder: (_, index) {
                      final game = games[index];
                      final width = (constraints.maxWidth * .66).clamp(
                        180.0,
                        280.0,
                      );
                      return SizedBox(
                        width: width,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _details(game),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GameCover(game, width: width, height: 156),
                              const SizedBox(height: 10),
                              Text(
                                game.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                game.platform,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: venusBlue,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                game.formattedPrice,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${_cart.remaining(game)} disponibles',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: venusBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      browsing ? 'Explora el catálogo' : 'Resultados',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '${games.length}',
                    style: const TextStyle(color: venusBlue),
                  ),
                ],
              ),
            ),
          ),
          if (!_loading && _error == null && games.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      _games.isEmpty
                          ? 'Aún no hay videojuegos en el catálogo.'
                          : 'No hay coincidencias con estos filtros.',
                    ),
                    if (_filter.isActive || _search.text.isNotEmpty)
                      TextButton(
                        onPressed: () => setState(() {
                          _filter = const CatalogFilter();
                          _search.clear();
                        }),
                        child: const Text('Limpiar búsqueda y filtros'),
                      ),
                  ],
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            sliver: SliverList.builder(
              itemCount: games.length,
              itemBuilder: (_, i) => GameRow(
                game: games[i],
                stockLabel: '${_cart.remaining(games[i])} disponibles',
                onTap: () => _details(games[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cartPage() => ListenableBuilder(
    listenable: _cart,
    builder: (_, _) => CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Tu carrito',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        if (_cart.lines.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      size: 56,
                      color: venusTeal,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Tu próxima aventura te espera.',
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => setState(() => _tab = 0),
                      child: const Text('Explorar videojuegos'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverList.builder(
            itemCount: _cart.lines.length,
            itemBuilder: (_, index) {
              final line = _cart.lines[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  children: [
                    GameRow(
                      game: line.game,
                      stockLabel: !line.listed
                          ? '0 disponibles · Ya no está en el catálogo'
                          : line.needsAttention
                          ? '${_cart.remaining(line.game)} disponibles · Revisa la cantidad'
                          : '${_cart.remaining(line.game)} disponibles',
                      onTap: () => _details(line.game),
                      trailing: IconButton(
                        tooltip: 'Quitar ${line.game.title}',
                        onPressed: _checkout.locked
                            ? null
                            : () => _cart.remove(line.game.id),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '\$${(line.totalCents / 100).toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Disminuir cantidad de ${line.game.title}',
                          onPressed: _checkout.locked
                              ? null
                              : () => _cart.decrease(line.game.id),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '${line.quantity}',
                          semanticsLabel: '${line.quantity} unidades',
                        ),
                        IconButton(
                          tooltip: 'Aumentar cantidad de ${line.game.title}',
                          onPressed:
                              !_checkout.locked &&
                                  line.quantity < line.available
                              ? () => _add(line.game)
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                    const Divider(height: 1),
                  ],
                ),
              );
            },
          ),
        ),
        if (_cart.lines.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_cart.count} ${_cart.count == 1 ? 'producto' : 'productos'} en total',
                  ),
                  const SizedBox(height: 8),
                  Text('Subtotal: \$${_cart.total.toStringAsFixed(2)} MXN'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Total (MXN)',
                          style: TextStyle(fontSize: 20),
                        ),
                      ),
                      Text(
                        '\$${_cart.total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'El carrito no reserva existencias. Los precios y existencias se actualizan al recargar el catálogo.',
                    style: TextStyle(color: venusBlue),
                  ),
                  if (_cart.needsAttention)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text(
                        'Revisa las existencias de tu selección.',
                        style: TextStyle(color: Colors.deepOrange),
                      ),
                    ),
                  const SizedBox(height: 16),
                  const Text(
                    'Compra simulada · Sin cobros reales',
                    style: TextStyle(fontSize: 12, color: venusBlue),
                  ),
                  if (_checkout.locked && !_checkout.busy)
                    const Text(
                      'Comprueba el estado de tu compra con Pagar antes de modificar el carrito.',
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _checkout.busy ? null : _pay,
                      icon: _checkout.busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.shopping_bag_outlined),
                      label: Text(_checkout.busy ? 'Procesando…' : 'Pagar'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _checkout.locked ? null : _clearCart,
                    icon: const Icon(Icons.remove_shopping_cart_outlined),
                    label: const Text('Vaciar carrito'),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );

  Widget _account() {
    final user =
        widget.accountUser ??
        (widget.accountLabel == null
            ? FirebaseAuth.instance.currentUser
            : null);
    final twitch = widget.accountLabel == null && TwitchAuthService.active
        ? TwitchAuthService.client!.auth.currentUser : null;
    final photo = twitch?.userMetadata?['avatar_url'] as String? ?? user?.photoURL;
    final name = twitch?.userMetadata?['full_name'] as String? ??
        twitch?.userMetadata?['name'] as String? ?? user?.displayName;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Mi cuenta',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 24),
        Align(
          alignment: Alignment.centerLeft,
          child: photo == null
              ? const CircleAvatar(
                  radius: 28,
                  backgroundColor: venusIce,
                  child: Icon(Icons.person_outline, color: venusNavy, size: 30),
                )
              : ClipOval(
                  child: Image.network(
                    photo,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    semanticLabel: 'Foto de perfil',
                    errorBuilder: (_, _, _) => const CircleAvatar(
                      radius: 28,
                      child: Icon(Icons.person_outline),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 16),
        if (name?.isNotEmpty == true)
          Text(
            name!,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        Text(
          widget.accountLabel ?? twitch?.email ?? user?.email ?? 'Cuenta VENUS / PLAY',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        if (user?.metadata.creationTime != null)
          Text(
            'Cuenta creada el ${MaterialLocalizations.of(context).formatMediumDate(user!.metadata.creationTime!.toLocal())}',
            style: const TextStyle(color: venusBlue),
          ),
        if (user != null || twitch != null)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('Información de la cuenta'),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: SelectableText(
                  'UID: ${twitch != null ? 'twitch:${twitch.id}' : user!.uid}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        const SizedBox(height: 24),
        if (_admin) ...[
          const Text(
            'Gestionar productos',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => _edit(),
            icon: const Icon(Icons.add),
            label: const Text('Nuevo videojuego'),
          ),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            TextButton(
              onPressed: _load,
              child: const Text('Reintentar cargar catálogo'),
            ),
          ..._games.map(
            (game) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${game.formattedPrice} · ${game.stock} disponibles',
                    style: const TextStyle(color: venusBlue),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton.icon(
                        onPressed: () => _edit(game),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Editar'),
                      ),
                      TextButton.icon(
                        onPressed: _deleting.contains(game.id)
                            ? null
                            : () => _delete(game),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Eliminar'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
        ],
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.logout),
          title: const Text('Cerrar sesión'),
          enabled: !_signingOut && !_checkout.locked,
          onTap: _signOut,
        ),
      ],
    );
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    _noticeTimer?.cancel();
    _notice.dispose();
    _conversation.dispose();
    _checkout.dispose();
    _cart.dispose();
    _companionController.dispose();
    if (widget.api == null) _api.dispose();
    super.dispose();
  }
}
