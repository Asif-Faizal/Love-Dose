import 'dart:math';

import 'package:flutter/material.dart';

import '../models/mission_stage.dart';
import '../theme/app_theme.dart';

/// The prize wheel. [rotation] is in radians; segment 0 starts at the top
/// pointer and segments run clockwise.
class SpinWheel extends StatelessWidget {
  const SpinWheel({super.key, required this.rotation, this.highlight});

  final double rotation;
  final int? highlight;

  static const segmentColors = [
    Palette.tangerine,
    Palette.mint,
    Palette.bubblegum,
    Palette.lemon,
    Color(0xFF7FB8FF),
  ];

  /// Rotation that puts the centre of [index] under the pointer, after
  /// [turns] full spins.
  static double targetRotation(int index, {int turns = 6}) {
    final seg = 2 * pi / wheelRewards.length;
    return turns * 2 * pi + (2 * pi - (index * seg + seg / 2));
  }

  /// Which reward is under the pointer for a given rotation.
  static int segmentAt(double rotation) {
    final seg = 2 * pi / wheelRewards.length;
    final a = (2 * pi - (rotation % (2 * pi))) % (2 * pi);
    return (a / seg).floor() % wheelRewards.length;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final size = min(c.maxWidth, c.maxHeight);
        return SizedBox.square(
          dimension: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.rotate(
                angle: rotation,
                child: CustomPaint(
                  size: Size.square(size * 0.92),
                  painter: _WheelPainter(highlight),
                ),
              ),
              Container(
                width: size * 0.16,
                height: size * 0.16,
                decoration: BoxDecoration(
                  color: Palette.cream,
                  shape: BoxShape.circle,
                  border: Border.all(color: Palette.ink, width: 4),
                  boxShadow: const [
                    BoxShadow(color: Colors.black38, blurRadius: 8),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  '?',
                  style: TextStyle(
                    fontSize: size * 0.07,
                    fontWeight: FontWeight.w700,
                    color: Palette.ink,
                  ),
                ),
              ),
              Positioned(
                top: 0,
                child: CustomPaint(
                  size: Size(size * 0.11, size * 0.12),
                  painter: _PointerPainter(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WheelPainter extends CustomPainter {
  _WheelPainter(this.highlight);
  final int? highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final seg = 2 * pi / wheelRewards.length;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius + 4,
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );
    for (var i = 0; i < wheelRewards.length; i++) {
      final start = -pi / 2 + i * seg;
      final color = SpinWheel.segmentColors[i % SpinWheel.segmentColors.length];
      canvas.drawArc(rect, start, seg, true, Paint()..color = color);
      if (highlight == i) {
        canvas.drawArc(
          rect,
          start,
          seg,
          true,
          Paint()..color = Colors.white.withValues(alpha: 0.35),
        );
      }
      canvas.drawArc(
        rect,
        start,
        seg,
        true,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = Palette.ink,
      );

      final reward = wheelRewards[i];
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(start + seg / 2 + pi / 2);
      _text(canvas, reward.emoji, radius * 0.16, Offset(0, -radius * 0.72));
      _text(
        canvas,
        reward.label,
        radius * 0.085,
        Offset(0, -radius * 0.47),
        maxWidth: radius * 0.6,
        bold: true,
      );
      canvas.restore();
    }
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = Palette.ink,
    );
  }

  void _text(
    Canvas canvas,
    String text,
    double fontSize,
    Offset at, {
    double? maxWidth,
    bool bold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: Fonts.playful,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
          color: Palette.ink,
          height: 1.05,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth ?? double.infinity);
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _WheelPainter old) => old.highlight != highlight;
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = Palette.cream);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = Palette.ink,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
