import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Slow, soft glowing motes drifting upward — the "quiet" particles used once
/// the game turns serious.
class FloatingParticles extends StatefulWidget {
  const FloatingParticles({
    super.key,
    this.count = 36,
    this.color = Palette.blush,
    this.secondaryColor = Palette.gold,
  });

  final int count;
  final Color color;
  final Color secondaryColor;

  @override
  State<FloatingParticles> createState() => _FloatingParticlesState();
}

class _FloatingParticlesState extends State<FloatingParticles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  );
  late final List<_Mote> _motes;

  @override
  void initState() {
    super.initState();
    final r = Random(7);
    _motes = List.generate(widget.count, (i) {
      return _Mote(
        x: r.nextDouble(),
        y: r.nextDouble(),
        radius: 0.8 + r.nextDouble() * 2.4,
        speed: 0.4 + r.nextDouble() * 0.9,
        phase: r.nextDouble() * pi * 2,
        alt: r.nextDouble() < 0.3,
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
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _MotePainter(
            _motes,
            _controller,
            widget.color,
            widget.secondaryColor,
          ),
        ),
      ),
    );
  }
}

class _Mote {
  _Mote({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.phase,
    required this.alt,
  });
  final double x, y, radius, speed, phase;
  final bool alt;
}

class _MotePainter extends CustomPainter {
  _MotePainter(this.motes, this.animation, this.color, this.secondary)
    : super(repaint: animation);

  final List<_Mote> motes;
  final Animation<double> animation;
  final Color color;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final v = animation.value;
    for (final m in motes) {
      final y = ((m.y - v * m.speed * 3) % 1.0) * size.height;
      final x = (m.x + 0.02 * sin(v * 40 * m.speed + m.phase)) * size.width;
      final twinkle =
          0.45 + 0.55 * (0.5 + 0.5 * sin(v * 90 * m.speed + m.phase));
      final c = (m.alt ? secondary : color).withValues(alpha: 0.55 * twinkle);
      canvas.drawCircle(
        Offset(x, y),
        m.radius * 3,
        Paint()
          ..color = c.withValues(alpha: 0.12 * twinkle)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawCircle(Offset(x, y), m.radius, Paint()..color = c);
    }
  }

  @override
  bool shouldRepaint(covariant _MotePainter old) => false;
}
