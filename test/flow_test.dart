import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mission_cupid/config/proposal_config.dart';
import 'package:mission_cupid/models/mission_stage.dart';

import 'helpers.dart';

const _question = 'Will you be my girlfriend? ❤️';

Future<void> _waitForQuestion(WidgetTester tester) async {
  await pumpUntilFound(tester, find.text(_question));
  await pumpUntilFound(tester, find.text('YES, ABSOLUTELY ❤️'));
}

void main() {
  testWidgets('home screen is playful and gives nothing away', (tester) async {
    await pumpApp(tester);
    expect(find.text('Mission Cupid 🎮'), findsOneWidget);
    expect(
      find.text(
        'I made something stupid. You have 3 minutes to prove '
        'you\'re smarter than me.',
      ),
      findsOneWidget,
    );
    expect(find.text('START MISSION'), findsOneWidget);
    expect(find.textContaining('girlfriend'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('heart game: score to the target and advance', (tester) async {
    await pumpApp(tester, stage: MissionStage.hearts);
    expect(find.text('Catch the Hearts'), findsOneWidget);
    await playHeartGame(tester);
    expect(
      find.text('Okay, okay. You can tap a screen. Impressive. 😭'),
      findsOneWidget,
    );
    await tapText(tester, 'NEXT LEVEL');
    await pumpUntilFound(tester, find.text('Memory Challenge'));
  });

  testWidgets('heart game: time up offers a retry, never a dead end', (
    tester,
  ) async {
    await pumpApp(tester, stage: MissionStage.hearts);
    await tapText(tester, 'GO!');
    await pumpFor(tester, const Duration(seconds: 31));
    expect(find.text('TRY AGAIN'), findsOneWidget);
    await tester.tap(find.text('TRY AGAIN'));
    await tester.pump();
    expect(find.text('TRY AGAIN'), findsNothing);
    expect(find.text('HEARTS 0 / 12'), findsOneWidget);
  });

  testWidgets('memory game: match all pairs, then the cryptic message', (
    tester,
  ) async {
    await pumpApp(tester, stage: MissionStage.memory);
    await playMemoryGame(tester);
    await pumpUntilFound(
      tester,
      find.text(
        'Your memory is actually pretty good. This information will '
        'be useful later. 👀',
      ),
    );
    expect(find.text('Finished in 6 moves'), findsOneWidget);
    await tapText(tester, 'NEXT LEVEL');
    await pumpUntilFound(tester, find.text('The Completely Unfair Quiz'));
  });

  testWidgets('quiz: every answer is right and it ends with CONTINUE', (
    tester,
  ) async {
    await pumpApp(tester, stage: MissionStage.quiz);
    expect(find.text('Who is the coolest person alive?'), findsOneWidget);
    await playQuiz(tester);
    await pumpUntilFound(
      tester,
      find.text(
        'Congratulations. You have successfully wasted your time '
        'with a software engineer.',
      ),
    );
    await tapText(tester, 'CONTINUE');
    await pumpUntilFound(tester, find.text('SPIN!'));
  });

  testWidgets(
    'reward: wheel lands on the mystery reward, then gets suspicious',
    (tester) async {
      await pumpApp(tester, stage: MissionStage.reward);
      await tapText(tester, 'SPIN!');
      await pumpUntilFound(tester, find.text('MYSTERY REWARD 🎁'));
      await pumpUntilFound(
        tester,
        find.text('Wait… why is this taking so long to load?'),
      );
      await pumpUntilFound(
        tester,
        find.text('Something is wrong. The developer is acting suspicious.'),
      );
      await tapText(tester, 'OPEN YOUR REWARD');
      await pumpUntilFound(tester, find.text('Okay… jokes aside.'));
    },
  );

  testWidgets('reveal: lines appear one at a time and wait for a tap', (
    tester,
  ) async {
    await pumpApp(tester, stage: MissionStage.reveal);
    const lines = [
      'Okay… jokes aside.',
      'I\'ve been planning this for a while.',
      'I could have just sent you a message.',
      'But apparently, I decided to build an entire application instead.',
      'Because there\'s something I\'ve wanted to tell you.',
    ];
    for (final line in lines) {
      await pumpUntilFound(tester, find.text(line));
    }
    // Tapping early does nothing; after the last line the hint shows up.
    await pumpFor(tester, const Duration(seconds: 3));
    expect(find.text('tap anywhere'), findsOneWidget);
    await tester.tapAt(const Offset(195, 400));
    await tester.pump();
    await pumpUntilFound(
      tester,
      find.text('Out of all the things I\'ve built…'),
    );
  });

  testWidgets('reveal ignores taps before the story is finished', (
    tester,
  ) async {
    await pumpApp(tester, stage: MissionStage.reveal);
    await pumpUntilFound(tester, find.text('Okay… jokes aside.'));
    await tester.tapAt(const Offset(195, 400));
    await pumpFor(tester, const Duration(seconds: 3));
    expect(find.text('Out of all the things I\'ve built…'), findsNothing);
  });

  testWidgets('proposal: YES leads to the success screen', (tester) async {
    await pumpApp(tester, stage: MissionStage.proposal);
    for (final line in [
      'Out of all the things I\'ve built…',
      'You\'re the one thing I can\'t stop thinking about.',
      'So, I have one very important question…',
    ]) {
      await pumpUntilFound(tester, find.text(line));
    }
    await _waitForQuestion(tester);
    await tapText(tester, 'YES, ABSOLUTELY ❤️');
    for (final line in [
      'WAIT… SHE SAID YES?! 😭❤️',
      'Mission Cupid: SUCCESS.',
      'New achievement unlocked: Her boyfriend.',
      'I promise to make you laugh, support you, annoy you just enough, and '
          'keep choosing you every day.',
      'Made with ❤️, an unreasonable amount of code, and a very nervous '
          'developer.',
    ]) {
      expect(find.text(line), findsOneWidget);
    }
    await pumpFor(tester, const Duration(seconds: 8));
    expect(tester.takeException(), isNull);
  });

  testWidgets('proposal: I NEED A MOMENT is gentle and YES stays available', (
    tester,
  ) async {
    await pumpApp(tester, stage: MissionStage.proposal);
    await _waitForQuestion(tester);
    await tapText(tester, 'I NEED A MOMENT 🥹');
    await pumpUntilFound(tester, find.text('No pressure. Take your time. ❤️'));
    await pumpFor(tester, const Duration(seconds: 1));
    expect(
      find.text(
        'Whatever your answer, I\'m glad I got to tell you how I '
        'feel.',
      ),
      findsOneWidget,
    );
    expect(find.text('YES, ABSOLUTELY ❤️'), findsOneWidget);
    // No countdown or timeout: still here much later.
    await pumpFor(
      tester,
      const Duration(seconds: 30),
      step: const Duration(milliseconds: 500),
    );
    expect(find.text('No pressure. Take your time. ❤️'), findsOneWidget);

    await tapText(tester, 'BACK TO THE QUESTION');
    // Straight back to the question, no replayed intro.
    await pumpUntilFound(
      tester,
      find.text(_question),
      timeout: const Duration(seconds: 3),
    );
    await tapText(tester, 'I NEED A MOMENT 🥹');
    await tapText(tester, 'YES, ABSOLUTELY ❤️');
    await pumpUntilFound(tester, find.text('WAIT… SHE SAID YES?! 😭❤️'));
  });

  testWidgets('personalisation flows into reveal, proposal and success', (
    tester,
  ) async {
    await pumpApp(
      tester,
      stage: MissionStage.reveal,
      config: const ProposalConfig(
        herName: 'Sam',
        myName: 'Alex',
        sharedMemories: ['That rainy day at the bookshop.'],
        photos: ['assets/images/does_not_exist.jpg'],
        accentColor: Color(0xFF9AD0EC),
      ),
    );
    await pumpUntilFound(tester, find.text('That rainy day at the bookshop.'));
    await pumpUntilFound(tester, find.text('tap anywhere'));
    await pumpFor(tester, const Duration(seconds: 2));
    await tester.tapAt(const Offset(195, 400));
    await pumpUntilFound(tester, find.text('Sam,\n$_question'));
    await tapText(tester, 'YES, ABSOLUTELY ❤️');
    await pumpUntilFound(tester, find.text('— Alex'));
    await pumpFor(tester, const Duration(seconds: 3));
    expect(tester.takeException(), isNull, reason: 'missing photo is skipped');
  });

  testWidgets(
    'full mission: home → 4 levels → reveal → proposal → success → replay',
    (tester) async {
      await pumpApp(tester);
      await tapText(tester, 'START MISSION');

      await playHeartGame(tester);
      await tapText(tester, 'NEXT LEVEL');

      await playMemoryGame(tester);
      await tapText(tester, 'NEXT LEVEL');

      await playQuiz(tester);
      await tapText(tester, 'CONTINUE');

      expect(
        find.textContaining('girlfriend'),
        findsNothing,
        reason: 'surprise must not leak before the reveal',
      );
      await tapText(tester, 'SPIN!');
      await tapText(tester, 'OPEN YOUR REWARD');

      await pumpUntilFound(tester, find.text('tap anywhere'));
      await pumpFor(tester, const Duration(seconds: 2));
      await tester.tapAt(const Offset(195, 400));

      await _waitForQuestion(tester);
      await tapText(tester, 'YES, ABSOLUTELY ❤️');
      await pumpUntilFound(tester, find.text('Mission Cupid: SUCCESS.'));

      await tapText(tester, 'Play again');
      await pumpUntilFound(tester, find.text('START MISSION'));
      expect(tester.takeException(), isNull);
    },
  );

  for (final stage in MissionStage.values) {
    testWidgets('small phone (320×568) has no overflow: ${stage.name}', (
      tester,
    ) async {
      await pumpApp(tester, stage: stage, logical: const Size(320, 568));
      await pumpFor(
        tester,
        const Duration(seconds: 12),
        step: const Duration(milliseconds: 200),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
