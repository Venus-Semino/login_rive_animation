import 'package:flutter_test/flutter_test.dart';
import 'package:login_rive_animation/models/catalog.dart';

Game game(
  int id, {
  double price = 100,
  int stock = 2,
  String category = 'Aventura',
  int platform = 1,
}) => Game(
  id: id,
  title: 'Juego $id',
  price: price,
  stock: stock,
  category: category,
  consoleId: platform,
  platform: 'Plataforma $platform',
);

void main() {
  test('El catálogo no limita los 11 juegos ni los productos posteriores', () {
    final games = List.generate(12, (i) => game(i));
    expect(const CatalogFilter().apply(games, ''), hasLength(12));
  });
  test('Combina búsqueda, categoría, plataforma, precio, stock y orden', () {
    final games = [
      game(1, price: 200),
      game(2, price: 150),
      game(3, stock: 0),
      game(4, price: 300),
      game(5, platform: 2),
      game(6, category: 'Acción'),
    ];
    const filter = CatalogFilter(
      category: 'Aventura',
      platformId: 1,
      minPrice: 100,
      maxPrice: 250,
      availability: Availability.available,
      order: CatalogOrder.priceAscending,
    );
    expect(filter.apply(games, 'JUEGO ').map((g) => g.id), [2, 1]);
    expect(filter.withCategory('Acción').apply(games, '').map((g) => g.id), [
      6,
    ]);
    expect(filter.category, 'Aventura');
    expect(filter.apply(games, 'sin coincidencias'), isEmpty);
  });
  test('No añade agotados ni cantidades superiores al stock', () {
    final cart = Cart();
    addTearDown(cart.dispose);
    expect(cart.add(game(1, stock: 0)), false);
    expect(cart.add(game(2, price: 12.5)), true);
    expect(cart.add(game(2, price: 12.5)), true);
    expect(cart.add(game(2, price: 12.5)), false);
    expect(cart.count, 2);
    expect(cart.total, 25);
    cart.decrease(2);
    expect(cart.quantity(2), 1);
    cart.remove(2);
    expect(cart.lines, isEmpty);
  });
  test('Actualizar conserva la selección y avisa de cambios en stock o disponibilidad', () {
    final cart = Cart();
    addTearDown(cart.dispose);
    cart.add(game(1));
    cart.add(game(1));
    cart.add(game(2));
    cart.add(game(3));
    cart.reconcile([game(1, price: 220, stock: 1), game(2, stock: 0)]);
    expect(cart.count, 4);
    expect(cart.total, 640);
    expect(cart.needsAttention, true);
    expect(cart.lines.first.game.stock, 1);
    expect(cart.lines.last.listed, false);
    expect(cart.add(game(3)), false);
    cart.clear();
    expect(cart.lines, isEmpty);
  });
}
