import 'package:flutter/widgets.dart';

import '../../domain/entities/quiz_question_entity.dart';

class QuestionDraft {
  static const int optionCount = 4;
  static int _nextId = 0;

  final int id = _nextId++;
  final TextEditingController text = TextEditingController();
  final List<TextEditingController> options = List.generate(
    optionCount,
    (_) => TextEditingController(),
    growable: false,
  );
  final TextEditingController modelAnswer = TextEditingController();
  final ValueNotifier<int?> correctIndex = ValueNotifier<int?>(null);
  final ValueNotifier<QuizQuestionType> type;

  QuestionDraft({QuizQuestionType type = QuizQuestionType.mcq})
      : type = ValueNotifier<QuizQuestionType>(type);

  /// سؤال متعبّي (جاي من الـ AI)
  factory QuestionDraft.fromEntity(QuizQuestionEntity q) {
    final draft = QuestionDraft(type: q.type);
    draft.text.text = q.text;
    draft.modelAnswer.text = q.modelAnswer ?? '';

    for (var i = 0; i < optionCount && i < q.options.length; i++) {
      draft.options[i].text = q.options[i];
    }

    final correct = q.correctIndex;
    if (correct != null && correct >= 0 && correct < optionCount) {
      draft.correctIndex.value = correct;
    }
    return draft;
  }

  QuizQuestionEntity toEntity() {
    final isMcq = type.value == QuizQuestionType.mcq;

    return QuizQuestionEntity(
      id: '',
      type: type.value,
      text: text.text,
      options: isMcq
          ? options.map((c) => c.text).toList(growable: false)
          : const [],
      correctIndex: isMcq ? correctIndex.value : null,
      modelAnswer: isMcq ? null : modelAnswer.text.trim(),
      points: isMcq ? 1 : 2,
    );
  }

  void dispose() {
    text.dispose();
    modelAnswer.dispose();
    for (final option in options) {
      option.dispose();
    }
    correctIndex.dispose();
    type.dispose();
  }
}