import 'package:flutter/material.dart';

import '../config/proposal_config.dart';
import '../services/feedback_service.dart';
import '../theme/app_theme.dart';
import '../widgets/finale_background.dart';
import '../widgets/story_lines.dart';

/// The plot twist: the colour drains out, the noise stops, and the tone
/// changes. Lines advance only via the Next button; nothing is skipped.
class RevealScreen extends StatefulWidget {
  const RevealScreen({
    super.key,
    required this.config,
    required this.onContinue,
  });

  final ProposalConfig config;
  final VoidCallback onContinue;

  static List<StoryBeat> beatsFor(ProposalConfig config) => [
    const StoryBeat('Okay… jokes aside.'),
    const StoryBeat('Ninakk just oru message ayakkayrnn'),
    const StoryBeat('But, ith oru memmory ay irkkanam'),
    const StoryBeat(
      'Preshnm nth vecha oru app anne indakkendi vann 😅, sarilla',
    ),
    const StoryBeat(
      'Nammal enthengilum pirake orupaad odumpol athu nammale vittu akannu povum ennu njan evdeyo kettittund.\n'
      'Ninne parichayappetta aa samayathu njan angane onnum chase cheyyukayayirunnilla.\n'
      'Pakshe, unexpectedly, I ended up finding everything I didn\'t even know I was looking for—right in you. 😊',
    ),
    const StoryBeat(
      'Njn ninnod oru Plan B parnjind, seriosly that was my Plan A 😂\n'
      'Hedonic adaptation enn paranj oru Concept ind, That means, every psychological process\n'
      'Happy or Sadn, time aakm thorm koraym, stable avm. For me ninnod ulla feelings was opposite\n'
      'Oro vattavm ninta msgn aay kathirkkal, ath oru obsession aay maari',
    ),
    const StoryBeat(
      'E right person in wrong time pole ayrnn inj, but ath njn aloich edthappo vere reethiyil aay\n'
      'Njn onninm prepared allayrnna samayath aan ninta varav, ann nki thonni \'why now?\' 🤨\n'
      'Sheriknm time alla important ivde, right person ano? yes you are, then a time right alle? yes, of course!\n'
      'So, I found you at the right time and nki realise cheyyan thaamasich, you are the right person at the right time 🤗',
    ),
    const StoryBeat(
      'Somewhere, inj first message ayakkimbalm samsaarikimbalm oru stragner aytt polm thoneela\n'
      'Enikki ntho oru connection thonni, oru pure heart aytilla oralde energy 📈\n'
      'Seriosly ninnod company avanamenn thonni appo thanne, korach mandi anennm manasilaykk 😆',
    ),
    const StoryBeat(
      'But, I know you are not perfect, and I am not near perfect either 😅. Atleast inj enne kaalm ethreyo better aan\n'
      'Inj beautiful, funny, kind, smart, cute, and kore.. i\'m just a lucky guy Ansu, to have met you 🤷‍♂️',
    ),
    for (final memory in config.sharedMemories)
      if (memory.trim().isNotEmpty) StoryBeat(memory.trim()),
    const StoryBeat('Ninnod ith parayanm, I know it matters'),
  ];

  @override
  State<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends State<RevealScreen> {
  final _story = GlobalKey<StoryLinesState>();
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    feedback.startMusic(widget.config.revealMusicAsset);
  }

  void _onNext() {
    feedback.light();
    final story = _story.currentState;
    if (story == null) return;
    final advanced = story.next();
    if (!advanced && mounted) setState(() => _ready = true);
  }

  void _continue() {
    feedback.light();
    widget.onContinue();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.config.accentColor ?? Palette.rose;
    return Scaffold(
      backgroundColor: Palette.night,
      body: FinaleBackground(
        accent: accent,
        secondary: widget.config.secondaryAccentColor ?? Palette.gold,
        glow: 0.12,
        particles: 24,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                const SizedBox(height: 32),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: StoryLines(
                        key: _story,
                        manual: true,
                        startDelay: const Duration(milliseconds: 1800),
                        beats: RevealScreen.beatsFor(widget.config),
                        onFinished: () {
                          if (mounted) setState(() => _ready = true);
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (_ready)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _continue,
                    child: const SizedBox(height: 48, child: _TapHint()),
                  )
                else
                  _NextButton(accent: accent, onPressed: _onNext),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.accent, required this.onPressed});

  final Color accent;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: Palette.pearl,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Next',
            style: TextStyle(
              fontFamily: Fonts.elegant,
              fontStyle: FontStyle.italic,
              letterSpacing: 2,
              fontSize: 18,
              color: Palette.pearl.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.arrow_forward_rounded,
            size: 18,
            color: accent.withValues(alpha: 0.9),
          ),
        ],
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
        'tap to continue',
        semanticsLabel: 'Tap to continue',
        textAlign: TextAlign.center,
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
