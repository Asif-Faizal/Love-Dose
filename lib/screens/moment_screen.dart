import 'package:flutter/material.dart';

import '../config/proposal_config.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_heart.dart';
import '../widgets/finale_background.dart';

/// "I need a moment" — warm, zero pressure, no timers. The question is
/// always one tap away, and so is YES.
class MomentScreen extends StatelessWidget {
  const MomentScreen({
    super.key,
    required this.config,
    required this.onBack,
    required this.onYes,
  });

  final ProposalConfig config;
  final VoidCallback onBack;
  final VoidCallback onYes;

  @override
  Widget build(BuildContext context) {
    final accent = config.accentColor ?? Palette.rose;
    const body = TextStyle(
      fontFamily: Fonts.elegant,
      fontSize: 22,
      height: 1.5,
      color: Palette.pearl,
    );
    return Scaffold(
      backgroundColor: Palette.night,
      body: FinaleBackground(
        accent: accent,
        secondary: config.secondaryAccentColor ?? Palette.gold,
        glow: 0.16,
        particles: 20,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedHeart(size: 84, color: accent),
                    const SizedBox(height: 32),
                    const DelayedReveal(
                      delay: Duration(milliseconds: 300),
                      child: Text(
                        'No pressure. Samayam edtholuo madam. ❤️',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: Fonts.elegant,
                          fontSize: 30,
                          fontWeight: FontWeight.w600,
                          color: Palette.pearl,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const DelayedReveal(
                      delay: Duration(milliseconds: 1400),
                      child: Text(
                        'Enth thanne ayaalm nki ithonn parayaan pattiyallo 😮‍💨 '
                        'I feel.',
                        textAlign: TextAlign.center,
                        style: body,
                      ),
                    ),
                    const SizedBox(height: 48),
                    DelayedReveal(
                      delay: const Duration(milliseconds: 2400),
                      child: Column(
                        children: [
                          ElegantButton(
                            label: 'BACK TO THE QUESTION',
                            filled: false,
                            onPressed: onBack,
                          ),
                          const SizedBox(height: 14),
                          ElegantButton(
                            label: config.yesButtonLabel,
                            accent: accent,
                            onPressed: onYes,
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
      ),
    );
  }
}
