import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

Path heartPath(Size size) {
  final w = size.width;
  final h = size.height;
  return Path()
    ..moveTo(w / 2, h * 0.9)
    ..cubicTo(w * 0.1, h * 0.62, -w * 0.02, h * 0.3, w * 0.22, h * 0.13)
    ..cubicTo(w * 0.36, h * 0.03, w * 0.48, h * 0.12, w / 2, h * 0.24)
    ..cubicTo(w * 0.52, h * 0.12, w * 0.64, h * 0.03, w * 0.78, h * 0.13)
    ..cubicTo(w * 1.02, h * 0.3, w * 0.9, h * 0.62, w / 2, h * 0.9)
    ..close();
}

/// A softly glowing, gently beating heart drawn with paths (no emoji), used
/// for the proposal.
class AnimatedHeart extends StatefulWidget {
  const AnimatedHeart({
    super.key,
    this.size = 140,
    this.color = Palette.rose,
    this.glowColor = Palette.gold,
  });

  final double size;
  final Color color;
  final Color glowColor;

  @override
  State<AnimatedHeart> createState() => _AnimatedHeartState();
}

class _AnimatedHeartState extends State<AnimatedHeart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _beat.stop();
    } else if (!_beat.isAnimating) {
      _beat.repeat();
    }
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  /// Double "lub-dub" pulse.
  double _pulse(double t) {
    double bump(double c, double w) => exp(-pow((t - c) / w, 2).toDouble());
    return bump(0.12, 0.06) + 0.6 * bump(0.32, 0.07);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'A glowing heart',
      image: true,
      child: AnimatedBuilder(
        animation: _beat,
        builder: (context, _) {
          final p = _pulse(_beat.value);
          return Transform.scale(
            scale: 1 + 0.07 * p,
            child: CustomPaint(
              size: Size.square(widget.size),
              painter: _HeartPainter(widget.color, widget.glowColor, p),
            ),
          );
        },
      ),
    );
  }
}

class _HeartPainter extends CustomPainter {
  _HeartPainter(this.color, this.glow, this.pulse);
  final Color color;
  final Color glow;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final path = heartPath(size);
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.35 + 0.25 * pulse)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 18 + 10 * pulse),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.4),
          radius: 1.0,
          colors: [
            Color.lerp(color, Colors.white, 0.45)!,
            color,
            Color.lerp(color, Colors.black, 0.35)!,
          ],
          stops: const [0, 0.55, 1],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = glow.withValues(alpha: 0.5 + 0.3 * pulse),
    );
  }

  @override
  bool shouldRepaint(covariant _HeartPainter old) =>
      old.pulse != pulse || old.color != color || old.glow != glow;
}
