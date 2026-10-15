import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mission_cupid/app.dart';
import 'package:mission_cupid/config/proposal_config.dart';
import 'package:mission_cupid/models/memory_game.dart';
import 'package:mission_cupid/models/mission_stage.dart';

const seed = 1;

/// Phone-sized surface (iPhone 14-ish logical size).
void usePhone(WidgetTester tester, {Size logical = const Size(390, 844)}) {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = logical * 3;
  addTearDown(tester.view.reset);
}

Future<void> pumpApp(
  WidgetTester tester, {
  MissionStage stage = MissionStage.home,
  ProposalConfig config = const ProposalConfig(),
  Size logical = const Size(390, 844),
}) async {
  usePhone(tester, logical: logical);
  await tester.pumpWidget(
    MissionCupidApp(config: config, initialStage: stage, seed: seed),
  );
  await tester.pump();
}

/// Pumps frames for [total] (the app has looping ambient animations, so
/// `pumpAndSettle` would never settle).
Future<void> pumpFor(
  WidgetTester tester,
  Duration total, {
  Duration step = const Duration(milliseconds: 100),
}) async {
  var elapsed = Duration.zero;
  while (elapsed < total) {
    await tester.pump(step);
    elapsed += step;
  }
}

/// Pumps until [finder] matches something, or fails after [timeout].
Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 60),
}) async {
  var elapsed = Duration.zero;
  const step = Duration(milliseconds: 100);
  while (finder.evaluate().isEmpty) {
    if (elapsed > timeout) {
      fail('Timed out waiting for $finder');
    }
    await tester.pump(step);
    elapsed += step;
  }
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await pumpUntilFound(tester, finder);
  // Wait for any delayed fade-in / resize to finish so the control is on
  // screen and accepts taps.
  var guard = 0;
  while (finder.hitTestable().evaluate().isEmpty) {
    if (guard++ > 300) fail('"$text" never became tappable');
    await tester.ensureVisible(finder.last);
    await tester.pump(const Duration(milliseconds: 100));
  }
  await pumpFor(tester, const Duration(milliseconds: 300));
  await tester.tap(finder.hitTestable().last);
  await tester.pump();
}

const heartEmojis = {'💖', '💗', '💓', '💕', '💛'};

Future<void> playHeartGame(WidgetTester tester) async {
  await tapText(tester, 'GO!');
  final hearts = find.byWidgetPredicate(
    (w) => w is Text && heartEmojis.contains(w.data),
  );
  var guard = 0;
  while (find.text('NEXT LEVEL').evaluate().isEmpty) {
    if (guard++ > 600) fail('Heart game did not finish');
    await tester.pump(const Duration(milliseconds: 100));
    final visible = hearts.hitTestable();
    if (visible.evaluate().isNotEmpty) {
      await tester.tap(visible.first, warnIfMissed: false);
    }
  }
}

Future<void> playMemoryGame(WidgetTester tester) async {
  await pumpUntilFound(tester, find.text('Memory Challenge'));
  await pumpFor(tester, const Duration(milliseconds: 800));
  // Same seed as the app ⇒ same shuffle, so we can solve it perfectly.
  final layout = MemoryGameLogic(random: Random(seed)).cards;
  final seen = <int>{};
  for (var i = 0; i < layout.length; i++) {
    if (seen.contains(i)) continue;
    final j = layout.indexWhere((c) => c.emoji == layout[i].emoji, i + 1);
    seen.addAll([i, j]);
    await tester.tap(find.byKey(ValueKey('card-$i')));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.tap(find.byKey(ValueKey('card-$j')));
    await tester.pump(const Duration(milliseconds: 450));
  }
}

Future<void> playQuiz(WidgetTester tester, {int questions = 4}) async {
  for (var q = 0; q < questions; q++) {
    await pumpUntilFound(tester, find.text('QUESTION ${q + 1} OF $questions'));
    await pumpFor(tester, const Duration(milliseconds: 600));
    await tester.tap(find.text(String.fromCharCode(65 + q % 4)));
    await tester.pump();
    await tapText(tester, q == questions - 1 ? 'SEE RESULTS' : 'NEXT QUESTION');
  }
}
