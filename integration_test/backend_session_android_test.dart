import 'dart:math';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:login_rive_animation/firebase_options.dart';
import 'package:login_rive_animation/services/api_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'API real exige token y acepta la identidad Firebase persistida',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: Text('Verificación de conexión'))),
        ),
      );
      await tester.pump();
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      final anonymous = await http.get(
        Uri.parse('${ApiService.baseUrl}/auth/me'),
      );
      expect(anonymous.statusCode, 401);
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        markTestSkipped(
          'No hay sesión Firebase persistida; requiere iniciar sesión en el teléfono.',
        );
        return;
      }
      final api = ApiService();
      addTearDown(api.dispose);
      final canManage = await api.canManageCatalog();
      const approvedUid = String.fromEnvironment('EXPECTED_ADMIN_UID');
      expect(approvedUid, isNotEmpty);
      expect(canManage, user.uid == approvedUid);
      expect((await api.getGames()).length, greaterThanOrEqualTo(11));
      if (!canManage) {
        await expectLater(
          api.saveGame({'title': 'TEMPORAL_RECHAZADO'}),
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'status', 403),
          ),
        );
        await expectLater(
          api.deleteGame(2147483647),
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'status', 403),
          ),
        );
      }
    },
  );
  testWidgets(
    'CRUD real del administrador utiliza y elimina solo su producto temporal',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(child: Text('Verificación del catálogo')),
          ),
        ),
      );
      await tester.pump();
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        markTestSkipped('No hay sesión Firebase persistida.');
        return;
      }
      final api = ApiService();
      addTearDown(api.dispose);
      if (!await api.canManageCatalog()) {
        markTestSkipped(
          'La sesión persistida es cliente; el CRUD administrativo se verificó con PostgreSQL aislado.',
        );
        return;
      }
      final consoles = await api.getConsoles();
      expect(consoles, isNotEmpty);
      final title =
          'VERIFICACION_TEMPORAL_${DateTime.now().microsecondsSinceEpoch}_${Random.secure().nextInt(1000000)}';
      int? id;
      try {
        final data = <String, dynamic>{
          'title': title,
          'price': 17.50,
          'stock': 2,
          'category': 'Verificación temporal',
          'consoleId': consoles.first['consoleId'],
          'imageUrl': null,
        };
        await api.saveGame(data);
        final created = (await api.getGames()).singleWhere(
          (g) => g.title == title,
        );
        id = created.id;
        expect(created.stock, 2);
        expect(created.price, 17.50);
        await api.saveGame({
          ...data,
          'price': 18.75,
          'stock': 3,
          'category': 'Verificación editada',
        }, id: id);
        final updated = (await api.getGames()).singleWhere((g) => g.id == id);
        expect(updated.price, 18.75);
        expect(updated.stock, 3);
        expect(updated.category, 'Verificación editada');
      } finally {
        final own = (await api.getGames())
            .where((g) => g.title == title)
            .toList();
        for (final game in own) {
          await api.deleteGame(game.id);
        }
      }
      expect((await api.getGames()).any((g) => g.id == id), false);
    },
  );
}
