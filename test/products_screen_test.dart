import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_rive_animation/models/videogame.dart';
import 'package:login_rive_animation/screens/login_screen.dart';
import 'package:login_rive_animation/screens/products_screen.dart';
import 'package:login_rive_animation/services/api_service.dart';

// Fixtures only: no products are simulated in the production application.
class _Api extends Fake implements ApiService {
  int calls = 0;
  bool failFirst = false;
  List<Videogame> games = const [
    Videogame(
      gameId: 1,
      title: 'Contrato UI',
      price: 129.99,
      stock: 4,
      category: 'Puzles',
    ),
  ];
  @override
  Future<bool> puedeAdministrarCatalogo() async => false;
  @override
  Future<List<Videogame>> obtenerProductos() async {
    calls++;
    if (failFirst && calls == 1) {
      throw const ApiException('Error de conexión de prueba');
    }
    return games;
  }
}

class _Auth extends Fake implements FirebaseAuth {
  int signOutCalls = 0;
  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}

void main() {
  testWidgets(
    'Catálogo muestra título, precio, stock y categoría del servicio',
    (tester) async {
      final api = _Api();
      await tester.pumpWidget(
        MaterialApp(
          home: ProductsScreen(apiService: api, auth: _Auth()),
        ),
      );
      await tester.pump();
      expect(find.text('Contrato UI'), findsOneWidget);
      expect(find.text(r'$129.99 MXN'), findsOneWidget);
      expect(find.text('Existencias: 4'), findsOneWidget);
      expect(find.text('Puzles'), findsWidgets);
      expect(api.calls, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Reintentar consulta otra vez; no muestra productos inventados al fallar',
    (tester) async {
      final api = _Api()..failFirst = true;
      await tester.pumpWidget(
        MaterialApp(
          home: ProductsScreen(apiService: api, auth: _Auth()),
        ),
      );
      await tester.pump();
      expect(find.text('Contrato UI'), findsNothing);
      await tester.tap(find.text('Reintentar'));
      await tester.pump();
      await tester.pump();
      expect(api.calls, 2);
      expect(find.text('Contrato UI'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('Catálogo vacío conserva su estado vacío', (tester) async {
    final api = _Api()..games = [];
    await tester.pumpWidget(
      MaterialApp(
        home: ProductsScreen(apiService: api, auth: _Auth()),
      ),
    );
    await tester.pump();
    expect(find.text('No hay productos disponibles'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'Cerrar sesión desde catálogo regresa al login y limpia la navegación',
    (tester) async {
      final auth = _Auth();
      await tester.pumpWidget(
        MaterialApp(
          home: ProductsScreen(apiService: _Api(), auth: auth),
        ),
      );
      await tester.pump();
      await tester.tap(find.byTooltip('Cerrar sesión'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(auth.signOutCalls, 1);
      expect(find.byType(LoginScreen), findsOneWidget);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      expect(navigator.canPop(), isFalse);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
}
