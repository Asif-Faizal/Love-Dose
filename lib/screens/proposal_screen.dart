import 'package:flutter/material.dart';

import '../config/proposal_config.dart';
import '../services/feedback_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_heart.dart';
import '../widgets/finale_background.dart';
import '../widgets/story_lines.dart';

class ProposalScreen extends StatefulWidget {
  const ProposalScreen({
    super.key,
    required this.config,
    required this.onYes,
    required this.onNeedMoment,
    this.skipIntro = false,
  });

  final ProposalConfig config;
  final VoidCallback onYes;
  final VoidCallback onNeedMoment;

  /// True when returning from "I need a moment": go straight to the question.
  final bool skipIntro;

  static const beats = [
    StoryBeat(
      'Out of all the things I\'ve seen…',
      hold: Duration(milliseconds: 3400),
    ),
    StoryBeat(
      'Ansu You\'re the one and only precious person I can think of.',
      hold: Duration(milliseconds: 3800),
    ),
    StoryBeat.pause(Duration(milliseconds: 2200)),
    StoryBeat('So, I have one very important question…'),
  ];

  @override
  State<ProposalScreen> createState() => _ProposalScreenState();
}

class _ProposalScreenState extends State<ProposalScreen> {
  late bool _asked = widget.skipIntro;

  void _ask() {
    feedback.medium();
    setState(() => _asked = true);
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    final accent = config.accentColor ?? Palette.rose;
    final size = MediaQuery.sizeOf(context);
    final heartSize = (size.shortestSide * 0.32).clamp(96.0, 170.0);

    return Scaffold(
      backgroundColor: Palette.night,
      body: FinaleBackground(
        accent: accent,
        secondary: config.secondaryAccentColor ?? Palette.gold,
        glow: _asked ? 0.3 : 0.2,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 560,
                  minHeight: size.height * 0.6,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    DelayedReveal(
                      duration: context.motion(
                        const Duration(milliseconds: 2400),
                      ),
                      offset: 0,
                      child: AnimatedHeart(
                        size: heartSize,
                        color: accent,
                        glowColor: config.secondaryAccentColor ?? Palette.gold,
                      ),
                    ),
                    const SizedBox(height: 40),
                    AnimatedSwitcher(
                      duration: context.motion(
                        const Duration(milliseconds: 1600),
                      ),
                      switchInCurve: Curves.easeOutCubic,
                      transitionBuilder: (child, a) => FadeTransition(
                        opacity: a,
                        child: ScaleTransition(
                          scale: Tween(begin: 0.94, end: 1.0).animate(a),
                          child: child,
                        ),
                      ),
                      child: _asked
                          ? _Question(
                              key: const ValueKey('question'),
                              config: config,
                              accent: accent,
                              quick: widget.skipIntro,
                              onYes: widget.onYes,
                              onNeedMoment: widget.onNeedMoment,
                            )
                          : SizedBox(
                              key: const ValueKey('intro'),
                              height: 200,
                              child: Center(
                                child: StoryLines(
                                  startDelay: const Duration(
                                    milliseconds: 2200,
                                  ),
                                  beats: ProposalScreen.beats,
                                  onFinished: _ask,
                                ),
                              ),
                            ),
                    ),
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

class _Question extends StatelessWidget {
  const _Question({
    super.key,
    required this.config,
    required this.accent,
    required this.quick,
    required this.onYes,
    required this.onNeedMoment,
  });

  final ProposalConfig config;
  final Color accent;
  final bool quick;
  final VoidCallback onYes;
  final VoidCallback onNeedMoment;

  @override
  Widget build(BuildContext context) {
    final buttonsDelay = Duration(milliseconds: quick ? 500 : 2600);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          config.personalizedQuestion,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: Fonts.elegant,
            fontSize: (MediaQuery.sizeOf(context).width * 0.095).clamp(
              30.0,
              50.0,
            ),
            height: 1.25,
            fontWeight: FontWeight.w600,
            color: Palette.pearl,
            shadows: [
              Shadow(color: accent.withValues(alpha: 0.6), blurRadius: 24),
            ],
          ),
        ),
        const SizedBox(height: 44),
        DelayedReveal(
          delay: buttonsDelay,
          child: Column(
            children: [
              ElegantButton(
                label: config.yesButtonLabel,
                accent: accent,
                onPressed: onYes,
              ),
              const SizedBox(height: 14),
              ElegantButton(
                label: config.momentButtonLabel,
                filled: false,
                onPressed: onNeedMoment,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
