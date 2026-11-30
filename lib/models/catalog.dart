import 'package:flutter/foundation.dart';

class Game {
  const Game({
    required this.id,
    required this.title,
    required this.price,
    required this.stock,
    required this.category,
    required this.consoleId,
    required this.platform,
    this.imageUrl,
  });

  factory Game.fromJson(Map<String, dynamic> json) => Game(
    id: (json['gameId'] as num).toInt(),
    title: json['title'] as String,
    price: (json['price'] as num).toDouble(),
    stock: (json['stock'] as num?)?.toInt() ?? 0,
    category: json['category'] as String? ?? 'Sin clasificar',
    consoleId: (json['consoleId'] as num).toInt(),
    platform: json['consoleName'] as String? ?? 'Plataforma sin especificar',
    imageUrl: json['imageUrl'] as String?,
  );

  final int id, stock, consoleId;
  final String title, category, platform;
  final double price;
  final String? imageUrl;
  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
}

enum CatalogOrder { original, priceAscending, priceDescending, name }

enum Availability { all, available, unavailable }

class CatalogFilter {
  const CatalogFilter({
    this.category,
    this.platformId,
    this.minPrice,
    this.maxPrice,
    this.availability = Availability.all,
    this.order = CatalogOrder.original,
  });
  final String? category;
  final int? platformId;
  final double? minPrice, maxPrice;
  final Availability availability;
  final CatalogOrder order;
  bool get isActive =>
      category != null ||
      platformId != null ||
      minPrice != null ||
      maxPrice != null ||
      availability != Availability.all ||
      order != CatalogOrder.original;

  CatalogFilter withCategory(String? value) => CatalogFilter(
    category: value,
    platformId: platformId,
    minPrice: minPrice,
    maxPrice: maxPrice,
    availability: availability,
    order: order,
  );

  List<Game> apply(
    Iterable<Game> games,
    String query, {
    int Function(Game)? available,
  }) {
    final search = query.trim().toLowerCase();
    final result = games
        .where(
          (g) =>
              (search.isEmpty ||
                  '${g.title} ${g.category} ${g.platform}'
                      .toLowerCase()
                      .contains(search)) &&
              (category == null || g.category == category) &&
              (platformId == null || g.consoleId == platformId) &&
              (minPrice == null || g.price >= minPrice!) &&
              (maxPrice == null || g.price <= maxPrice!) &&
              (availability != Availability.available ||
                  (available?.call(g) ?? g.stock) > 0) &&
              (availability != Availability.unavailable ||
                  (available?.call(g) ?? g.stock) <= 0),
        )
        .toList();
    switch (order) {
      case CatalogOrder.original:
        break;
      case CatalogOrder.priceAscending:
        result.sort((a, b) => a.price.compareTo(b.price));
      case CatalogOrder.priceDescending:
        result.sort((a, b) => b.price.compareTo(a.price));
      case CatalogOrder.name:
        result.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
    }
    return result;
  }
}

class CartLine {
  CartLine(this.game, this.quantity);
  Game game;
  int quantity;
  bool listed = true;
  int get available => listed ? game.stock : 0;
  bool get needsAttention => quantity > available;
  int get totalCents => (game.price * 100).round() * quantity;
}

/// Carrito de la sesión. Nunca crea compras ni descuenta existencias localmente.
class Cart extends ChangeNotifier {
  final Map<int, CartLine> _lines = {};
  List<CartLine> get lines => List.unmodifiable(_lines.values);
  int get count => _lines.values.fold(0, (n, line) => n + line.quantity);
  double get total =>
      _lines.values.fold(0, (n, line) => n + line.totalCents) / 100;
  bool get needsAttention => _lines.values.any((line) => line.needsAttention);
  bool locked = false;
  void setLocked(bool value) {
    locked = value;
    notifyListeners();
  }

  int remaining(Game game) =>
      (available(game) - quantity(game.id)).clamp(0, 2147483647);
  int available(Game game) => _lines[game.id]?.available ?? game.stock;
  void clear() {
    if (locked) return;
    _lines.clear();
    notifyListeners();
  }

  int quantity(int id) => _lines[id]?.quantity ?? 0;
  bool add(Game game) {
    if (locked || remaining(game) <= 0) return false;
    _lines.putIfAbsent(game.id, () => CartLine(game, 0)).quantity++;
    notifyListeners();
    return true;
  }

  void remove(int id) {
    if (locked) return;
    _lines.remove(id);
    notifyListeners();
  }

  void decrease(int id) {
    if (locked) return;
    final line = _lines[id];
    if (line == null) return;
    if (line.quantity <= 1) {
      _lines.remove(id);
    } else {
      line.quantity--;
    }
    notifyListeners();
  }

  void reconcile(List<Game> games) {
    final current = {for (final game in games) game.id: game};
    for (final id in _lines.keys.toList()) {
      final game = current[id];
      _lines[id]!.listed = game != null;
      if (game != null) _lines[id]!.game = game;
    }
    notifyListeners();
  }
}
