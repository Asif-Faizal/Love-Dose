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
      'Okay, ini parayan pokunnath kurach cheesy aanu… sahichoo, oole 🙈',
    ),

    // ── Chapter 1: Before you ──────────────────────────────────────────
    const StoryBeat(
      'Oru kadha parayatte? 📖\n'
      'Nammal randuperum ulla oru cheriya kadha.',
    ),
    const StoryBeat(
      'Kadha thudangunnath oru normal divasathil aanu.\n'
      'Onnum thedi nadakkunnilla, aareyum kaathirikkunnilla.',
    ),
    const StoryBeat(
      'Oru karyam clear aakkanam — ithokke sambhavichath njan lonely aayathukondalla.\n'
      'Njan ente lokathil happy aayi, alone aayi, sukhamaayi jeevikkuvaayirunnu 😌\n'
      'Aarum venam ennu polum thonniyirunnilla…',
    ),
    const StoryBeat(
      'Annu stars verum stars, mazha verum mazha,\n'
      'sunsets okke verum kadannupokunna oro divasam.',
    ),
    const StoryBeat('Pakshe pinne…'),
    const StoryBeat('nee vannu. ✨'),

    // ── Chapter 2: The first hello ─────────────────────────────────────
    const StoryBeat(
      'Sathyam paranja, onnum pratheekshichalla njan ninnod samsarichu thudangiyath.\n'
      'Just oru normal chat, athrem ullu ennu karuthi.\n'
      'Pakshe athu ennil enthokkeyo maattangal undakkum ennu annu ariyillayirunnu 🫠',
    ),
    const StoryBeat(
      'Aadyam paricheyapettappo thanne oru stranger aayi thonniyilla.\n'
      'Enthokkeyo munpe ariyunna oraalod samsarikkunna pole oru feel 🤔',
    ),
    const StoryBeat(
      'Maybe, ninte peru polum ariyunnathinu munpe njan thedi kond irunnath ninne thanne aayirikkum.\n'
      'Athukond aavum, ninnilekku ethunnathu vare oro vazhiyum evideyo oru vere feel aayirunnath.',
    ),
    const StoryBeat(
      'Stars okke orikkalum ithra bhangi aayirunnilla, sathyam.\n'
      'Ninte kannilekku aadyamayi nokkunna aa divasathinu vendi\n'
      'ellam koode enne prepare cheyyuvaayirunnu ennu thonnunnu ✨',
    ),

    // ── Chapter 3: Slowly, then all at once ────────────────────────────
    const StoryBeat(
      'Pinne pathukke pathukke…\n'
      'ninte oro message-num vendi phone nokki irikkunnath oru sheelam aayi 📱',
    ),
    const StoryBeat(
      'Reply vannal chiri.\n'
      'Vannillenkil "enthe ippo reply illathe?" ennu oru 50 vattam check cheyyal 😅',
    ),
    const StoryBeat(
      'Chila divasam onnum samsarikkan illenkilum,\n'
      'ninte oru "hmm" polum mathi ente mood set aavan 😌',
    ),
    const StoryBeat(
      'Ippo ente oro raathriyum theerunnath ninte oru \'Good Night\' message-il aanu,\n'
      'aakaashathiloode minni marayunna oru vaal-nakshathram pole 🌠',
    ),
    const StoryBeat(
      'Ninnod samsarichu thudangiyappo, normal aaya oro karyavum bhangi aayi maari.\n'
      'Mazha, sunset, oru paattu… ellathilum ippo nee und 🌅',
    ),
    const StoryBeat(
      'Lokam onnum change aayilla, Ansu.\n'
      'Instead, ee lokathe njan kaanunna reethi nee angu change aakki.\n'
      'Ippo oro nalla karyam kaanumbozhum aadyam ormma varunnath ninne aanu 🙂',
    ),

    // ── Chapter 4: The question ────────────────────────────────────────
    const StoryBeat(
      'Oru divasam njan enne thanne oru chodyam chodichu…\n'
      '"E oolel enthaa enikk ithra special aayi thonnunnath?" 🤔',
    ),
    const StoryBeat(
      'Answer onnu alla, Ansu.\n'
      'Oru list thanne undayi 😅',
    ),
    const StoryBeat(
      'Ninte chiri, aa kannukal, ninte sound…\n'
      'ninte chiri kelkkumbol njan ariyathe thanne chirichu pokum 😄',
    ),
    const StoryBeat(
      'Ninte innocence, simplicity, sathyasandhatha…\n'
      'pinne aa nalla, bhangiyulla manass 🤍',
    ),
    const StoryBeat(
      'Enne "Shuttu" ennu vilikkunnath, idakk "Ashii" ennu vilikkunnath…\n'
      'ath kelkkumbo ulla aa oru sugham, parayan pattilla 🥹',
    ),
    const StoryBeat(
      'Ninte random pottatharam, silly jokes, cute reactions 😏\n'
      'pinne aa cheriya cheriya mood changes.',
    ),
    const StoryBeat(
      'Ninte jaada, naanam, vattu… 🤪 \n'
      'enne bully cheyyunnath 😭, kaliyakkunnath, irritate cheyyunnath — ellam ishtaanu.',
    ),
    const StoryBeat(
      'Ninte curiosity, excitement, energy, confidence,\n'
      'ninte paattukal, random chinthakal, kunju kunju expressions, cheriya sheelangal…',
    ),
    const StoryBeat(
      'Pinne ninte kuravukal polum.\n'
      'Athum koode aanu nee. Athum enikk ishtaanu.',
    ),
    const StoryBeat(
      'Enne manassilaakkunnath, comfort cheyyunnath, ente stress ellam kalayunnath,\n'
      'saadhaarana nimishangal polum special aakkunnath ✨',
    ),
    const StoryBeat(
      'Doorathe polum cheruthaakkunnath, samayam pokunnath ariyaathe aakkunnath,\n'
      'pinne eppozhum ente chinthakalil thanne ullath 💭',
    ),
    const StoryBeat(
      'List ivide theerunnilla.\n'
      'Bakki muzhuvan parayan ee app pora 😂',
    ),

    // ── Chapter 5: The turning point ───────────────────────────────────
    const StoryBeat(
      'Ninte varav oru cheriya karyam onnum alla.\n'
      'Ente muzhuvan jeevithatheyum light aakkiya oru miracle thanne aanu nee 💫',
    ),
    const StoryBeat(
      'Ee lokam ethra miracles thannalum,\n'
      'njan pick cheyyunnath fairy talesil mathram kaanunna ee malaakhaye aayirikkum 😇',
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

    // ── The last page ──────────────────────────────────────────────────
    const StoryBeat('Appo… kadhayude last page ethi 📖'),
    const StoryBeat(
      'Ivide vare vaayichathinu thanks 🙂\n'
      'Ini parayan ullath oru kaaryam maathram aanu.',
    ),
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
