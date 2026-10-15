class QuizQuestion {
  const QuizQuestion({
    required this.question,
    required this.answers,
    required this.reactions,
    this.emoji = '🤔',
  });

  final String question;
  final List<String> answers;

  /// One reaction per answer. Every answer is "correct" — that's the joke.
  final List<String> reactions;
  final String emoji;
}

const unfairQuiz = <QuizQuestion>[
  QuizQuestion(
    emoji: '😎',
    question: 'Who is the coolest person alive?',
    answers: [
      'Me.',
      'Also me.',
      'The person who made this game.',
      'Obviously the developer. 🙄',
    ],
    reactions: [
      'Correct! Wait… you meant you, didn\'t you. Still correct.',
      'Also correct. Suspiciously correct.',
      'CORRECT. The developer is blushing.',
      'The eye-roll was unnecessary. But correct.',
    ],
  ),
  QuizQuestion(
    emoji: '😱',
    question: 'What happens if you lose this game?',
    answers: [
      'Nothing.',
      'Absolutely nothing.',
      'The developer cries.',
      'All of the above.',
    ],
    reactions: [
      'Correct. Nothing happens. Relax. 😌',
      'Absolutely correct. Zero consequences.',
      'Correct, but he\'d cry quietly. In a dignified way.',
      'Big brain answer. All of the above is always right.',
    ],
  ),
  QuizQuestion(
    emoji: '⏳',
    question: 'How long did it take to build this game?',
    answers: [
      'Five minutes, tops.',
      'Way too long.',
      'Don\'t ask.',
      'He should probably go outside more.',
    ],
    reactions: [
      'Hah. Five minutes. Sure. (It was not five minutes.)',
      'Correct. Embarrassingly correct.',
      'Wise. Some questions are better left unanswered.',
      'Rude. Accurate, but rude. ☀️',
    ],
  ),
  QuizQuestion(
    emoji: '🧠',
    question: 'Pick the correct answer.',
    answers: [
      'This one.',
      'No, this one.',
      'Definitely not this one.',
      'Every answer is correct today.',
    ],
    reactions: [
      'Correct!',
      'Also correct! You\'re on fire. 🔥',
      'It said "definitely not"… and yet: correct.',
      'You\'ve figured out the system. Correct.',
    ],
  ),
];
