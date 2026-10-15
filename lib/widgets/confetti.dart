import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/app_theme.dart';
import 'animated_heart.dart';

/// Self-contained confetti: two cannon bursts from the bottom corners, a
/// shower from the top, then a light drift of petals that fades out.
class Confetti extends StatefulWidget {
  const Confetti({
    super.key,
    this.colors = const [
      Palette.rose,
      Palette.gold,
      Palette.blush,
      Palette.pearl,
      Color(0xFFD86A8E),
    ],
    this.duration = const Duration(seconds: 7),
  });

  final List<Color> colors;
  final Duration duration;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  final List<_Piece> _pieces = [];
  final Random _random = Random();
  final ValueNotifier<int> _frame = ValueNotifier(0);
  late final Ticker _ticker = createTicker(_onTick);
  Duration _last = Duration.zero;
  double _time = 0;
  Size _size = Size.zero;
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_ticker.isActive) _ticker.start();
  }

  void _seed(Size size) {
    _seeded = true;
    final scale = context.reduceMotion ? 0.25 : 1.0;
    final n = (90 * scale).round();
    for (var i = 0; i < n; i++) {
      final left = i.isEven;
      final angle =
          (left ? -pi / 3 : -2 * pi / 3) + (_random.nextDouble() - 0.5) * 0.7;
      final speed = size.height * (0.9 + _random.nextDouble() * 0.7);
      _pieces.add(
        _make(
          Offset(left ? 0 : size.width, size.height),
          Offset(cos(angle) * speed, sin(angle) * speed),
        ),
      );
    }
    for (var i = 0; i < (70 * scale).round(); i++) {
      _pieces.add(
        _make(
          Offset(
            _random.nextDouble() * size.width,
            -_random.nextDouble() * size.height * 0.5,
          ),
          Offset(
            (_random.nextDouble() - 0.5) * 60,
            40 + _random.nextDouble() * 80,
          ),
        ),
      );
    }
  }

  _Piece _make(Offset pos, Offset vel) => _Piece(
    pos: pos,
    vel: vel,
    color: widget.colors[_random.nextInt(widget.colors.length)],
    size: 6 + _random.nextDouble() * 8,
    spin: (_random.nextDouble() - 0.5) * 12,
    rotation: _random.nextDouble() * pi,
    shape: _random.nextInt(10) < 2 ? 2 : _random.nextInt(2),
    flutter: _random.nextDouble() * pi * 2,
  );

  void _onTick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _last = elapsed;
    _time += dt;
    if (_size == Size.zero) return;
    if (!_seeded) _seed(_size);
    final total = widget.duration.inMilliseconds / 1000;
    if (_time < total - 2 && _random.nextDouble() < 0.25) {
      _pieces.add(
        _make(
          Offset(_random.nextDouble() * _size.width, -20),
          Offset(
            (_random.nextDouble() - 0.5) * 40,
            60 + _random.nextDouble() * 60,
          ),
        ),
      );
    }
    for (final p in _pieces) {
      p.vel = Offset(
        p.vel.dx * (1 - 1.2 * dt),
        p.vel.dy * (1 - 1.2 * dt) + 520 * dt,
      );
      final maxFall = 140.0;
      if (p.vel.dy > maxFall) p.vel = Offset(p.vel.dx, maxFall);
      p.pos += p.vel * dt + Offset(sin(_time * 3 + p.flutter) * 30 * dt, 0);
      p.rotation += p.spin * dt;
    }
    _pieces.removeWhere((p) => p.pos.dy > _size.height + 40);
    if (_time > total && _pieces.isEmpty) _ticker.stop();
    _frame.value++;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          _size = constraints.biggest;
          return RepaintBoundary(
            child: CustomPaint(
              size: constraints.biggest,
              painter: _ConfettiPainter(_pieces, _frame),
            ),
          );
        },
      ),
    );
  }
}

class _Piece {
  _Piece({
    required this.pos,
    required this.vel,
    required this.color,
    required this.size,
    required this.spin,
    required this.rotation,
    required this.shape,
    required this.flutter,
  });
  Offset pos;
  Offset vel;
  final Color color;
  final double size;
  final double spin;
  double rotation;
  final int shape;
  final double flutter;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, Listenable repaint) : super(repaint: repaint);
  final List<_Piece> pieces;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in pieces) {
      final paint = Paint()..color = p.color;
      canvas.save();
      canvas.translate(p.pos.dx, p.pos.dy);
      canvas.rotate(p.rotation);
      switch (p.shape) {
        case 0:
          canvas.scale(1, cos(p.rotation * 2).abs() * 0.8 + 0.2);
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * 0.5,
            ),
            paint,
          );
        case 1:
          canvas.drawCircle(Offset.zero, p.size * 0.32, paint);
        default:
          final s = Size.square(p.size * 1.3);
          canvas.translate(-s.width / 2, -s.height / 2);
          canvas.drawPath(heartPath(s), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => true;
}
