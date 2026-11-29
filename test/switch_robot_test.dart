import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_rive_animation/widgets/login_robot.dart';
import 'package:login_rive_animation/widgets/switch_robot.dart';
import 'package:login_rive_animation/theme/app_theme.dart';
import 'package:rive/rive.dart' as rive;

Future<void> loadSwitch(WidgetTester tester) async {
  for (var i = 0; i < 120; i++) {
    if (find
        .byKey(const ValueKey('switch-robot-artwork'))
        .evaluate()
        .isNotEmpty) {
      return;
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  fail('No se pudo cargar el archivo real swich_robot.riv');
}

Future<void> settleMotion(WidgetTester tester) async {
  for (var i = 0; i < 120; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  test(
    'Second asset preserves its real artboards, tracks and inputs',
    () async {
      await rive.RiveFile.initialize();
      final file = rive.RiveFile.import(
        await rootBundle.load(SwitchRobot.asset),
      );
      expect(
        file.artboards.map((b) => b.name),
        containsAll(['Reference', 'Demo', 'Robot', 'Demo v3', 'Demo_v2']),
      );
      final board = file.artboardByName('Demo v3')!;
      expect(
        board.animations.map((a) => a.name),
        containsAll(['1', '2', '1-2', '2-1']),
      );
      final machine = rive.StateMachineController.fromArtboard(
        board,
        'State Machine 1',
      )!;
      expect(machine.findInput<double>('numButton'), isA<rive.SMINumber>());
      expect(machine.findInput<double>('numHover'), isA<rive.SMINumber>());
      expect(machine.hitComponents, isEmpty);
      machine.dispose();
    },
  );
  for (final width in [240.0, 360.0, 768.0]) {
    testWidgets('Real movement and repeated taps stay within area at $width', (
      tester,
    ) async {
      final auth = LoginRobotController();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                child: SwitchRobot(authRobot: auth),
              ),
            ),
          ),
        ),
      );
      await loadSwitch(tester);
      await settleMotion(tester);
      final board = tester
          .widget<rive.Rive>(find.byKey(const ValueKey('switch-robot-artwork')))
          .artboard;
      final robot = board.component<rive.RuntimeNestedArtboard>('Robot')!;
      final x1 = robot.x;
      for (var i = 0; i < 6; i++) {
        await tester.tap(find.byKey(const ValueKey('switch-robot-tap')));
        await settleMotion(tester);
        if (i.isEven) {
          expect((robot.x - x1).abs(), greaterThan(500));
        } else {
          expect((robot.x - x1).abs(), lessThan(20));
        }
        expect(robot.worldTransform[4], inInclusiveRange(100, 900));
        expect(robot.worldTransform[5], inInclusiveRange(50, 450));
        expect(board.animationControllers.length, 1);
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox());
      auth.dispose();
    });
  }
  testWidgets(
    'Success, failure and loading take priority over taps; reduced motion settles',
    (tester) async {
      final auth = LoginRobotController();
      Future<void> mount({bool enabled = true, bool reduced = false}) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: Scaffold(
                body: SwitchRobot(authRobot: auth, enabled: enabled),
              ),
            ),
          ),
        );
        await loadSwitch(tester);
      }

      await mount();
      await settleMotion(tester);
      final board = tester
          .widget<rive.Rive>(find.byKey(const ValueKey('switch-robot-artwork')))
          .artboard;
      final machine =
          board.animationControllers.single as rive.StateMachineController;
      final input = machine.findInput<double>('numButton')!;
      for (final event in [auth.succeed, auth.fail]) {
        event();
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('switch-robot-tap')));
        await tester.pump();
        expect(input.value, 1);
      }
      auth.finishFeedback();
      await mount(enabled: false);
      await tester.tap(find.byKey(const ValueKey('switch-robot-tap')));
      expect(input.value, 1);
      await mount(reduced: true);
      await tester.tap(find.byKey(const ValueKey('switch-robot-tap')));
      await tester.pump();
      expect(input.value, 2);
      expect(
        board.component<rive.RuntimeNestedArtboard>('Robot')!.x,
        greaterThan(-100),
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      auth.dispose();
    },
  );
}
