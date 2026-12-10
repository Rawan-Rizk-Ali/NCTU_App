import '../../domain/entities/quiz_question_entity.dart';

class QuizQuestionModel extends QuizQuestionEntity {
  const QuizQuestionModel({
    required super.id,
    super.type,
    required super.text,
    super.options,
    super.correctIndex,
    super.modelAnswer,
    super.points,
  });

  factory QuizQuestionModel.fromMap(Map<String, dynamic> map) {
    return QuizQuestionModel(
      id: map['id'] as String? ?? '',
      type: map['type'] == 'written'
          ? QuizQuestionType.written
          : QuizQuestionType.mcq,
      text: map['text'] as String? ?? '',
      options: List<String>.from(map['options'] ?? const <String>[]),
      points: (map['points'] as num?)?.toInt() ?? 1,
    );
  }

  /// بتدّي السؤال id ثابت حسب ترتيبه (q1, q2, ...)
  factory QuizQuestionModel.fromEntity(QuizQuestionEntity e, int position) {
    return QuizQuestionModel(
      id: 'q${position + 1}',
      type: e.type,
      text: e.text.trim(),
      options: e.isMcq
          ? e.options.map((o) => o.trim()).toList(growable: false)
          : const [],
      correctIndex: e.isMcq ? e.correctIndex : null,
      modelAnswer: e.isMcq ? null : (e.modelAnswer ?? '').trim(),
      points: e.points,
    );
  }

  /// الشكل اللي بيتخزن مع الكويز، من غير أي إجابات صح
  Map<String, dynamic> toPublicMap() {
    return {
      'id': id,
      'type': isMcq ? 'mcq' : 'written',
      'text': text,
      'options': options,
      'points': points,
    };
  }
}