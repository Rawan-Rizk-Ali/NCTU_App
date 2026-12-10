import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/quiz_entity.dart';
import 'quiz_question_model.dart';

class QuizModel extends QuizEntity {
  const QuizModel({
    required super.id,
    required super.classId,
    required super.title,
    required super.durationMinutes,
    required super.status,
    required super.questions,
    required super.totalPoints,
    required super.teacherId,
    super.createdAt,
  });

  factory QuizModel.fromMap(
    String id,
    String classId,
    Map<String, dynamic> map,
  ) {
    final questions = (map['questions'] as List<dynamic>? ?? const [])
        .map((q) => QuizQuestionModel.fromMap(Map<String, dynamic>.from(q as Map)))
        .toList(growable: false);

    return QuizModel(
      id: id,
      classId: classId,
      title: map['title'] as String? ?? '',
      durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 0,
      status: map['status'] == 'closed' ? QuizStatus.closed : QuizStatus.active,
      questions: questions,
      totalPoints: (map['totalPoints'] as num?)?.toInt() ??
          questions.fold<int>(0, (sum, q) => sum + q.points),
      teacherId: map['teacherId'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}