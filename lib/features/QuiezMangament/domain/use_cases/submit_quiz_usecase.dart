import '../entities/quiz_entity.dart';
import '../entities/quiz_question_entity.dart';
import '../entities/quiz_submission_entity.dart';
import '../repositories/quiz_taking_repository.dart';

class SubmitQuizUseCase {
  final QuizTakingRepository repository;
  const SubmitQuizUseCase(this.repository);

  Future<QuizSubmissionEntity> call({
    required QuizEntity quiz,
    required String studentId,
    required String studentName,
    required Map<String, Object> answers,
  }) async {
    final writtenCount = quiz.questions
        .where((q) => q.type == QuizQuestionType.written)
        .length;

    // 1) تسليم الإجابات (لازم ينجح)
    await repository.submitAnswers(
      quiz: quiz,
      studentId: studentId,
      studentName: studentName,
      answers: answers,
      writtenCount: writtenCount,
    );

    // 2) التصحيح: لو فشل، التسليم يفضل محفوظ والدرجة تتحسب بعدين
    var mcqScore = 0;
    var mcqTotal = 0;
    var graded = false;

    try {
      final key = await repository.getAnswerKey(
        classId: quiz.classId,
        quizId: quiz.id,
      );

      for (final q in quiz.questions) {
        if (q.type != QuizQuestionType.mcq) continue;
        final correct = key[q.id];
        if (correct == null) continue;
        mcqTotal += q.points;
        if (answers[q.id] == correct) mcqScore += q.points;
      }

      await repository.saveScore(
        classId: quiz.classId,
        quizId: quiz.id,
        studentId: studentId,
        mcqScore: mcqScore,
        mcqTotal: mcqTotal,
      );
      graded = true;
    } catch (_) {
      graded = false;
    }

    return QuizSubmissionEntity(
      quizId: quiz.id,
      studentId: studentId,
      studentName: studentName,
      answers: answers,
      mcqScore: mcqScore,
      mcqTotal: mcqTotal,
      totalPoints: quiz.totalPoints,
      writtenCount: writtenCount,
      graded: graded,
      submittedAt: DateTime.now(),
    );
  }
}