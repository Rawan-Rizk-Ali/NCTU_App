enum QuizDifficulty { easy, medium, hard }

enum QuizFormat { mcq, written, mixed }

class QuizGenerationRequest {
  final String topic;
  final int questionCount;
  final QuizDifficulty difficulty;
  final QuizFormat format;

  const QuizGenerationRequest({
    required this.topic,
    required this.questionCount,
    required this.difficulty,
    required this.format,
  });
}