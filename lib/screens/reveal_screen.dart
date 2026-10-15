import 'package:flutter/material.dart';

import '../config/proposal_config.dart';
import '../services/feedback_service.dart';
import '../theme/app_theme.dart';
import '../widgets/finale_background.dart';
import '../widgets/story_lines.dart';

/// The plot twist: the colour drains out, the noise stops, and the tone
/// changes. Waits for a tap before moving on.
class RevealScreen extends StatefulWidget {
  const RevealScreen({
    super.key,
    required this.config,
    required this.onContinue,
  });

  final ProposalConfig config;
  final VoidCallback onContinue;

  static List<StoryBeat> beatsFor(ProposalConfig config) => [
    const StoryBeat('Okay… jokes aside.', hold: Duration(milliseconds: 3200)),
    const StoryBeat(
      'I\'ve been planning this for a while.',
      hold: Duration(milliseconds: 3400),
    ),
    const StoryBeat(
      'I could have just sent you a message.',
      hold: Duration(milliseconds: 3400),
    ),
    const StoryBeat(
      'But apparently, I decided to build an entire application instead.',
      hold: Duration(milliseconds: 4200),
    ),
    const StoryBeat.pause(Duration(milliseconds: 2400)),
    for (final memory in config.sharedMemories)
      if (memory.trim().isNotEmpty)
        StoryBeat(memory.trim(), hold: const Duration(milliseconds: 3800)),
    const StoryBeat('Because there\'s something I\'ve wanted to tell you.'),
  ];

  @override
  State<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends State<RevealScreen> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    feedback.startMusic(widget.config.revealMusicAsset);
  }

  void _tap() {
    if (!_ready) return;
    feedback.light();
    widget.onContinue();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.config.accentColor ?? Palette.rose;
    return Scaffold(
      backgroundColor: Palette.night,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        child: FinaleBackground(
          accent: accent,
          secondary: widget.config.secondaryAccentColor ?? Palette.gold,
          glow: 0.12,
          particles: 24,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: StoryLines(
                      startDelay: const Duration(milliseconds: 1800),
                      beats: RevealScreen.beatsFor(widget.config),
                      onFinished: () => setState(() => _ready = true),
                    ),
                  ),
                  const Spacer(flex: 2),
                  SizedBox(height: 24, child: _ready ? const _TapHint() : null),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TapHint extends StatefulWidget {
  const _TapHint();

  @override
  State<_TapHint> createState() => _TapHintState();
}

class _TapHintState extends State<_TapHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _c.value = 1;
    } else if (!_c.isAnimating) {
      _c.forward().then((_) {
        if (mounted) _c.repeat(reverse: true, min: 0.45);
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _c,
      child: Text(
        'tap anywhere',
        semanticsLabel: 'Tap anywhere to continue',
        style: TextStyle(
          fontFamily: Fonts.elegant,
          fontStyle: FontStyle.italic,
          letterSpacing: 2,
          fontSize: 16,
          color: Palette.pearl.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}
