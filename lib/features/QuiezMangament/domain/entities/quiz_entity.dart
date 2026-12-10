import 'quiz_question_entity.dart';

enum QuizStatus { active, closed }

class QuizEntity {
  final String id;
  final String classId;
  final String title;
  final int durationMinutes;
  final QuizStatus status;
  final List<QuizQuestionEntity> questions;
  final int totalPoints;
  final String teacherId;
  final DateTime? createdAt;

  const QuizEntity({
    required this.id,
    required this.classId,
    required this.title,
    required this.durationMinutes,
    required this.status,
    required this.questions,
    required this.totalPoints,
    required this.teacherId,
    this.createdAt,
  });

  int get questionCount => questions.length;
  bool get isActive => status == QuizStatus.active;
}