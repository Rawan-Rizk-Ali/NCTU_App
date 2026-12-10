enum QuizQuestionType { mcq, written }

class QuizQuestionEntity {
  final String id;
  final QuizQuestionType type;
  final String text;

  /// فاضية في الأسئلة المقالية
  final List<String> options;

  /// للـ MCQ فقط، وبتبقى null لما الطالب هو اللي بيقرا
  final int? correctIndex;

  /// للمقالي فقط، وبتبقى null لما الطالب هو اللي بيقرا
  final String? modelAnswer;
  final int points;

  const QuizQuestionEntity({
    required this.id,
    this.type = QuizQuestionType.mcq,
    required this.text,
    this.options = const [],
    this.correctIndex,
    this.modelAnswer,
    this.points = 1,
  });

  bool get isMcq => type == QuizQuestionType.mcq;
}