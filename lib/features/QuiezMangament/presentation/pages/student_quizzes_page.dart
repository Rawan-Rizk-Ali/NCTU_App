import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/features/Authentication/presentation/providers/auth_provider.dart';
import 'package:provider/provider.dart';

import '../../data/data_sources/quiz_taking_remote_data_source.dart';
import '../../data/repositories_impl/quiz_taking_repository_impl.dart';
import '../../domain/entities/quiz_entity.dart';
import '../../domain/entities/quiz_submission_entity.dart';
import '../../domain/use_cases/watch_my_submission_usecase.dart';
import '../../domain/use_cases/watch_student_quizzes_usecase.dart';
import '../providers/student_quizzes_provider.dart';
import '../widgets/quiz_result_view.dart';
import 'take_quiz_page.dart';

class StudentQuizzesPage extends StatelessWidget {
  final String classId;
  final String className;

  const StudentQuizzesPage({
    super.key,
    required this.classId,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    final studentId = context.read<AuthProvider>().user!.uid;

    return ChangeNotifierProvider<StudentQuizzesProvider>(
      create: (_) {
        final repo = QuizTakingRepositoryImpl(QuizTakingRemoteDataSource());
        return StudentQuizzesProvider(
          classId: classId,
          studentId: studentId,
          watchQuizzes: WatchStudentQuizzesUseCase(repo),
          watchMine: WatchMySubmissionUseCase(repo),
        );
      },
      child: _QuizzesView(className: className),
    );
  }
}

class _QuizzesView extends StatelessWidget {
  final String className;
  const _QuizzesView({required this.className});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20,
                        color: AppColors.primaryText,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Quizzes', style: AppTextStyles.pageTitle),
                      const SizedBox(height: 4),
                      Text(
                        className,
                        style: AppTextStyles.greeting,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Expanded(child: _QuizzesList(className: className)),
          ],
        ),
      ),
    );
  }
}

class _QuizzesList extends StatelessWidget {
  final String className;
  const _QuizzesList({required this.className});

  @override
  Widget build(BuildContext context) {
    return Consumer<StudentQuizzesProvider>(
      builder: (context, p, _) {
        if (p.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryGreen),
          );
        }

        if (p.error != null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(p.error!, style: AppTextStyles.cardTitle),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: p.retry,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryGreen,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (p.quizzes.isEmpty) {
          return const Center(
            child: Text(
              'No quizzes yet',
              style: TextStyle(fontSize: 14, color: AppColors.secondaryText),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          itemCount: p.quizzes.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, i) {
            final quiz = p.quizzes[i];
            return _QuizCard(
              quiz: quiz,
              submission: p.submissionFor(quiz.id),
              className: className,
            );
          },
        );
      },
    );
  }
}

class _QuizCard extends StatelessWidget {
  final QuizEntity quiz;
  final QuizSubmissionEntity? submission;
  final String className;

  const _QuizCard({
    required this.quiz,
    required this.submission,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    final done = submission != null;
    final closed = quiz.status == QuizStatus.closed;

    final String label;
    final VoidCallback? onTap;
    final bool filled;

    if (done) {
      label = 'View Result';
      filled = false;
      onTap = () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => _QuizResultPage(
                quiz: quiz,
                submission: submission!,
                className: className,
              ),
            ),
          );
    } else if (closed) {
      label = 'Closed';
      filled = false;
      onTap = null;
    } else {
      label = 'Start Quiz';
      filled = true;
      onTap = () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TakeQuizPage(quiz: quiz, className: className),
            ),
          );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.neutral.withOpacity(0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.quiz_outlined,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quiz.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.cardTitle,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${quiz.questions.length} Questions • '
                      '${quiz.durationMinutes} min',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: filled
                ? ElevatedButton(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : OutlinedButton(
                    onPressed: onTap,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: onTap == null
                            ? AppColors.neutral
                            : AppColors.primaryGreen,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: onTap == null
                            ? AppColors.secondaryText
                            : AppColors.primaryGreen,
                        fontSize: 14,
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

class _QuizResultPage extends StatelessWidget {
  final QuizEntity quiz;
  final QuizSubmissionEntity submission;
  final String className;

  const _QuizResultPage({
    required this.quiz,
    required this.submission,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: SafeArea(
        child: QuizResultView(
          quiz: quiz,
          submission: submission,
          className: className,
          buttonLabel: 'Back',
          onDone: () => Navigator.pop(context),
        ),
      ),
    );
  }
}