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
      'Ninakk just oru  message ayakkayrnn',
      hold: Duration(milliseconds: 3400),
    ),
    const StoryBeat(
      'But, ith oru memmory ay irkkanam',
      hold: Duration(milliseconds: 3400),
    ),
    const StoryBeat(
      'Preshnm nth vecha oru app anne indakkendi vann 😅, sarilla',
      hold: Duration(milliseconds: 4200),
    ),
    const StoryBeat.pause(Duration(milliseconds: 2000)),
    const StoryBeat(
      'Njan evdeyo ketitind, nammal thedi nadakinne enthm nammale vitt akann povue ull '
      'Nte situation ninne paricheya pedumbo, nte situation vecha - i was not chasing anything '
      'but somehow.... I found what I was \'not\' looking for, in you.... 😊 ',
    ),
    const StoryBeat.pause(Duration(milliseconds: 2000)),
    const StoryBeat(
      'Njn ninnod oru Plan B parnjind, seriosly that was my Plan A 😂 '
      'Hedonic adaptation enn paranj oru Concept ind, That means, every psychological process '
      'Happy or Sadn, time aakm thorm koraym, stable avm. For me ninnod ulla feelings was opposite '
      'Oro vattavm ninta msgn aay kathirkkal, ath oru obsession aay maari ',
    ),
    const StoryBeat.pause(Duration(milliseconds: 2000)),
    const StoryBeat(
      'E right person in wrong time pole ayrnn inj, but ath njn aloich edthappo vere reethiyil aay '
      'Njn onninm prepared allayrnna samayath aan ninta varav, ann nki thonni \'why now?\' 🤨 '
      'Sheriknm time alla important ivde, right person ano? yes you are, then a time right alle? yes, of course! '
      'So, I found you at the right time and nki realise cheyyan thaamasich, you are the right person at the right time 🤗 ',
    ),
    const StoryBeat.pause(Duration(milliseconds: 2400)),
    const StoryBeat(
      'Somewhere, inj first message ayakkimbalm samsaarikimbalm oru stragner aytt polm thoneela '
      'Enikki ntho oru connection thonni, oru pure heart aytilla oralde energy 📈 '
      'Seriosly ninnod company avanamenn thonni appo thanne, korach mandi anennm manasilaykk 😆 ',
    ),
    const StoryBeat.pause(Duration(milliseconds: 2000)),
    const StoryBeat(
      'But, I know you are not perfect, and I am not near perfect either 😅. Atleast inj enne kaalm ethreyo better aan'
      'Inj beautiful, funny, kind, smart, cute, and kore.. i\'m just a lucky guy Ansu, to have met you 🤷‍♂️'
    ),
    const StoryBeat.pause(Duration(milliseconds: 2000)),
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

  void _tap() {
    if (!_ready) {
      _story.currentState?.skip();
      return;
    }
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
                  const SizedBox(height: 32),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: StoryLines(
                          key: _story,
                          startDelay: const Duration(milliseconds: 1800),
                          beats: RevealScreen.beatsFor(widget.config),
                          onFinished: () => setState(() => _ready = true),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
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
