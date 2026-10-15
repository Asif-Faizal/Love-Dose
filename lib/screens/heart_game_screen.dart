import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../models/heart_game.dart';
import '../services/feedback_service.dart';
import '../theme/app_theme.dart';
import '../widgets/arcade_button.dart';
import '../widgets/game_scaffold.dart';

class HeartGameScreen extends StatefulWidget {
  const HeartGameScreen({super.key, required this.onComplete, this.random});

  final VoidCallback onComplete;
  final Random? random;

  @override
  State<HeartGameScreen> createState() => _HeartGameScreenState();
}

class _Burst {
  _Burst(this.id, this.position, this.text, this.color);
  final int id;
  final Offset position;
  final String text;
  final Color color;
}

class _HeartGameScreenState extends State<HeartGameScreen>
    with SingleTickerProviderStateMixin {
  late final HeartGameLogic _game = HeartGameLogic(random: widget.random);
  late final Ticker _ticker = createTicker(_onTick);
  Duration _last = Duration.zero;
  final List<_Burst> _bursts = [];
  int _burstId = 0;
  String? _toast;
  int _toastId = 0;
  bool _started = false;

  static const _objectSize = 64.0;

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _start() {
    setState(() {
      _started = true;
      _game.reset();
      _bursts.clear();
      _toast = null;
      _last = Duration.zero;
    });
    feedback.light();
    if (_ticker.isActive) _ticker.stop();
    _ticker.start();
  }

  void _onTick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.1);
    _last = elapsed;
    setState(() => _game.tick(dt));
    if (_game.status == HeartGameStatus.timeUp) {
      _ticker.stop();
      feedback.play(Sfx.wrong);
    }
  }

  void _tap(FallingObject o, Offset at) {
    final outcome = _game.tap(o.id);
    final id = _burstId++;
    if (o.kind == FallingKind.distraction) {
      feedback.play(Sfx.boing);
      feedback.medium();
      _bursts.add(_Burst(id, at, '?!', Palette.tangerine));
      _toast = outcome.message;
      _toastId++;
    } else {
      feedback.play(
        Sfx.pop,
        volume: o.kind == FallingKind.goldenHeart ? 1 : 0.6,
      );
      feedback.light();
      _bursts.add(
        _Burst(
          id,
          at,
          '+${outcome.points}',
          o.kind == FallingKind.goldenHeart ? Palette.lemon : Palette.mint,
        ),
      );
      if (outcome.message != null) {
        _toast = outcome.message;
        _toastId++;
      }
    }
    setState(() {});
    if (_game.status == HeartGameStatus.won) {
      _ticker.stop();
      feedback.play(Sfx.chime);
      feedback.heavy();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      level: 'LEVEL 1 / 4',
      title: 'Catch the Hearts',
      colors: const [Color(0xFFFF6FA8), Palette.grape],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Hud(game: _game),
          const SizedBox(height: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Palette.ink.withValues(alpha: 0.35),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: LayoutBuilder(builder: _buildField),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField(BuildContext context, BoxConstraints c) {
    final w = c.maxWidth;
    final h = c.maxHeight;
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        if (_started)
          for (final o in _game.objects)
            Positioned(
              key: ValueKey('obj-${o.id}'),
              left:
                  o.x * w -
                  _objectSize / 2 +
                  sin(_game.elapsedSeconds * 2 + o.wobble) * 10,
              top: o.y * h - _objectSize / 2,
              width: _objectSize,
              height: _objectSize,
              child: _FallingTarget(
                object: o,
                onTap: (local) => _tap(o, Offset(o.x * w, o.y * h)),
              ),
            ),
        for (final b in _bursts)
          _BurstLabel(
            key: ValueKey('burst-${b.id}'),
            burst: b,
            onDone: () => setState(() => _bursts.remove(b)),
          ),
        if (_toast != null && !_game.isOver)
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: _Toast(
              key: ValueKey('toast-$_toastId'),
              text: _toast!,
              onDone: () => setState(() => _toast = null),
            ),
          ),
        if (!_started) _Intro(game: _game, onStart: _start),
        if (_game.status == HeartGameStatus.timeUp)
          _Overlay(
            child: _TimeUp(score: _game.score, onRetry: _start),
          ),
        if (_game.status == HeartGameStatus.won)
          _Overlay(
            child: CompletionPanel(
              emoji: '🏆',
              message: 'Okay, okay. You can tap a screen. Impressive. 😭',
              stats:
                  'Hearts caught: ${_game.score}/${_game.targetScore} • '
                  '${_game.remainingSeconds.ceil()}s to spare',
              buttonLabel: 'NEXT LEVEL',
              onContinue: widget.onComplete,
            ),
          ),
      ],
    );
  }
}

class _Hud extends StatelessWidget {
  const _Hud({required this.game});
  final HeartGameLogic game;

  @override
  Widget build(BuildContext context) {
    final seconds = game.remainingSeconds.ceil();
    final low = seconds <= 5 && !game.isOver;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'HEARTS ${game.score} / ${game.targetScore}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: game.progress),
                  duration: const Duration(milliseconds: 250),
                  builder: (context, v, _) => LinearProgressIndicator(
                    value: v,
                    minHeight: 12,
                    color: Palette.lemon,
                    backgroundColor: Palette.ink.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: low ? Palette.tangerine : Palette.ink.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            '⏱ ${seconds}s',
            semanticsLabel: '$seconds seconds left',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
        ),
      ],
    );
  }
}

class _FallingTarget extends StatelessWidget {
  const _FallingTarget({required this.object, required this.onTap});
  final FallingObject object;
  final ValueChanged<Offset> onTap;

  @override
  Widget build(BuildContext context) {
    final golden = object.kind == FallingKind.goldenHeart;
    return Semantics(
      button: true,
      label: object.kind == FallingKind.distraction ? 'Distraction' : 'Heart',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) => onTap(d.localPosition),
        child: Center(
          child: DecoratedBox(
            decoration: golden
                ? BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Palette.lemon.withValues(alpha: 0.7),
                        blurRadius: 18,
                      ),
                    ],
                  )
                : const BoxDecoration(),
            child: Text(
              object.emoji,
              style: TextStyle(fontSize: golden ? 46 : 42),
            ),
          ),
        ),
      ),
    );
  }
}

class _BurstLabel extends StatelessWidget {
  const _BurstLabel({super.key, required this.burst, required this.onDone});
  final _Burst burst;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: burst.position.dx - 40,
      top: burst.position.dy - 30,
      width: 80,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          onEnd: onDone,
          builder: (context, t, _) => Transform.translate(
            offset: Offset(0, -40 * t),
            child: Transform.scale(
              scale: 0.6 + 0.8 * Curves.elasticOut.transform(min(1, t * 1.6)),
              child: Opacity(
                opacity: 1 - t,
                child: Text(
                  burst.text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: burst.color,
                    shadows: const [
                      Shadow(color: Colors.black54, offset: Offset(0, 2)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Toast extends StatefulWidget {
  const _Toast({super.key, required this.text, required this.onDone});
  final String text;
  final VoidCallback onDone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1800), widget.onDone);
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 250),
        builder: (context, t, child) => Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - t)),
            child: child,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Palette.cream,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            widget.text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Palette.ink,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.game, required this.onStart});
  final HeartGameLogic game;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return _Overlay(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('💖', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 12),
          Text(
            'Tap ${game.targetScore} falling hearts in '
            '${game.duration.inSeconds} seconds.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Golden hearts are worth 3. Everything else is… just weird.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Palette.cream.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 24),
          ArcadeButton(label: 'GO!', onPressed: onStart),
        ],
      ),
    );
  }
}

class _TimeUp extends StatelessWidget {
  const _TimeUp({required this.score, required this.onRetry});
  final int score;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('⏰', style: TextStyle(fontSize: 60)),
        const SizedBox(height: 12),
        Text(
          'Time\'s up! $score hearts. So close.\n'
          'The hearts were clearly cheating. Again?',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, height: 1.35),
        ),
        const SizedBox(height: 24),
        ArcadeButton(
          label: 'TRY AGAIN',
          icon: Icons.refresh_rounded,
          onPressed: onRetry,
        ),
      ],
    );
  }
}

class _Overlay extends StatelessWidget {
  const _Overlay({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: Palette.ink.withValues(alpha: 0.55),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: child,
          ),
        ),
      ),
    );
  }
}
