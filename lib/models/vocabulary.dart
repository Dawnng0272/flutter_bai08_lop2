class Vocabulary {
  final int id;
  final String word;
  final String meaning;
  final DateTime reminderTime;

  Vocabulary({
    required this.id,
    required this.word,
    required this.meaning,
    required this.reminderTime,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'word': word,
        'meaning': meaning,
        'reminderTime': reminderTime.toIso8601String(),
      };

  factory Vocabulary.fromJson(Map<String, dynamic> json) => Vocabulary(
        id: json['id'],
        word: json['word'],
        meaning: json['meaning'],
        reminderTime: DateTime.parse(json['reminderTime']),
      );
}