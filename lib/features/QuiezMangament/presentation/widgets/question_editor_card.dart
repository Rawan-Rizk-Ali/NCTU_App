import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/features/Authentication/presentation/widgets/app_text_fields.dart';

import '../../domain/entities/quiz_question_entity.dart';
import '../models/question_draft.dart';

class QuestionEditorCard extends StatelessWidget {
  final QuestionDraft draft;
  final int number;
  final bool canDelete;
  final VoidCallback onDelete;

  const QuestionEditorCard({
    super.key,
    required this.draft,
    required this.number,
    required this.canDelete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.neutral.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${AppStrings.question} $number',
                  style: AppTextStyles.fieldLabel,
                ),
              ),
              _TypeToggle(draft: draft),
              if (canDelete)
                InkWell(
                  onTap: onDelete,
                  borderRadius: BorderRadius.circular(20),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: AppColors.error,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller: draft.text,
            hint: AppStrings.questionText,
            icon: Icons.help_outline_rounded,
            maxLines: 3,
            textInputAction: TextInputAction.next,
          ),
          ValueListenableBuilder<QuizQuestionType>(
            valueListenable: draft.type,
            builder: (context, type, child) {
              return type == QuizQuestionType.mcq
                  ? _McqOptions(draft: draft)
                  : _WrittenAnswer(draft: draft);
            },
          ),
        ],
      ),
    );
  }
}

class _TypeToggle extends StatelessWidget {
  final QuestionDraft draft;
  const _TypeToggle({required this.draft});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<QuizQuestionType>(
      valueListenable: draft.type,
      builder: (context, type, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _MiniChip(
              label: AppStrings.typeMcq,
              selected: type == QuizQuestionType.mcq,
              onTap: () => draft.type.value = QuizQuestionType.mcq,
            ),
            const SizedBox(width: 6),
            _MiniChip(
              label: AppStrings.typeWritten,
              selected: type == QuizQuestionType.written,
              onTap: () => draft.type.value = QuizQuestionType.written,
            ),
          ],
        );
      },
    );
  }
}

class _MiniChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MiniChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryGreen : AppColors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primaryGreen : AppColors.neutral,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.onPrimary : AppColors.secondaryText,
          ),
        ),
      ),
    );
  }
}

class _McqOptions extends StatelessWidget {
  final QuestionDraft draft;
  const _McqOptions({required this.draft});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        const Text(
          AppStrings.markCorrectHint,
          style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
        ),
        for (var i = 0; i < QuestionDraft.optionCount; i++)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                _CorrectMarker(draft: draft, index: i),
                const SizedBox(width: 6),
                Expanded(
                  child: AppTextField(
                    controller: draft.options[i],
                    hint:
                        '${AppStrings.option} ${String.fromCharCode(65 + i)}',
                    icon: Icons.edit_outlined,
                    textInputAction: TextInputAction.next,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _WrittenAnswer extends StatelessWidget {
  final QuestionDraft draft;
  const _WrittenAnswer({required this.draft});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: AppTextField(
        controller: draft.modelAnswer,
        hint: AppStrings.modelAnswer,
        icon: Icons.fact_check_outlined,
        maxLines: 3,
      ),
    );
  }
}

class _CorrectMarker extends StatelessWidget {
  final QuestionDraft draft;
  final int index;

  const _CorrectMarker({required this.draft, required this.index});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int?>(
      valueListenable: draft.correctIndex,
      builder: (context, selected, child) {
        final isSelected = selected == index;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => draft.correctIndex.value = index,
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? AppColors.primaryGreen
                    : AppColors.transparent,
                border: Border.all(
                  color:
                      isSelected ? AppColors.primaryGreen : AppColors.neutral,
                  width: 1.6,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: AppColors.onPrimary,
                    )
                  : null,
            ),
          ),
        );
      },
    );
  }
}