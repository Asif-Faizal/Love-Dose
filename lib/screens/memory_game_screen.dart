import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../models/memory_game.dart';
import '../services/feedback_service.dart';
import '../theme/app_theme.dart';
import '../widgets/game_scaffold.dart';

class MemoryGameScreen extends StatefulWidget {
  const MemoryGameScreen({super.key, required this.onComplete, this.random});

  final VoidCallback onComplete;
  final Random? random;

  @override
  State<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<MemoryGameScreen> {
  late final MemoryGameLogic _game = MemoryGameLogic(random: widget.random);
  Timer? _hideTimer;
  Timer? _doneTimer;
  String _status = 'Find all 6 pairs. Go!';
  bool _showDone = false;

  static const _matchLines = [
    'Nice! A pair.',
    'Ooh, sharp.',
    'Okay, show-off.',
    'You\'re scaring me a bit.',
    'Suspiciously good.',
  ];
  static const _missLines = [
    'Nope. 🙈',
    'Not quite.',
    'So close. Kind of.',
    'The cards are judging you. Softly.',
  ];

  @override
  void dispose() {
    _hideTimer?.cancel();
    _doneTimer?.cancel();
    super.dispose();
  }

  void _flip(int i) {
    final result = _game.flip(i);
    if (result == FlipResult.ignored) return;
    feedback.play(Sfx.flip, volume: 0.5);
    feedback.tap();
    setState(() {
      switch (result) {
        case FlipResult.match:
          _status =
              '${_matchLines[(_game.matchedPairs - 1) % _matchLines.length]} '
              '${_game.cards[i].emoji}';
          feedback.play(Sfx.pop);
          feedback.light();
        case FlipResult.mismatch:
          _status = _missLines[_game.moves % _missLines.length];
          _hideTimer = Timer(const Duration(milliseconds: 850), () {
            if (!mounted) return;
            setState(_game.hideMismatched);
          });
        case FlipResult.completed:
          _status = 'All pairs found!';
          feedback.play(Sfx.chime);
          feedback.heavy();
          _doneTimer = Timer(const Duration(milliseconds: 700), () {
            if (mounted) setState(() => _showDone = true);
          });
        case FlipResult.firstCard:
        case FlipResult.ignored:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      level: 'LEVEL 2 / 4',
      title: 'Memory Challenge',
      colors: const [Palette.mint, Color(0xFF2E7DD1), Palette.sky],
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: _Stat(label: 'MOVES', value: '${_game.moves}'),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: _Stat(
                      label: 'PAIRS',
                      value: '${_game.matchedPairs} / ${_game.totalPairs}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  _status,
                  key: ValueKey(_status),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(child: LayoutBuilder(builder: _grid)),
            ],
          ),
          if (_showDone)
            Positioned.fill(
              child: ColoredBox(
                color: Palette.ink.withValues(alpha: 0.5),
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(8),
                    child: CompletionPanel(
                      emoji: '🧠',
                      message:
                          'Your memory is actually pretty good. This '
                          'information will be useful later. 👀',
                      stats: 'Finished in ${_game.moves} moves',
                      buttonLabel: 'NEXT LEVEL',
                      onContinue: widget.onComplete,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _grid(BuildContext context, BoxConstraints c) {
    const columns = 3;
    const rows = 4;
    const gap = 10.0;
    final cardW = (c.maxWidth - gap * (columns - 1)) / columns;
    final cardH = (c.maxHeight - gap * (rows - 1)) / rows;
    final size = min(cardW, cardH / 1.15);
    return Center(
      child: SizedBox(
        width: size * columns + gap * (columns - 1),
        child: Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < _game.cards.length; i++)
              SizedBox(
                width: size,
                height: size * 1.15,
                child: _FlipCard(
                  key: ValueKey('card-$i'),
                  index: i,
                  card: _game.cards[i],
                  onTap: () => _flip(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Palette.ink.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '$label  ',
                style: TextStyle(color: Palette.cream.withValues(alpha: 0.7)),
              ),
              TextSpan(
                text: value,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          style: const TextStyle(fontSize: 16, letterSpacing: 1),
        ),
      ),
    );
  }
}

class _FlipCard extends StatelessWidget {
  const _FlipCard({
    super.key,
    required this.index,
    required this.card,
    required this.onTap,
  });

  final int index;
  final MemoryCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final up = card.faceUp || card.matched;
    return Semantics(
      button: true,
      label: up
          ? 'Card ${index + 1}: ${card.emoji}'
          : 'Card ${index + 1}, hidden',
      child: GestureDetector(
        onTap: onTap,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: up ? 1 : 0),
          duration: context.motion(const Duration(milliseconds: 380)),
          curve: Curves.easeInOutBack,
          builder: (context, t, _) {
            final angle = t * pi;
            final showFront = angle > pi / 2;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0015)
                ..rotateY(angle),
              child: showFront
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(pi),
                      child: _face(front: true),
                    )
                  : _face(front: false),
            );
          },
        ),
      ),
    );
  }

  Widget _face({required bool front}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: front
            ? (card.matched ? const Color(0xFFE6FFF6) : Palette.cream)
            : Palette.grape,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: front && card.matched ? Palette.mint : Colors.white54,
          width: front && card.matched ? 4 : 2,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      alignment: Alignment.center,
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            front ? card.emoji : '?',
            style: TextStyle(
              fontSize: 44,
              fontWeight: FontWeight.w700,
              color: front ? Palette.ink : Palette.lemon,
            ),
          ),
        ),
      ),
    );
  }
}
