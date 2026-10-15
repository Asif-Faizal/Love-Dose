import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Bright, bouncy arcade background with drifting shapes (stars, circles,
/// squiggles — deliberately nothing romantic).
class PlayfulBackground extends StatefulWidget {
  const PlayfulBackground({
    super.key,
    required this.child,
    this.colors = const [Palette.grape, Palette.sky],
    this.shapeCount = 14,
  });

  final Widget child;
  final List<Color> colors;
  final int shapeCount;

  @override
  State<PlayfulBackground> createState() => _PlayfulBackgroundState();
}

class _PlayfulBackgroundState extends State<PlayfulBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );
  late final List<_Shape> _shapes;

  @override
  void initState() {
    super.initState();
    final r = Random(42);
    _shapes = List.generate(widget.shapeCount, (i) {
      return _Shape(
        x: r.nextDouble(),
        y: r.nextDouble(),
        size: 10 + r.nextDouble() * 26,
        speed: 0.3 + r.nextDouble() * 0.7,
        phase: r.nextDouble() * pi * 2,
        type: i % 3,
        color: const [
          Palette.lemon,
          Palette.mint,
          Palette.bubblegum,
          Palette.tangerine,
        ][i % 4],
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: widget.colors,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: _ShapesPainter(_shapes, _controller)),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _Shape {
  _Shape({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.phase,
    required this.type,
    required this.color,
  });
  final double x, y, size, speed, phase;
  final int type;
  final Color color;
}

class _ShapesPainter extends CustomPainter {
  _ShapesPainter(this.shapes, this.animation) : super(repaint: animation);
  final List<_Shape> shapes;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value * 2 * pi;
    for (final s in shapes) {
      final dx = (s.x + 0.03 * sin(t * s.speed + s.phase)) * size.width;
      final dy =
          ((s.y - animation.value * s.speed * 0.6) % 1.1 - 0.05) * size.height;
      final paint = Paint()..color = s.color.withValues(alpha: 0.18);
      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(t * s.speed + s.phase);
      switch (s.type) {
        case 0:
          canvas.drawPath(_star(s.size), paint);
        case 1:
          canvas.drawCircle(Offset.zero, s.size / 2, paint);
        default:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: s.size,
                height: s.size * 0.4,
              ),
              Radius.circular(s.size),
            ),
            paint,
          );
      }
      canvas.restore();
    }
  }

  Path _star(double size) {
    final path = Path();
    final r = size / 2;
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? r : r * 0.45;
      final a = -pi / 2 + i * pi / 5;
      final p = Offset(cos(a) * radius, sin(a) * radius);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant _ShapesPainter old) => false;
}
