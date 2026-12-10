import 'dart:math';

import 'package:flutter/material.dart';

import '../config/proposal_config.dart';
import '../services/feedback_service.dart';
import '../theme/app_theme.dart';
import '../widgets/confetti.dart';
import '../widgets/finale_background.dart';

class SuccessScreen extends StatefulWidget {
  const SuccessScreen({
    super.key,
    required this.config,
    required this.onReplay,
  });

  final ProposalConfig config;
  final VoidCallback onReplay;

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen> {
  @override
  void initState() {
    super.initState();
    feedback.play(Sfx.celebrate, volume: 0.8);
    feedback.heavy();
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    final accent = config.accentColor ?? Palette.rose;
    final secondary = config.secondaryAccentColor ?? Palette.gold;
    final myName = config.myName?.trim();
    final width = MediaQuery.sizeOf(context).width;

    Widget step(int i, Widget child) => DelayedReveal(
      delay: Duration(milliseconds: 500 + i * 900),
      child: child,
    );

    return Scaffold(
      backgroundColor: Palette.night,
      body: FinaleBackground(
        accent: accent,
        secondary: secondary,
        glow: 0.34,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 32,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        step(
                          0,
                          Text(
                            config.successTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: Fonts.playful,
                              fontWeight: FontWeight.w700,
                              fontSize: (width * 0.09).clamp(28.0, 46.0),
                              height: 1.2,
                              color: Palette.pearl,
                              shadows: [
                                Shadow(
                                  color: accent.withValues(alpha: 0.7),
                                  blurRadius: 24,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        step(
                          1,
                          Text(
                            'Mission Cupid: SUCCESS.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: Fonts.elegant,
                              fontSize: 24,
                              letterSpacing: 1.5,
                              color: secondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 26),
                        step(2, _Achievement(text: config.achievementText)),
                        if (config.photos.isNotEmpty) ...[
                          const SizedBox(height: 28),
                          step(3, _Polaroids(photos: config.photos)),
                        ],
                        const SizedBox(height: 28),
                        step(
                          4,
                          Text(
                            config.personalMessage,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: Fonts.elegant,
                              fontSize: 21,
                              height: 1.55,
                              color: Palette.pearl,
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
                        step(
                          5,
                          Column(
                            children: [
                              Text(
                                'Made with ❤️, pinne kore nerm irn code cheyth, '
                                'for my better half Anshootty.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  height: 1.4,
                                  color: Palette.pearl.withValues(alpha: 0.7),
                                ),
                              ),
                              if (myName != null && myName.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  '— $myName',
                                  style: TextStyle(
                                    fontFamily: Fonts.elegant,
                                    fontSize: 18,
                                    color: Palette.pearl.withValues(
                                      alpha: 0.85,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 24),
                              TextButton.icon(
                                onPressed: widget.onReplay,
                                icon: const Icon(Icons.replay_rounded),
                                label: const Text('Start Over'),
                                style: TextButton.styleFrom(
                                  foregroundColor: Palette.pearl.withValues(
                                    alpha: 0.75,
                                  ),
                                  minimumSize: const Size(48, 48),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Confetti(
              colors: [
                accent,
                secondary,
                Palette.blush,
                Palette.pearl,
                Color.lerp(accent, Colors.black, 0.2)!,
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Achievement extends StatelessWidget {
  const _Achievement({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Palette.gold.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🏆', style: TextStyle(fontSize: 30)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Palette.gold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Polaroids extends StatelessWidget {
  const _Polaroids({required this.photos});
  final List<String> photos;

  @override
  Widget build(BuildContext context) {
    final r = Random(3);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final path in photos.take(4))
          Transform.rotate(
            angle: (r.nextDouble() - 0.5) * 0.14,
            child: Image.asset(
              path,
              width: 130,
              height: 130,
              fit: BoxFit.cover,
              frameBuilder: (context, child, frame, sync) => Container(
                padding: const EdgeInsets.fromLTRB(6, 6, 6, 20),
                color: Palette.pearl,
                child: child,
              ),
              errorBuilder: (context, error, stack) => const SizedBox.shrink(),
            ),
          ),
      ],
    );
  }
}
