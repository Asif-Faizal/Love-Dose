import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// One beat of a cinematic sequence: a line of text held for [hold], or a
/// silent pause when [text] is null. When [hold] is omitted it is derived
/// from the text length so long paragraphs stay up long enough to read.
///
/// Multiline [text] (split on `\n`) is shown one line at a time when
/// [StoryLines.manual] is true.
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

  /// Non-empty lines of this beat, in display order.
  List<String> get lines {
    final raw = text;
    if (raw == null) return const [];
    return raw
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList(growable: false);
  }
}

class _Frame {
  const _Frame(this.text, this.hold, {this.beatId = 0});
  final String? text;
  final Duration hold;
  final int beatId;
}

/// Shows [beats] one at a time, cross-fading between them at an unhurried
/// pace, then calls [onFinished]. The last line stays on screen. Long lines
/// get a smaller font and scale down to fit the space they are given.
///
/// When [manual] is true, multiline beats are expanded line-by-line and
/// nothing advances until [next] is called — pauses are skipped.
class StoryLines extends StatefulWidget {
  const StoryLines({
    super.key,
    required this.beats,
    this.onFinished,
    this.style,
    this.startDelay = const Duration(milliseconds: 600),
    this.manual = false,
  });

  final List<StoryBeat> beats;
  final VoidCallback? onFinished;
  final TextStyle? style;
  final Duration startDelay;

  /// Advance only via [StoryLinesState.next]; no timed auto-advance.
  final bool manual;

  @override
  State<StoryLines> createState() => StoryLinesState();
}

class StoryLinesState extends State<StoryLines> {
  late final List<_Frame> _frames = _expand(widget.beats, widget.manual);
  int _index = -1;
  bool _done = false;
  Timer? _timer;

  bool get isFinished => _done;
  bool get hasMore => !_done && _index < _frames.length - 1;

  @override
  void initState() {
    super.initState();
    if (widget.manual) {
      _timer = Timer(widget.startDelay, () {
        if (!mounted || _done) return;
        next();
      });
    } else {
      _timer = Timer(widget.startDelay, _autoAdvance);
    }
  }

  static List<_Frame> _expand(List<StoryBeat> beats, bool manual) {
    final frames = <_Frame>[];
    for (var beatId = 0; beatId < beats.length; beatId++) {
      final beat = beats[beatId];
      if (beat.text == null) {
        if (!manual) frames.add(_Frame(null, beat.hold, beatId: beatId));
        continue;
      }
      final lines = beat.lines;
      if (lines.isEmpty) continue;
      if (manual) {
        for (final line in lines) {
          frames.add(
            _Frame(line, StoryBeat.readingTime(line), beatId: beatId),
          );
        }
      } else {
        frames.add(_Frame(beat.text, beat.hold, beatId: beatId));
      }
    }
    return frames;
  }

  /// Advances to the next line/beat. In manual mode this is the only way
  /// forward after the first line. Returns false when already finished.
  bool next() {
    if (_done) return false;
    _timer?.cancel();
    final next = _index + 1;
    if (next >= _frames.length) {
      _finish();
      return false;
    }
    setState(() => _index = next);
    if (widget.manual) return true;
    _scheduleHold();
    return true;
  }

  /// Jumps straight to the next beat (or finishes if on the last one).
  void skip() => next();

  void _autoAdvance() {
    if (!mounted || _done) return;
    final next = _index + 1;
    if (next >= _frames.length) {
      _finish();
      return;
    }
    setState(() => _index = next);
    _scheduleHold();
  }

  void _scheduleHold() {
    final frame = _frames[_index];
    final isLast = _index == _frames.length - 1;
    final hold = isLast
        ? Duration(milliseconds: max(900, frame.hold.inMilliseconds ~/ 2))
        : frame.hold;
    _timer = Timer(hold, _autoAdvance);
  }

  void _finish() {
    if (_done) return;
    _done = true;
    widget.onFinished?.call();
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

  List<String> _visibleLines() {
    if (_index < 0 || widget.manual == false) {
      final text = _index >= 0 ? _frames[_index].text : null;
      return text == null ? const [] : [text];
    }
    final beatId = _frames[_index].beatId;
    final lines = <String>[];
    for (var i = 0; i <= _index; i++) {
      final frame = _frames[i];
      if (frame.beatId != beatId) continue;
      final text = frame.text;
      if (text != null) lines.add(text);
    }
    return lines;
  }

  @override
  Widget build(BuildContext context) {
    final lines = _visibleLines();
    final text = _index >= 0 ? _frames[_index].text : null;
    final base =
        widget.style ??
        const TextStyle(
          fontFamily: Fonts.elegant,
          fontSize: 28,
          height: 1.4,
          color: Palette.pearl,
        );
    final motion = context.motion(const Duration(milliseconds: 1100));
    return LayoutBuilder(
      builder: (context, box) {
        if (widget.manual) {
          if (text == null) return const SizedBox.shrink();
          return _ManualLines(
            key: ValueKey('beat-${_frames[_index].beatId}'),
            lines: lines,
            width: box.maxWidth,
            base: base,
            sizeFor: _sizeFor,
            motion: motion,
          );
        }
        return AnimatedSwitcher(
          duration: motion,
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
        );
      },
    );
  }
}

class _ManualLines extends StatelessWidget {
  const _ManualLines({
    super.key,
    required this.lines,
    required this.width,
    required this.base,
    required this.sizeFor,
    required this.motion,
  });

  final List<String> lines;
  final double width;
  final TextStyle base;
  final double Function(String text) sizeFor;
  final Duration motion;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < lines.length; i++) ...[
              if (i > 0) const SizedBox(height: 18),
              _FadingLine(
                key: ValueKey('line-$i-${lines[i]}'),
                text: lines[i],
                style: base.copyWith(
                  fontSize: sizeFor(lines[i]),
                  height: lines[i].length > 80 ? 1.5 : 1.4,
                ),
                motion: motion,
                animate: i == lines.length - 1,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FadingLine extends StatefulWidget {
  const _FadingLine({
    super.key,
    required this.text,
    required this.style,
    required this.motion,
    required this.animate,
  });

  final String text;
  final TextStyle style;
  final Duration motion;
  final bool animate;

  @override
  State<_FadingLine> createState() => _FadingLineState();
}

class _FadingLineState extends State<_FadingLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.motion,
    value: widget.animate ? 0 : 1,
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.forward();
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
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.12),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic)),
        child: Text(
          widget.text,
          textAlign: TextAlign.center,
          style: widget.style,
        ),
      ),
    );
  }
}
