class QuestionModel {
  final String id;
  final String text;
  final List<String> options;
  final int answerIndex;
  final String category; // reste 'category' pour correspondre à Firestore

  QuestionModel({
    required this.id,
    required this.text,
    required this.options,
    required this.answerIndex,
    required this.category,
  });

  factory QuestionModel.fromMap(String id, Map<String, dynamic> m) {
    return QuestionModel(
      id: id,
      text: m['text'] ?? '',
      options: List<String>.from(m['options'] ?? []),
      answerIndex: m['answerIndex'] ?? 0,
      category: m['category'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'options': options,
      'answerIndex': answerIndex,
      'category': category,
      'createdAt': DateTime.now(),
    };
  }
}
