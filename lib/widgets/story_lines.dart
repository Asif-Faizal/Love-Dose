import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// One beat of a cinematic sequence: a line of text held for [hold], or a
/// silent pause when [text] is null. When [hold] is omitted it is derived
/// from the text length so long paragraphs stay up long enough to read.
class StoryBeat {
  const StoryBeat(this.text, {Duration? hold}) : _hold = hold;
  const StoryBeat.pause([Duration hold = const Duration(milliseconds: 1800)])
    : text = null,
      _hold = hold;

  final String? text;
  final Duration? _hold;

  Duration get hold => _hold ?? readingTime(text ?? '');

  /// Roughly 200 words per minute plus time for the fade-in to settle.
  static Duration readingTime(String text) {
    final words = text.trim().split(RegExp(r'\s+')).length;
    final ms = 1600 + words * 300;
    return Duration(milliseconds: ms.clamp(2800, 16000));
  }
}

/// Shows [beats] one at a time, cross-fading between them at an unhurried
/// pace, then calls [onFinished]. The last line stays on screen. Long lines
/// get a smaller font and scale down to fit the space they are given.
class StoryLines extends StatefulWidget {
  const StoryLines({
    super.key,
    required this.beats,
    this.onFinished,
    this.style,
    this.startDelay = const Duration(milliseconds: 600),
  });

  final List<StoryBeat> beats;
  final VoidCallback? onFinished;
  final TextStyle? style;
  final Duration startDelay;

  @override
  State<StoryLines> createState() => StoryLinesState();
}

class StoryLinesState extends State<StoryLines> {
  int _index = -1;
  bool _done = false;
  Timer? _timer;

  bool get isFinished => _done;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.startDelay, _advance);
  }

  /// Jumps straight to the next beat (or finishes if on the last one).
  void skip() {
    if (_done) return;
    _timer?.cancel();
    _advance();
  }

  void _advance() {
    if (!mounted || _done) return;
    final next = _index + 1;
    if (next >= widget.beats.length) {
      _done = true;
      widget.onFinished?.call();
      return;
    }
    setState(() => _index = next);
    final beat = widget.beats[next];
    final isLast = next == widget.beats.length - 1;
    final hold = isLast
        ? Duration(milliseconds: max(900, beat.hold.inMilliseconds ~/ 2))
        : beat.hold;
    _timer = Timer(hold, _advance);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  double _sizeFor(String text) {
    final n = text.length;
    if (n > 260) return 21;
    if (n > 160) return 23;
    if (n > 80) return 25;
    return 28;
  }

  @override
  Widget build(BuildContext context) {
    final text = _index >= 0 ? widget.beats[_index].text : null;
    final base =
        widget.style ??
        const TextStyle(
          fontFamily: Fonts.elegant,
          fontSize: 28,
          height: 1.4,
          color: Palette.pearl,
        );
    return LayoutBuilder(
      builder: (context, box) => AnimatedSwitcher(
        duration: context.motion(const Duration(milliseconds: 1100)),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.15),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: text == null
            ? SizedBox(key: ValueKey('pause-$_index'))
            : FittedBox(
                key: ValueKey('line-$_index'),
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: box.maxWidth,
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: widget.style != null
                        ? base
                        : base.copyWith(
                            fontSize: _sizeFor(text),
                            height: text.length > 80 ? 1.5 : 1.4,
                          ),
                  ),
                ),
              ),
      ),
    );
  }
}
