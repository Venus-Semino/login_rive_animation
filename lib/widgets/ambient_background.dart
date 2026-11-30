import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/venus_theme.dart';

class AmbientBackground extends StatefulWidget {
  const AmbientBackground({super.key, required this.child});
  final Widget child;
  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 36),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (_, _) =>
                CustomPaint(painter: _AmbientPainter(_controller.value)),
          ),
        ),
      ),
      widget.child,
    ],
  );
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _AmbientPainter extends CustomPainter {
  const _AmbientPainter(this.phase);
  final double phase;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xFFF8FBFC), BlendMode.src);
    final angle = phase * math.pi * 2;
    final centers = [
      Offset(size.width * (.12 + .18 * math.sin(angle)), size.height * .12),
      Offset(size.width * (.9 + .12 * math.cos(angle)), size.height * .48),
    ];
    for (var i = 0; i < centers.length; i++) {
      final radius = size.longestSide * .65;
      final color = i == 0 ? venusIce : venusTeal;
      canvas.drawCircle(
        centers[i],
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: i == 0 ? .3 : .1),
              color.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: centers[i], radius: radius)),
      );
    }
  }

  @override
  bool shouldRepaint(_AmbientPainter oldDelegate) => oldDelegate.phase != phase;
}
