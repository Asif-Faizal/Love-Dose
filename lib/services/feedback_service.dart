import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum Sfx {
  pop('sounds/pop.wav'),
  boing('sounds/boing.wav'),
  flip('sounds/flip.wav'),
  tick('sounds/tick.wav'),
  chime('sounds/chime.wav'),
  wrong('sounds/wrong.wav'),
  celebrate('sounds/celebrate.wav');

  const Sfx(this.asset);
  final String asset;
}

/// Sounds + haptics. Every call is fire-and-forget and never throws: if audio
/// is unavailable (tests, muted platform, missing asset) the game carries on.
class FeedbackService {
  FeedbackService._();
  static final FeedbackService instance = FeedbackService._();

  /// Off by default so widget tests never touch platform channels.
  /// `main()` switches this on for the real app.
  bool audioEnabled = false;
  bool hapticsEnabled = false;
  bool muted = false;

  final Map<Sfx, AudioPlayer> _players = {};
  AudioPlayer? _music;

  void play(Sfx sfx, {double volume = 0.7}) {
    if (!audioEnabled || muted) return;
    _guard(() async {
      final player = _players.putIfAbsent(sfx, () {
        final p = AudioPlayer();
        unawaited(p.setReleaseMode(ReleaseMode.stop));
        return p;
      });
      await player.stop();
      await player.play(AssetSource(sfx.asset), volume: volume);
    });
  }

  void startMusic(String? asset, {double volume = 0.35}) {
    if (asset == null || !audioEnabled || muted) return;
    _guard(() async {
      final music = _music ??= AudioPlayer();
      await music.setReleaseMode(ReleaseMode.loop);
      await music.play(AssetSource(asset), volume: volume);
    });
  }

  void stopMusic() {
    final music = _music;
    if (music == null) return;
    _guard(music.stop);
  }

  void tap() => _haptic(HapticFeedback.selectionClick);
  void light() => _haptic(HapticFeedback.lightImpact);
  void medium() => _haptic(HapticFeedback.mediumImpact);
  void heavy() => _haptic(HapticFeedback.heavyImpact);

  void _haptic(Future<void> Function() fn) {
    if (!hapticsEnabled) return;
    _guard(fn);
  }

  void _guard(Future<void> Function() fn) {
    runZonedGuarded(() {
      fn().catchError((Object e) {
        debugPrint('Mission Cupid feedback skipped: $e');
      });
    }, (e, _) => debugPrint('Mission Cupid feedback skipped: $e'));
  }
}

FeedbackService get feedback => FeedbackService.instance;
