import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mission_cupid/config/proposal_config.dart';
import 'package:mission_cupid/models/heart_game.dart';
import 'package:mission_cupid/models/memory_game.dart';
import 'package:mission_cupid/models/mission_stage.dart';
import 'package:mission_cupid/models/quiz.dart';
import 'package:mission_cupid/widgets/spin_wheel.dart';

void main() {
  group('HeartGameLogic', () {
    test('starts with hearts on screen and zero score', () {
      final game = HeartGameLogic(random: Random(1));
      expect(game.score, 0);
      expect(game.status, HeartGameStatus.playing);
      expect(
        game.objects.where((o) => o.kind == FallingKind.heart),
        isNotEmpty,
      );
    });

    test('tapping hearts scores and reaching the target wins', () {
      final game = HeartGameLogic(random: Random(2), targetScore: 5);
      var safety = 0;
      while (!game.isOver && safety++ < 2000) {
        game.tick(0.05);
        final heart = game.objects
            .where((o) => o.kind != FallingKind.distraction)
            .firstOrNull;
        if (heart != null) game.tap(heart.id);
      }
      expect(game.status, HeartGameStatus.won);
      expect(game.score, 5);
      expect(game.progress, 1);
    });

    test('distractions give a funny message but no points', () {
      final game = HeartGameLogic(random: Random(3));
      FallingObject? distraction;
      for (var i = 0; i < 400 && distraction == null; i++) {
        game.tick(0.05);
        distraction = game.objects
            .where((o) => o.kind == FallingKind.distraction)
            .firstOrNull;
      }
      expect(distraction, isNotNull);
      final before = game.score;
      final outcome = game.tap(distraction!.id);
      expect(outcome.points, 0);
      expect(outcome.message, isNotEmpty);
      expect(game.score, before);
    });

    test('time runs out when nobody taps, and reset restarts', () {
      final game = HeartGameLogic(
        random: Random(4),
        duration: const Duration(seconds: 3),
      );
      for (var i = 0; i < 80; i++) {
        game.tick(0.05);
      }
      expect(game.status, HeartGameStatus.timeUp);
      expect(game.remainingSeconds, 0);
      final id = game.objects.isEmpty ? 0 : game.objects.first.id;
      expect(game.tap(id).points, 0, reason: 'taps ignored once over');
      game.reset();
      expect(game.status, HeartGameStatus.playing);
      expect(game.score, 0);
    });
  });

  group('MemoryGameLogic', () {
    test('deals 6 shuffled pairs', () {
      final game = MemoryGameLogic(random: Random(1));
      expect(game.cards, hasLength(12));
      for (final e in MemoryGameLogic.defaultEmojis) {
        expect(game.cards.where((c) => c.emoji == e), hasLength(2));
      }
    });

    test('match, mismatch, ignore and completion', () {
      final game = MemoryGameLogic(random: Random(1));
      final cards = game.cards;
      final a = 0;
      final b = cards.indexWhere((c) => c.emoji == cards[a].emoji, 1);
      final other = cards.indexWhere((c) => c.emoji != cards[a].emoji);

      // Mismatch: both stay up until hidden, extra flips are ignored.
      expect(game.flip(a), FlipResult.firstCard);
      expect(game.flip(a), FlipResult.ignored);
      expect(game.flip(other), FlipResult.mismatch);
      expect(game.moves, 1);
      expect(game.isWaitingToHide, isTrue);
      expect(game.flip(b), FlipResult.ignored);
      game.hideMismatched();
      expect(cards[a].faceUp, isFalse);
      expect(cards[other].faceUp, isFalse);

      // Match.
      expect(game.flip(a), FlipResult.firstCard);
      expect(game.flip(b), FlipResult.match);
      expect(game.matchedPairs, 1);
      expect(game.flip(a), FlipResult.ignored);

      // Finish the rest.
      FlipResult? last;
      for (var i = 0; i < cards.length; i++) {
        if (cards[i].matched) continue;
        final j = cards.indexWhere(
          (c) => !c.matched && c.emoji == cards[i].emoji,
          i + 1,
        );
        game.flip(i);
        last = game.flip(j);
      }
      expect(last, FlipResult.completed);
      expect(game.isComplete, isTrue);
      expect(game.moves, 7);
    });
  });

  test('quiz has 3–4 questions with a reaction for every answer', () {
    expect(unfairQuiz.length, inInclusiveRange(3, 4));
    for (final q in unfairQuiz) {
      expect(q.answers.length, q.reactions.length);
      expect(q.answers, hasLength(4));
    }
  });

  test('prize wheel always lands on the mystery reward', () {
    for (var i = 0; i < wheelRewards.length; i++) {
      expect(SpinWheel.segmentAt(SpinWheel.targetRotation(i)), i);
    }
    expect(wheelRewards[mysteryRewardIndex].label, 'Mystery reward');
  });

  test('question is personalised only when a name is set', () {
    expect(
      const ProposalConfig().personalizedQuestion,
      'Will you be my girlfriend? ❤️',
    );
    expect(
      const ProposalConfig(herName: '  ').personalizedQuestion,
      'Will you be my girlfriend? ❤️',
    );
    expect(
      const ProposalConfig(herName: 'Sam').personalizedQuestion,
      'Sam,\nWill you be my girlfriend? ❤️',
    );
  });
}
