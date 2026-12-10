import 'dart:async';

import 'package:flutter/material.dart';

import '../models/mission_stage.dart';
import '../services/feedback_service.dart';
import '../theme/app_theme.dart';
import '../widgets/arcade_button.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/spin_wheel.dart';

enum RewardPhase { ready, spinning, landed, loading, suspicious }

class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key, required this.onOpen});
  final VoidCallback onOpen;

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen>
    with TickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  );
  late final AnimationController _load = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );
  late final Animation<double> _rotation;
  final List<Timer> _timers = [];
  RewardPhase _phase = RewardPhase.ready;
  int _lastSegment = 0;

  @override
  void initState() {
    super.initState();
    _rotation = Tween(
      begin: 0.0,
      end: SpinWheel.targetRotation(mysteryRewardIndex),
    ).animate(CurvedAnimation(parent: _spin, curve: Curves.easeOutQuart));
    _rotation.addListener(_onSpinTick);
    _spin.addStatusListener((s) {
      if (s == AnimationStatus.completed) _landed();
    });
    _load.addStatusListener((s) {
      if (s == AnimationStatus.completed) _suspicious();
    });
  }

  void _onSpinTick() {
    final seg = SpinWheel.segmentAt(_rotation.value);
    if (seg != _lastSegment) {
      _lastSegment = seg;
      feedback.play(Sfx.tick, volume: 0.4);
      feedback.tap();
    }
  }

  void _start() {
    feedback.medium();
    setState(() => _phase = RewardPhase.spinning);
    _spin.forward(from: 0);
  }

  void _landed() {
    feedback.play(Sfx.chime);
    feedback.heavy();
    setState(() => _phase = RewardPhase.landed);
    _timers.add(
      Timer(const Duration(milliseconds: 1800), () {
        if (!mounted) return;
        setState(() => _phase = RewardPhase.loading);
        _load.forward(from: 0);
      }),
    );
  }

  void _suspicious() {
    feedback.medium();
    setState(() => _phase = RewardPhase.suspicious);
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _spin.dispose();
    _load.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mysterious =
        _phase == RewardPhase.loading || _phase == RewardPhase.suspicious;
    return GameScaffold(
      level: 'BONUS ROUND',
      title: mysterious ? 'Your Reward…' : 'Spin for a Reward!',
      colors: mysterious
          ? const [Palette.dusk2, Palette.dusk, Palette.night]
          : const [Palette.lemon, Palette.tangerine, Palette.grape],
      child: LayoutBuilder(
        builder: (context, c) {
          final wheelSize = (c.maxHeight * 0.58).clamp(160.0, c.maxWidth);
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 800),
                    opacity: mysterious ? 0.35 : 1,
                    child: SizedBox.square(
                      dimension: wheelSize,
                      child: AnimatedBuilder(
                        animation: _rotation,
                        builder: (context, _) => SpinWheel(
                          rotation: _rotation.value,
                          highlight:
                              _phase == RewardPhase.ready ||
                                  _phase == RewardPhase.spinning
                              ? null
                              : mysteryRewardIndex,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  AnimatedSwitcher(
                    duration: context.motion(const Duration(milliseconds: 500)),
                    child: _bottom(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _bottom() {
    switch (_phase) {
      case RewardPhase.ready:
        return Column(
          key: const ValueKey('ready'),
          children: [
            const Text(
              'Enthenkilm kittumenn predeekshikka lle??. Anshootty..',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            ArcadeButton(label: 'SPIN!', onPressed: _start),
            const SizedBox(height: 8),
            Text(
              'All prizes are fictional and does not represent any real life gift.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Palette.cream.withValues(alpha: 0.7),
              ),
            ),
          ],
        );
      case RewardPhase.spinning:
        return const Text(
          'Spinning… 🤞',
          key: ValueKey('spinning'),
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        );
      case RewardPhase.landed:
        return TweenAnimationBuilder<double>(
          key: const ValueKey('landed'),
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
          builder: (context, t, child) =>
              Transform.scale(scale: 0.4 + 0.6 * t, child: child),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            decoration: BoxDecoration(
              color: Palette.lemon,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Palette.ink, width: 3),
            ),
            child: const Text(
              'MYSTERY REWARD 🎁',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: Palette.ink,
              ),
            ),
          ),
        );
      case RewardPhase.loading:
        return Column(
          key: const ValueKey('loading'),
          children: [
            const Text(
              'Wait… why is this taking so long to load?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 18),
            AnimatedBuilder(
              animation: _load,
              builder: (context, _) {
                // Races to 90%, then crawls. Classic.
                final t = _load.value;
                final v = t < 0.4
                    ? t / 0.4 * 0.9
                    : 0.9 + (t - 0.4) / 0.6 * 0.09;
                return Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: v,
                        minHeight: 14,
                        color: Palette.rose,
                        backgroundColor: Colors.white12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(v * 100).floor()}%',
                      style: TextStyle(
                        color: Palette.cream.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        );
      case RewardPhase.suspicious:
        return Column(
          key: const ValueKey('suspicious'),
          children: [
            const Text('🕵️', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            const Text(
              'Something is wrong. The developer is acting suspicious.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 22),
            ArcadeButton(
              label: 'OPEN YOUR REWARD',
              icon: Icons.card_giftcard_rounded,
              color: Palette.rose,
              onPressed: widget.onOpen,
            ),
          ],
        );
    }
  }
}
