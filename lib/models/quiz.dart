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
    question: 'Ninak ariyinne vech araan coolest dude?',
    answers: [
      'Njn.',
      'Njn thanne.',
      'E game indakkiye aal',
      'Ansu Fati',
    ],
    reactions: [
      'Correct! Wait… inj udheshiche ninne aano enne aano? 🤔',
      'Also correct. Udheshiche ninne aano enne aano? 🤔',
      'CORRECT. Njn oru killadi thanne',
      'Wrong Answer 🙈',
    ],
  ),
  QuizQuestion(
    emoji: '😱',
    question: 'E game thottal nth sambavikkm?',
    answers: [
      'Nothing.',
      'Absolutely Nothing.',
      'Game indakiye aal karaym',
      'All of the above.',
    ],
    reactions: [
      'Enki veshmaavm 😭 ',
      'Enki veshmaavm 😭 ',
      'Correct, oru kadal full karayum 😭 ',
      'Big brain. Ansu eppalm correct aan 😌',
    ],
  ),
  QuizQuestion(
    emoji: '⏳',
    question: 'E game indakkan ethre time edth?',
    answers: [
      '5 minutes, max.',
      'Kore neram',
      'Kore divso',
      'Indakiye aalk korach porathokke povva',
    ],
    reactions: [
      'Hah. Five minutes. Pinne... 😒',
      'Correct. Athre okke time mathee enikk 😌',
      'Good. Nalla kashtam aan 😑',
      'Wrong Answer, njn eppalm poratha? 😒',
    ],
  ),
  QuizQuestion(
    emoji: '🧠',
    question: 'Ithil correct answer eatha?',
    answers: [
      'Ith aano?',
      'Chelappo ithayrkkm',
      'Ith ayrkoola orappa',
      'Inn ella answerm correct aano?',
    ],
    reactions: [
      'Ith aan 💁🏽',
      'Ith aan Chelappo 💁🏽',
      'Ayrkoola paranjille 😒',
      'Eppalm ellam sheri avanamenn illa 😉',
    ],
  ),
];
