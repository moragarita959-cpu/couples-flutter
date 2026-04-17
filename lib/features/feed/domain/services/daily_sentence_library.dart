class DailySentence {
  const DailySentence({
    required this.text,
    required this.tags,
  });

  final String text;
  final List<String> tags;
}

class DailySentenceLibrary {
  const DailySentenceLibrary._();

  static const List<String> tags = <String>[
    'All',
    'Sweet',
    'Encourage',
    'Miss',
    'Routine',
  ];

  static const List<DailySentence> sentences = <DailySentence>[
    DailySentence(text: 'Love can be very quiet, but it keeps showing up.', tags: <String>['Sweet', 'Routine']),
    DailySentence(text: 'Today is also a good day to reply gently and stay close.', tags: <String>['Sweet', 'Routine']),
    DailySentence(text: 'A small response can keep a whole day warm.', tags: <String>['Sweet', 'Routine']),
    DailySentence(text: 'Missing you is ordinary now, and that is how I know it is real.', tags: <String>['Miss', 'Sweet']),
    DailySentence(text: 'Let us keep becoming safe places for each other.', tags: <String>['Encourage', 'Sweet']),
    DailySentence(text: 'You do not have to be perfect to be deeply loved.', tags: <String>['Encourage']),
    DailySentence(text: 'Even a busy day can leave one soft minute for love.', tags: <String>['Routine', 'Sweet']),
    DailySentence(text: 'I still want to tell you the tiny things first.', tags: <String>['Miss', 'Routine']),
    DailySentence(text: 'Being remembered in small details is a kind of romance too.', tags: <String>['Sweet']),
    DailySentence(text: 'We are allowed to move slowly and still stay close.', tags: <String>['Encourage']),
    DailySentence(text: 'A good relationship is built in many ordinary evenings.', tags: <String>['Routine']),
    DailySentence(text: 'When I think about home, your name always appears.', tags: <String>['Miss', 'Sweet']),
    DailySentence(text: 'Keep going, there is someone rooting for you with their whole heart.', tags: <String>['Encourage']),
    DailySentence(text: 'Love is also asking whether you ate today.', tags: <String>['Routine', 'Sweet']),
    DailySentence(text: 'If the day was heavy, you can put some of it down here.', tags: <String>['Encourage', 'Miss']),
    DailySentence(text: 'The next little milestone is often built from one more reply.', tags: <String>['Encourage', 'Routine']),
  ];

  static List<DailySentence> byTag(String tag) {
    if (tag == 'All') {
      return sentences;
    }
    return sentences.where((item) => item.tags.contains(tag)).toList();
  }
}
