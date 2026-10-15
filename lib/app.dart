import 'dart:math';

import 'package:flutter/material.dart';

import 'config/proposal_config.dart';
import 'models/mission_stage.dart';
import 'screens/heart_game_screen.dart';
import 'screens/home_screen.dart';
import 'screens/memory_game_screen.dart';
import 'screens/moment_screen.dart';
import 'screens/proposal_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/reveal_screen.dart';
import 'screens/reward_screen.dart';
import 'screens/success_screen.dart';
import 'services/feedback_service.dart';
import 'theme/app_theme.dart';

class MissionCupidApp extends StatelessWidget {
  const MissionCupidApp({
    super.key,
    this.config = missionConfig,
    this.initialStage = MissionStage.home,
    this.seed,
  });

  final ProposalConfig config;
  final MissionStage initialStage;

  /// Fixed seed for deterministic levels (tests); random when null.
  final int? seed;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mission Cupid',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: MissionFlow(
        config: config,
        initialStage: initialStage,
        seed: seed,
      ),
    );
  }
}

/// Owns the mission's progression. Each screen reports completion through a
/// callback and the flow decides what comes next — no route stack, so there
/// is no way to "back" out of the surprise or end up on a dead screen.
class MissionFlow extends StatefulWidget {
  const MissionFlow({
    super.key,
    required this.config,
    this.initialStage = MissionStage.home,
    this.seed,
  });

  final ProposalConfig config;
  final MissionStage initialStage;
  final int? seed;

  @override
  State<MissionFlow> createState() => MissionFlowState();
}

class MissionFlowState extends State<MissionFlow> {
  late MissionStage _stage = widget.initialStage;
  bool _returningToQuestion = false;
  int _run = 0;

  MissionStage get stage => _stage;

  Random? _random() => widget.seed == null ? null : Random(widget.seed);

  void goTo(MissionStage next) {
    if (next == MissionStage.home) {
      feedback.stopMusic();
      _run++;
    }
    setState(() {
      _returningToQuestion =
          _stage == MissionStage.moment && next == MissionStage.proposal;
      _stage = next;
    });
  }

  Widget _screenFor(MissionStage stage) {
    final config = widget.config;
    switch (stage) {
      case MissionStage.home:
        return HomeScreen(onStart: () => goTo(MissionStage.hearts));
      case MissionStage.hearts:
        return HeartGameScreen(
          random: _random(),
          onComplete: () => goTo(MissionStage.memory),
        );
      case MissionStage.memory:
        return MemoryGameScreen(
          random: _random(),
          onComplete: () => goTo(MissionStage.quiz),
        );
      case MissionStage.quiz:
        return QuizScreen(onComplete: () => goTo(MissionStage.reward));
      case MissionStage.reward:
        return RewardScreen(onOpen: () => goTo(MissionStage.reveal));
      case MissionStage.reveal:
        return RevealScreen(
          config: config,
          onContinue: () => goTo(MissionStage.proposal),
        );
      case MissionStage.proposal:
        return ProposalScreen(
          config: config,
          skipIntro: _returningToQuestion,
          onYes: () => goTo(MissionStage.success),
          onNeedMoment: () => goTo(MissionStage.moment),
        );
      case MissionStage.moment:
        return MomentScreen(
          config: config,
          onBack: () => goTo(MissionStage.proposal),
          onYes: () => goTo(MissionStage.success),
        );
      case MissionStage.success:
        return SuccessScreen(
          config: config,
          onReplay: () => goTo(MissionStage.home),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    // The plot twist gets a long, slow fade through black; everything else
    // is a quick, bouncy swap.
    final cinematic = _stage.isFinale;
    return PopScope(
      canPop: false,
      child: ColoredBox(
        color: cinematic ? Palette.night : Palette.ink,
        child: AnimatedSwitcher(
          duration: context.motion(
            Duration(milliseconds: _stage == MissionStage.reveal ? 2200 : 700),
          ),
          switchInCurve: cinematic ? Curves.easeInOut : Curves.easeOutBack,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) {
            if (cinematic) {
              return FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: const Interval(0.35, 1),
                ),
                child: child,
              );
            }
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween(begin: 0.9, end: 1.0).animate(animation),
                child: child,
              ),
            );
          },
          child: KeyedSubtree(
            key: ValueKey('$_run-${_stage.name}'),
            child: _screenFor(_stage),
          ),
        ),
      ),
    );
  }
}
