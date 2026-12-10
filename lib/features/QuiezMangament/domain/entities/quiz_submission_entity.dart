class QuizSubmissionEntity {
  final String quizId;
  final String studentId;
  final String studentName;

  /// MCQ: رقم الاختيار (int) | المقالي: النص (String)
  final Map<String, Object> answers;

  final int mcqScore;
  final int mcqTotal;
  final int totalPoints;
  final int writtenCount;
  final bool graded;
  final DateTime submittedAt;

  const QuizSubmissionEntity({
    required this.quizId,
    required this.studentId,
    required this.studentName,
    required this.answers,
    required this.mcqScore,
    required this.mcqTotal,
    required this.totalPoints,
    required this.writtenCount,
    required this.graded,
    required this.submittedAt,
  });
}