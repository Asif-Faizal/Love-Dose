import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'floating_particles.dart';

/// Dark, elegant backdrop for the finale: deep gradient, a soft warm glow
/// and slow particles.
class FinaleBackground extends StatelessWidget {
  const FinaleBackground({
    super.key,
    required this.child,
    this.accent = Palette.rose,
    this.secondary = Palette.gold,
    this.glow = 0.22,
    this.particles = 36,
  });

  final Widget child;
  final Color accent;
  final Color secondary;
  final double glow;
  final int particles;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Palette.night, Palette.night2, Palette.night],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: glow),
            duration: context.motion(const Duration(seconds: 3)),
            curve: Curves.easeInOut,
            builder: (context, g, _) => DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.25),
                  radius: 0.9,
                  colors: [
                    accent.withValues(alpha: g),
                    secondary.withValues(alpha: g * 0.25),
                    Colors.transparent,
                  ],
                  stops: const [0, 0.45, 1],
                ),
              ),
            ),
          ),
          FloatingParticles(
            count: particles,
            color: Color.lerp(accent, Colors.white, 0.4)!,
            secondaryColor: secondary,
          ),
          child,
        ],
      ),
    );
  }
}

/// Understated pill button for the finale.
class ElegantButton extends StatelessWidget {
  const ElegantButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = true,
    this.accent = Palette.rose,
  });

  final String label;
  final VoidCallback onPressed;
  final bool filled;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(40),
    );
    final style = TextStyle(
      fontFamily: Fonts.elegant,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.5,
      color: filled ? Palette.night : Palette.pearl,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: 260,
        maxWidth: 380,
        minHeight: 56,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          gradient: filled
              ? LinearGradient(
                  colors: [Color.lerp(accent, Colors.white, 0.25)!, accent],
                )
              : null,
          border: filled
              ? null
              : Border.all(
                  color: Palette.pearl.withValues(alpha: 0.55),
                  width: 1.2,
                ),
          boxShadow: filled
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.45),
                    blurRadius: 24,
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              child: Text(label, textAlign: TextAlign.center, style: style),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fades and lifts [child] in after [delay].
class DelayedReveal extends StatefulWidget {
  const DelayedReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 1200),
    this.offset = 18,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offset;

  @override
  State<DelayedReveal> createState() => _DelayedRevealState();
}

class _DelayedRevealState extends State<DelayedReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOutCubic,
  );

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, _c.forward);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _a,
      builder: (context, child) => IgnorePointer(
        ignoring: _a.value < 0.6,
        child: Opacity(
          opacity: _a.value,
          child: Transform.translate(
            offset: Offset(0, widget.offset * (1 - _a.value)),
            child: child,
          ),
        ),
      ),
      child: widget.child,
    );
  }
}
