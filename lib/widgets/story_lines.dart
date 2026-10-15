import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// One beat of a cinematic sequence: a line of text held for [hold], or a
/// silent pause when [text] is null.
class StoryBeat {
  const StoryBeat(this.text, {this.hold = const Duration(milliseconds: 2800)});
  const StoryBeat.pause([this.hold = const Duration(milliseconds: 1800)])
    : text = null;

  final String? text;
  final Duration hold;
}

/// Shows [beats] one at a time, cross-fading between them at an unhurried
/// pace, then calls [onFinished]. The last line stays on screen.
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
  State<StoryLines> createState() => _StoryLinesState();
}

class _StoryLinesState extends State<StoryLines> {
  int _index = -1;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.startDelay, _advance);
  }

  void _advance() {
    if (!mounted) return;
    final next = _index + 1;
    if (next >= widget.beats.length) {
      widget.onFinished?.call();
      return;
    }
    setState(() => _index = next);
    final isLast = next == widget.beats.length - 1;
    final hold = isLast
        ? const Duration(milliseconds: 900)
        : widget.beats[next].hold;
    _timer = Timer(hold, _advance);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _index >= 0 ? widget.beats[_index].text : null;
    final style =
        widget.style ??
        const TextStyle(
          fontFamily: Fonts.elegant,
          fontSize: 28,
          height: 1.4,
          color: Palette.pearl,
        );
    return AnimatedSwitcher(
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
          : Text(
              text,
              key: ValueKey('line-$_index'),
              textAlign: TextAlign.center,
              style: style,
            ),
    );
  }
}
