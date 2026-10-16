import 'dart:math';

import 'package:flutter/material.dart';

import '../models/quiz.dart';
import '../services/feedback_service.dart';
import '../theme/app_theme.dart';
import '../widgets/arcade_button.dart';
import '../widgets/game_scaffold.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.onComplete,
    this.questions = unfairQuiz,
  });

  final VoidCallback onComplete;
  final List<QuizQuestion> questions;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int? _picked;
  bool _finished = false;

  QuizQuestion get _q => widget.questions[_index];

  void _pick(int i) {
    if (_picked != null) return;
    feedback.play(Sfx.chime, volume: 0.45);
    feedback.medium();
    setState(() => _picked = i);
    Future.delayed(context.motion(const Duration(milliseconds: 600)), () {
      if (mounted) _showReaction(i);
    });
  }

  Future<void> _showReaction(int i) async {
    final isLast = _index + 1 == widget.questions.length;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Palette.ink.withValues(alpha: 0.55),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Reaction(text: _q.reactions[i]),
            const SizedBox(height: 16),
            ArcadeButton(
              label: isLast ? 'SEE RESULTS' : 'NEXT QUESTION',
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
    );
    if (mounted) _next();
  }

  void _next() {
    setState(() {
      if (_index + 1 >= widget.questions.length) {
        _finished = true;
        feedback.play(Sfx.celebrate, volume: 0.4);
      } else {
        _index++;
        _picked = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      level: 'LEVEL 3 / 4',
      title: 'The Completely Unfair Quiz',
      colors: const [Palette.tangerine, Color(0xFFE0457B), Palette.grape],
      child: AnimatedSwitcher(
        duration: context.motion(const Duration(milliseconds: 450)),
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: ScaleTransition(
            scale: Tween(begin: 0.92, end: 1.0).animate(a),
            child: child,
          ),
        ),
        child: _finished ? _end() : _question(),
      ),
    );
  }

  Widget _end() {
    return Center(
      key: const ValueKey('quiz-end'),
      child: SingleChildScrollView(
        child: CompletionPanel(
          emoji: '🎓',
          message:
              'Congratulations. You have successfully wasted your time '
              'with a software engineer.',
          stats:
              'Score: ${widget.questions.length}/${widget.questions.length}'
              ' (it was impossible to get one wrong)',
          buttonLabel: 'CONTINUE',
          onContinue: widget.onComplete,
        ),
      ),
    );
  }

  Widget _question() {
    final q = _q;
    return SingleChildScrollView(
      key: ValueKey('q-$_index'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'QUESTION ${_index + 1} OF ${widget.questions.length}',
            textAlign: TextAlign.center,
            style: TextStyle(
              letterSpacing: 2,
              color: Palette.cream.withValues(alpha: 0.75),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          _Wobble(
            key: ValueKey('emoji-$_index-$_picked'),
            active: _picked != null,
            child: Text(
              q.emoji,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 56),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            q.question,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < q.answers.length; i++) ...[
            _AnswerTile(
              letter: String.fromCharCode(65 + i),
              text: q.answers[i],
              state: _picked == null
                  ? _AnswerState.idle
                  : (_picked == i
                        ? _AnswerState.picked
                        : _AnswerState.alsoRight),
              onTap: () => _pick(i),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

enum _AnswerState { idle, picked, alsoRight }

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    required this.letter,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String letter;
  final String text;
  final _AnswerState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final picked = state == _AnswerState.picked;
    final bg = switch (state) {
      _AnswerState.idle => Palette.cream,
      _AnswerState.picked => Palette.mint,
      _AnswerState.alsoRight => const Color(0xFFC8F7E8),
    };
    return AnimatedScale(
      scale: picked ? 1.04 : 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.elasticOut,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: state == _AnswerState.idle ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: Palette.ink,
                    child: Text(
                      letter,
                      style: const TextStyle(
                        color: Palette.lemon,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      text,
                      style: const TextStyle(
                        color: Palette.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (state != _AnswerState.idle)
                    const Text('✅', style: TextStyle(fontSize: 20)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Reaction extends StatelessWidget {
  const _Reaction({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: context.motion(const Duration(milliseconds: 700)),
      curve: Curves.elasticOut,
      builder: (context, t, child) =>
          Transform.scale(scale: 0.5 + 0.5 * t, child: child),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Palette.ink.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Palette.lemon, width: 2),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w600,
            color: Palette.lemon,
          ),
        ),
      ),
    );
  }
}

/// Exaggerated wobble played once when an answer is chosen.
class _Wobble extends StatelessWidget {
  const _Wobble({super.key, required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!active) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: context.motion(const Duration(milliseconds: 900)),
      builder: (context, t, child) {
        final decay = 1 - t;
        return Transform.rotate(
          angle: sin(t * pi * 6) * 0.35 * decay,
          child: Transform.scale(
            scale: 1 + 0.5 * decay * sin(t * pi),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
