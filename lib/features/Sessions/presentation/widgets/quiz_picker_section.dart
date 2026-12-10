import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:provider/provider.dart';

import '../providers/start_attendance_provider.dart';

class QuizPickerSection extends StatelessWidget {
  const QuizPickerSection({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<StartAttendanceProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(AppStrings.chooseQuiz, style: AppTextStyles.fieldLabel),
        const SizedBox(height: 8),
        if (p.quizzesLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primaryGreen,
                ),
              ),
            ),
          )
        else if (p.quizzesError != null)
          Text(
            p.quizzesError!,
            style: const TextStyle(fontSize: 12, color: AppColors.error),
          )
        else if (p.quizzes.isEmpty)
          const Text(
            AppStrings.noQuizzesYet,
            style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
          )
        else
          for (final quiz in p.quizzes)
            _QuizTile(
              title: quiz.title,
              details: '${quiz.questionCount} questions • '
                  '${quiz.durationMinutes} min',
              selected: quiz.id == p.selectedQuizId,
              onTap: () => p.selectQuiz(quiz.id),
            ),
      ],
    );
  }
}

class _QuizTile extends StatelessWidget {
  final String title;
  final String details;
  final bool selected;
  final VoidCallback onTap;

  const _QuizTile({
    required this.title,
    required this.details,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.iconBackground : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primaryGreen : AppColors.neutral,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    details,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? AppColors.primaryGreen : AppColors.neutral,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}