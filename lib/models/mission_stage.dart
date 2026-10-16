/// The explicit, linear progression of the mission.
enum MissionStage {
  home,
  hearts,
  memory,
  quiz,
  reward,
  reveal,
  proposal,
  moment,
  success;

  /// Stages after the plot twist use the dark, elegant look.
  bool get isFinale => index >= MissionStage.reveal.index;
}

class Reward {
  const Reward(this.label, this.emoji);
  final String label;
  final String emoji;
}

const wheelRewards = <Reward>[
  Reward('Without Coffee', '☕'),
  Reward('Koorkka Upperi', '🍲'),
  Reward('Puma Ballet', '🩰'),
  Reward('Mystery reward', '🎁'),
  Reward('Flowers', '💐'),
];

/// The wheel is a playful prop: it always lands here.
const mysteryRewardIndex = 3;
