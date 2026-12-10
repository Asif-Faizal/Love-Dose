import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/arcade_button.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/playful_background.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onStart});
  final VoidCallback onStart;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _bob.stop();
    } else if (!_bob.isAnimating) {
      _bob.repeat();
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PlayfulBackground(
        colors: const [Palette.grape, Palette.sky, Palette.ink],
        shapeCount: 18,
        child: SafeArea(
          child: Stack(
            children: [
              const Positioned(top: 4, right: 4, child: MuteButton()),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 24,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedBuilder(
                          animation: _bob,
                          builder: (context, child) {
                            final t = _bob.value * 2 * pi;
                            return Transform.translate(
                              offset: Offset(0, sin(t) * 8),
                              child: Transform.rotate(
                                angle: sin(t + 1) * 0.08,
                                child: child,
                              ),
                            );
                          },
                          child: const _Joystick(),
                        ),
                        const SizedBox(height: 28),
                        const Text(
                          'TOP SECRET • LEVEL 0',
                          style: TextStyle(
                            color: Palette.mint,
                            letterSpacing: 3,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Mission Cupid 🎮',
                            style: TextStyle(
                              fontSize: 46,
                              fontWeight: FontWeight.w700,
                              color: Palette.lemon,
                              shadows: [
                                Shadow(
                                  color: Palette.bubblegum,
                                  offset: Offset(3, 4),
                                ),
                                Shadow(
                                  color: Colors.black38,
                                  offset: Offset(0, 8),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Oru Cheriye Game for Anshoo, '
                          'To test your knowledge and skills '
                          'And to make you say YES to me 🤗',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            height: 1.4,
                            color: Palette.cream,
                          ),
                        ),
                        const SizedBox(height: 40),
                        ArcadeButton(
                          label: 'START MISSION',
                          icon: Icons.play_arrow_rounded,
                          onPressed: widget.onStart,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '4 levels • no pressure • probably no bugs',
                          style: TextStyle(
                            color: Palette.cream.withValues(alpha: 0.6),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Joystick extends StatelessWidget {
  const _Joystick();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Palette.ink.withValues(alpha: 0.5),
        border: Border.all(color: Palette.lemon, width: 4),
        boxShadow: [
          BoxShadow(
            color: Palette.lemon.withValues(alpha: 0.35),
            blurRadius: 30,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: const Text('🕹️', style: TextStyle(fontSize: 60)),
    );
  }
}
