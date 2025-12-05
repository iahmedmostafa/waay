class Question {
  final int id;
  final String text;
  final String? questionImage;
  final List<String>? optionImages;
  final List<String> options;
  final int correctIndex;
  final bool isImageQuestion;

  Question({
    required this.id,
    required this.text,
    this.questionImage,
    this.optionImages,
    required this.options,
    required this.correctIndex,
    required this.isImageQuestion,
  });
}



class QuizResult {
  final int? id;
  final int score;
  final int totalQuestions;
  final String date;
  final String status;
  final List<int> answers;
  final int? userId;

  QuizResult({
    this.id,
    required this.score,
    required this.totalQuestions,
    required this.date,
    required this.status,
    required this.answers,
    this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'score': score,
      'totalQuestions': totalQuestions,
      'date': date,
      'status': status,
      'answers': answers.join(','),
      'user_id': userId,
    };
  }

  factory QuizResult.fromMap(Map<String, dynamic> map) {
    return QuizResult(
      id: map['id'],
      score: map['score'],
      totalQuestions: map['totalQuestions'],
      date: map['date'],
      status: map['status'],
      answers: (map['answers'] as String)
          .split(',')
          .map((e) => int.parse(e))
          .toList(),
      userId: map['user_id'],
    );
  }
}

