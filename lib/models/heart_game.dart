import 'dart:math';

enum FallingKind { heart, goldenHeart, distraction }

enum HeartGameStatus { playing, won, timeUp }

class FallingObject {
  FallingObject({
    required this.id,
    required this.kind,
    required this.emoji,
    required this.x,
    required this.speed,
    required this.wobble,
    this.y = -0.08,
  });

  final int id;
  final FallingKind kind;
  final String emoji;

  /// Horizontal position, 0..1 of the play-field width.
  final double x;

  /// Vertical position, 0..1 of the play-field height (negative = above).
  double y;

  /// Fall speed in play-field heights per second.
  final double speed;

  /// Phase used for the gentle side-to-side sway.
  final double wobble;
}

class TapOutcome {
  const TapOutcome(this.points, this.message);
  final int points;
  final String? message;
}

/// Pure game logic for "Catch the Hearts", independent of Flutter so it can be
/// unit tested and driven by any ticker.
class HeartGameLogic {
  HeartGameLogic({
    Random? random,
    this.targetScore = 12,
    this.duration = const Duration(seconds: 30),
    this.spawnInterval = 0.62,
  }) : _random = random ?? Random() {
    reset();
  }

  final Random _random;
  final int targetScore;
  final Duration duration;
  final double spawnInterval;

  static const distractions = <String, String>{
    '🧦': 'That\'s a sock. Why would you want a sock?',
    '🥦': 'Broccoli. Healthy, but not a heart.',
    '🐟': 'A fish?! Who put a fish in here?',
    '📎': 'A paperclip. Very romantic. Not.',
    '🧅': 'An onion. You\'re crying, aren\'t you.',
    '🦆': 'Quack. Wrong item, but nice taste.',
  };

  final List<FallingObject> objects = [];
  int score = 0;
  int misses = 0;
  double _elapsed = 0;
  double _spawnClock = 0;
  int _nextId = 0;
  HeartGameStatus status = HeartGameStatus.playing;

  double get elapsedSeconds => _elapsed;
  double get remainingSeconds =>
      max(0, duration.inMilliseconds / 1000 - _elapsed);
  double get progress => (score / targetScore).clamp(0, 1).toDouble();
  bool get isOver => status != HeartGameStatus.playing;

  void reset() {
    objects.clear();
    score = 0;
    misses = 0;
    _elapsed = 0;
    _spawnClock = spawnInterval * 0.6;
    status = HeartGameStatus.playing;
    for (var i = 0; i < 2; i++) {
      final o = _spawn(forceHeart: true);
      o.y = 0.08 + 0.12 * i;
    }
  }

  /// Advances the simulation by [dt] seconds.
  void tick(double dt) {
    if (isOver) return;
    _elapsed += dt;
    _spawnClock += dt;
    // Spawning gets a little quicker as the clock runs down.
    final interval = spawnInterval * (1 - 0.3 * (_elapsed / _durationSeconds));
    while (_spawnClock >= interval) {
      _spawnClock -= interval;
      _spawn();
    }
    for (final o in objects) {
      o.y += o.speed * dt;
    }
    objects.removeWhere((o) {
      final gone = o.y > 1.08;
      if (gone && o.kind != FallingKind.distraction) misses++;
      return gone;
    });
    if (remainingSeconds <= 0) status = HeartGameStatus.timeUp;
  }

  double get _durationSeconds => duration.inMilliseconds / 1000;

  TapOutcome tap(int id) {
    if (isOver) return const TapOutcome(0, null);
    final index = objects.indexWhere((o) => o.id == id);
    if (index < 0) return const TapOutcome(0, null);
    final o = objects.removeAt(index);
    switch (o.kind) {
      case FallingKind.heart:
        score += 1;
      case FallingKind.goldenHeart:
        score += 3;
      case FallingKind.distraction:
        return TapOutcome(0, distractions[o.emoji]);
    }
    if (score >= targetScore) {
      score = min(score, targetScore);
      status = HeartGameStatus.won;
    }
    return TapOutcome(
      o.kind == FallingKind.goldenHeart ? 3 : 1,
      o.kind == FallingKind.goldenHeart ? 'GOLDEN HEART! +3' : null,
    );
  }

  FallingObject _spawn({bool forceHeart = false}) {
    final roll = _random.nextDouble();
    final FallingKind kind;
    if (forceHeart || roll < 0.7) {
      kind = FallingKind.heart;
    } else if (roll < 0.77) {
      kind = FallingKind.goldenHeart;
    } else {
      kind = FallingKind.distraction;
    }
    final emoji = switch (kind) {
      FallingKind.heart => const ['💖', '💗', '💓', '💕'][_random.nextInt(4)],
      FallingKind.goldenHeart => '💛',
      FallingKind.distraction => distractions.keys.elementAt(
        _random.nextInt(distractions.length),
      ),
    };
    final o = FallingObject(
      id: _nextId++,
      kind: kind,
      emoji: emoji,
      x: 0.1 + _random.nextDouble() * 0.8,
      speed: 0.2 + _random.nextDouble() * 0.12,
      wobble: _random.nextDouble() * pi * 2,
    );
    objects.add(o);
    return o;
  }
}
