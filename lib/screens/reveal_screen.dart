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
      'Okay, ini parayan pokunnath kurach cheesy aanu… sahichoo 🙈',
    ),
    const StoryBeat(
      'Sathyam paranja, ninne parichayappedumbol njan onnum thedi nadakkuvayrnnilla.\n'
      'Enthenkilum onnu kittiyaal mathi enna mood aayrnnu.\n'
      'Pakshe kittiyath… ninne. Vere onninum pakaram vekkan pattatha onnu 🫠',
    ),
    const StoryBeat(
      'Maybe, ninte peru polum ariyunnathinu munpe njan thedikkondirunnath ninne thanne aayirikkum.\n'
      'Athukondaavum, ninnilekku ethunnathu vare oro vazhiyum evideyo oru vere feel aayirunnath 🤔',
    ),
    const StoryBeat(
      'Stars okke orikkalum ithra bhangi aayirunnilla, sathyam.\n'
      'Ninte kannilekku aadyamayi nokkunna aa divasathinu vendi\n'
      'ellam koode enne prepare cheyyuvaayirunnu ennu thonnunnu ✨',
    ),
    const StoryBeat(
      'Ee lokam ethra miracles thannalum,\n'
      'njan pick cheyyunnath fairy talesil mathram kaanunna ee malaakhaye aayirikkum 😇',
    ),
    const StoryBeat(
      'Ninne kaanunnathinu munpe stars verum stars, mazha verum mazha,\n'
      'sunsets okke verum kadannupokunna oro divasam.\n'
      'Pakshe ninnod onnu samsarichu thudangiyappo, normal aaya oro karyavum bhangi aayi maari 🌅',
    ),
    const StoryBeat(
      'Lokam onnum change aayilla, Ansu.\n'
      'Instead, ee lokathe njan kaanunna reethi nee angu change aakki.\n'
      'Ippo oro nalla karyam kaanumbozhum aadyam ormma varunnath ninne aanu 🙂',
    ),
    const StoryBeat(
      'Oru karyam clear aakkanam — njan ninne crush adiche lonely aayathukondalla.\n'
      'Njan ente lokathil happy aayi, alone aayi, sukhamaayi jeevikkuvaayirunnu 😌\n'
      'Pakshe pinne… nee vannu.',
    ),
    const StoryBeat(
      'Ippo ente oro raathriyum theerunnath ninte oru \'Good Night\' message-il aanu,\n'
      'aakaashathiloode minni marayunna oru vaal-nakshathram pole 🌠',
    ),
    const StoryBeat(
      'Ninte varav oru cheriya karyam onnum alla.\n'
      'Ente muzhuvan jeevithatheyum light aakkiya oru miracle thanne aanu nee 💫',
    ),
    const StoryBeat(
      'Chila divasam onnum samsarikkan illenkilum, ninte oru "hmm" polum mathi ente mood set aavan 😅\n'
      'Ninte chiri kelkkumbol njan ariyathe thanne chirichu pokum, ath ippo oru habit aayi 😄',
    ),
    const StoryBeat(
      'Ella kadhayilum oru turning point undallo…\n'
      'ente kadhayil athu nee aanu.',
    ),
    const StoryBeat(
      'Ente heart full aayi enteth aanu ennu polum ippo parayan pattumo ennariyilla…\n'
      'kaaranam athu motham ninne kond niranjirikkuva 🫶',
    ),
    const StoryBeat(
      'Njan valiya poet onnum alla, ithokke ezhuthumbol thanne enikk chamal aavunnund 🙈\n'
      'But ithil oru word polum extra alla. Ellam sathyam aanu.',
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
