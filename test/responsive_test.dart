import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_rive_animation/screens/login_screen.dart';
import 'package:login_rive_animation/screens/signup_screen.dart';
import 'package:login_rive_animation/screens/products_screen.dart';
import 'package:login_rive_animation/screens/game_form_screen.dart';
import 'package:login_rive_animation/screens/game_detail_screen.dart';
import 'package:login_rive_animation/theme/app_theme.dart';

import 'catalog_crud_test.dart' show CatalogApi, TestAuth;

void main() {
  for (final spec in [(320.0, 1.0), (360.0, 2.0), (1280.0, 1.0)]) {
    testWidgets(
      'All screens at width ${spec.$1}, text scale ${spec.$2}, reduced motion',
      (tester) async {
        tester.view.physicalSize = Size(spec.$1, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final api = CatalogApi();
        final auth = TestAuth();
        final screens = <Widget>[
          LoginScreen(auth: auth),
          SignUpScreen(auth: auth),
          ProductsScreen(apiService: api, auth: auth),
          GameFormScreen(api: api),
          GameDetailScreen(api: api, id: 1, canManage: true),
        ];
        for (final screen in screens) {
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.dark,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(spec.$2),
                  disableAnimations: true,
                ),
                child: child!,
              ),
              home: screen,
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          expect(
            tester.takeException(),
            isNull,
            reason: 'Initial layout of ${screen.runtimeType}',
          );
          if (find.byType(Scrollable).evaluate().isNotEmpty) {
            await tester.drag(
              find.byType(Scrollable).first,
              const Offset(0, -1600),
            );
            await tester.pump(const Duration(milliseconds: 100));
            expect(
              tester.takeException(),
              isNull,
              reason: 'Scrolled layout of ${screen.runtimeType}',
            );
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pump();
        }
      },
    );
  }
}
