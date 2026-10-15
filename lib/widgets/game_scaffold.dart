import 'package:flutter/material.dart';

import '../services/feedback_service.dart';
import '../theme/app_theme.dart';
import 'arcade_button.dart';
import 'playful_background.dart';

/// Shared frame for the playful levels: background, level chip and title,
/// safe areas and a width cap so it looks right on small and large screens.
class GameScaffold extends StatelessWidget {
  const GameScaffold({
    super.key,
    required this.level,
    required this.title,
    required this.child,
    this.colors = const [Palette.grape, Palette.sky],
    this.trailing,
  });

  final String level;
  final String title;
  final Widget child;
  final List<Color> colors;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PlayfulBackground(
        colors: colors,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        _Chip(level),
                        const Spacer(),
                        ?trailing,
                        const MuteButton(),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: Palette.cream,
                        shadows: [
                          Shadow(color: Colors.black26, offset: Offset(0, 3)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(child: child),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Palette.ink.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Palette.lemon.withValues(alpha: 0.6)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Palette.lemon,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
          fontSize: 14,
        ),
      ),
    );
  }
}

class MuteButton extends StatefulWidget {
  const MuteButton({super.key, this.color = Palette.cream});
  final Color color;

  @override
  State<MuteButton> createState() => _MuteButtonState();
}

class _MuteButtonState extends State<MuteButton> {
  @override
  Widget build(BuildContext context) {
    final muted = feedback.muted;
    return IconButton(
      tooltip: muted ? 'Unmute' : 'Mute',
      color: widget.color.withValues(alpha: 0.8),
      onPressed: () => setState(() {
        feedback.muted = !muted;
        if (feedback.muted) feedback.stopMusic();
      }),
      icon: Icon(muted ? Icons.volume_off_rounded : Icons.volume_up_rounded),
    );
  }
}

/// Pop-in card shown when a level is cleared.
class CompletionPanel extends StatelessWidget {
  const CompletionPanel({
    super.key,
    required this.emoji,
    required this.message,
    required this.buttonLabel,
    required this.onContinue,
    this.stats,
  });

  final String emoji;
  final String message;
  final String buttonLabel;
  final VoidCallback onContinue;
  final String? stats;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: context.motion(const Duration(milliseconds: 650)),
      curve: Curves.elasticOut,
      builder: (context, t, child) => Transform.scale(
        scale: 0.6 + 0.4 * t,
        child: Opacity(opacity: t.clamp(0, 1), child: child),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        decoration: BoxDecoration(
          color: Palette.cream,
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 30,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                height: 1.3,
                fontWeight: FontWeight.w600,
                color: Palette.ink,
              ),
            ),
            if (stats != null) ...[
              const SizedBox(height: 10),
              Text(
                stats!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Palette.ink.withValues(alpha: 0.65),
                ),
              ),
            ],
            const SizedBox(height: 22),
            ArcadeButton(
              label: buttonLabel,
              onPressed: onContinue,
              color: Palette.bubblegum,
              textColor: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
