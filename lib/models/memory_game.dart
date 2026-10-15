import 'dart:math';

class MemoryCard {
  MemoryCard(this.emoji);
  final String emoji;
  bool faceUp = false;
  bool matched = false;
}

enum FlipResult { ignored, firstCard, match, mismatch, completed }

/// Pure logic for the emoji matching game.
///
/// Flow: [flip] two cards. On a mismatch both stay face-up until
/// [hideMismatched] is called (the UI does this after a short delay), so the
/// player gets to see what they missed.
class MemoryGameLogic {
  MemoryGameLogic({Random? random, List<String>? emojis})
    : _random = random ?? Random(),
      emojis = emojis ?? defaultEmojis {
    reset();
  }

  static const defaultEmojis = ['☕', '🍕', '⭐', '🐱', '🍦', '🎬'];

  final Random _random;
  final List<String> emojis;
  late List<MemoryCard> cards;
  int moves = 0;
  int matchedPairs = 0;
  int? _firstIndex;
  List<int> _pendingMismatch = const [];

  int get totalPairs => emojis.length;
  bool get isComplete => matchedPairs == totalPairs;
  bool get isWaitingToHide => _pendingMismatch.isNotEmpty;

  void reset() {
    cards = [
      for (final e in emojis) ...[MemoryCard(e), MemoryCard(e)],
    ]..shuffle(_random);
    moves = 0;
    matchedPairs = 0;
    _firstIndex = null;
    _pendingMismatch = const [];
  }

  FlipResult flip(int index) {
    if (index < 0 || index >= cards.length) return FlipResult.ignored;
    final card = cards[index];
    if (card.faceUp || card.matched || isWaitingToHide || isComplete) {
      return FlipResult.ignored;
    }
    card.faceUp = true;
    final first = _firstIndex;
    if (first == null) {
      _firstIndex = index;
      return FlipResult.firstCard;
    }
    _firstIndex = null;
    moves++;
    final other = cards[first];
    if (other.emoji == card.emoji) {
      other.matched = true;
      card.matched = true;
      matchedPairs++;
      return isComplete ? FlipResult.completed : FlipResult.match;
    }
    _pendingMismatch = [first, index];
    return FlipResult.mismatch;
  }

  void hideMismatched() {
    for (final i in _pendingMismatch) {
      cards[i].faceUp = false;
    }
    _pendingMismatch = const [];
  }
}
