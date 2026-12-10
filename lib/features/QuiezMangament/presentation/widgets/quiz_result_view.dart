import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';

import '../../domain/entities/quiz_entity.dart';
import '../../domain/entities/quiz_submission_entity.dart';

class QuizResultView extends StatelessWidget {
  final QuizEntity quiz;
  final QuizSubmissionEntity submission;
  final String className;
  final String buttonLabel;
  final VoidCallback onDone;

  const QuizResultView({
    super.key,
    required this.quiz,
    required this.submission,
    required this.className,
    required this.onDone,
    this.buttonLabel = 'Back to Classes',
  });

  String _time(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
  }

  @override
  Widget build(BuildContext context) {
    final s = submission;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Column(
        children: [
          const Spacer(),
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryGreen.withOpacity(0.12),
            ),
            child: const Icon(
              Icons.fact_check_rounded,
              size: 56,
              color: AppColors.primaryGreen,
            ),
          ),
          const SizedBox(height: 24),
          const Text('Quiz Submitted!', style: AppTextStyles.pageTitle),
          const SizedBox(height: 8),

          if (s.graded && s.mcqTotal > 0)
            Text(
              'Score: ${s.mcqScore} / ${s.mcqTotal}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryGreen,
              ),
            )
          else if (!s.graded)
            const Text(
              'Your answers were saved. Your score will be available soon.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
            )
          else
            const Text(
              'Your answers were saved.',
              style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
            ),

          if (s.writtenCount > 0) ...[
            const SizedBox(height: 6),
            Text(
              '${s.writtenCount} written '
              '${s.writtenCount == 1 ? 'question' : 'questions'} '
              'will be reviewed by your teacher.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.secondaryText,
              ),
            ),
          ],

          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.neutral.withOpacity(0.6)),
            ),
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.menu_book_outlined,
                  label: className,
                  value: quiz.title,
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  icon: Icons.access_time_rounded,
                  label: 'Submission Time',
                  value: _time(s.submittedAt),
                ),
              ],
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: onDone,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                buttonLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryGreen),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}