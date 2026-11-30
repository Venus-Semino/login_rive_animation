import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rive/rive.dart' as rive;
import 'package:rive/components.dart' show Node;

import 'login_robot.dart';

/// The asset's Demo v3 state machine owns the movement (1-2 and 2-1).
/// It has no pointer listeners, so Flutter supplies accessible taps.
class SwitchRobot extends StatefulWidget {
  const SwitchRobot({
    super.key,
    required this.authRobot,
    this.enabled = true,
    this.compact = false,
  });
  static const asset = 'assets/swich_robot.riv';
  final LoginRobotController authRobot;
  final bool enabled;
  final bool compact;
  @override
  State<SwitchRobot> createState() => _SwitchRobotState();
}

class _SwitchRobotState extends State<SwitchRobot> {
  rive.Artboard? _board;
  rive.StateMachineController? _machine;
  rive.SMINumber? _button;
  rive.SMINumber? _hover;
  int _position = 1;
  bool _failed = false;
  bool get _canMove =>
      widget.enabled && !widget.authRobot.feedbackActive && _button != null;

  @override
  void initState() {
    super.initState();
    widget.authRobot.addListener(_changed);
    _load();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    try {
      final file = await rive.RiveFile.asset(SwitchRobot.asset);
      if (!mounted) return;
      final board = file.artboardByName('Demo v3')!.instance();
      // Reframe the verified Demo group around the two real positions.
      // Only the surrounding demo paint is hidden; the nested robot, its
      // animation and the original asset bytes remain untouched.
      board.width = 1000;
      board.height = 500;
      board.forEachComponent((component) {
        if (component is Node && component.name == 'Demo') {
          component.x = 800;
          component.y = 260;
        }
        if (component is rive.Fill) component.isVisible = false;
        if (component is rive.Stroke) component.isVisible = false;
      });
      final machine = rive.StateMachineController.fromArtboard(
        board,
        'State Machine 1',
      );
      final button = machine?.findInput<double>('numButton');
      final hover = machine?.findInput<double>('numHover');
      if (machine == null ||
          button is! rive.SMINumber ||
          hover is! rive.SMINumber) {
        machine?.dispose();
        throw StateError('El contrato del robot interactivo cambió.');
      }
      if (widget.compact) {
        final robot = board.component<rive.RuntimeNestedArtboard>('Robot');
        robot?.scaleX = 2;
        robot?.scaleY = 2;
      }
      board.addController(machine);
      button.value = 1;
      hover.value = 1;
      setState(() {
        _board = board;
        _machine = machine;
        _button = button;
        _hover = hover;
      });
    } catch (error) {
      debugPrint('Robot interactivo: $error');
      if (mounted) setState(() => _failed = true);
    }
  }

  void _move() {
    if (!_canMove) return;
    setState(() {
      _position = _position == 1 ? 2 : 1;
      _button!.value = _position.toDouble();
      _hover!.value = _position.toDouble();
    });
    // Honor reduced motion by settling the real transition without a ticker.
    if (MediaQuery.disableAnimationsOf(context)) {
      _board?.advance(0);
      _board?.advance(2);
      _board?.advance(0);
    }
  }

  @override
  void didUpdateWidget(covariant SwitchRobot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.authRobot != widget.authRobot) {
      oldWidget.authRobot.removeListener(_changed);
      widget.authRobot.addListener(_changed);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      FocusableActionDetector(
        enabled: _canMove,
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _move();
              return null;
            },
          ),
        },
        child: Semantics(
          button: true,
          enabled: _canMove,
          label: 'Cambiar posición del robot',
          value: 'Posición $_position de 2',
          onTap: _canMove ? _move : null,
          child: GestureDetector(
            key: const ValueKey('switch-robot-tap'),
            behavior: HitTestBehavior.opaque,
            onTap: _canMove ? _move : null,
            child: SizedBox(
              height: widget.compact ? 70 : 170,
              width: double.infinity,
              child: ClipRect(
                child: _board == null
                    ? Center(
                        child: _failed
                            ? const Icon(Icons.smart_toy_outlined)
                            : const Icon(Icons.smart_toy_outlined),
                      )
                    : TickerMode(
                        enabled: !MediaQuery.disableAnimationsOf(context),
                        child: rive.Rive(
                          key: const ValueKey('switch-robot-artwork'),
                          artboard: _board!,
                          fit: BoxFit.contain,
                          alignment: Alignment.center,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  @override
  void dispose() {
    widget.authRobot.removeListener(_changed);
    if (_machine != null) {
      _board?.removeController(_machine!);
    }
    super.dispose();
  }
}
