import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:provider/provider.dart';

import '../../data/data_sources/quiz_taking_remote_data_source.dart';
import '../../data/repositories_impl/quiz_taking_repository_impl.dart';
import '../../domain/entities/quiz_entity.dart';
import '../../domain/use_cases/watch_student_quizzes_usecase.dart';
import '../providers/class_quizzes_provider.dart';
import 'quiz_results_page.dart';

class ClassQuizzesResultsPage extends StatelessWidget {
  final String classId;
  final String className;

  const ClassQuizzesResultsPage({
    super.key,
    required this.classId,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ClassQuizzesProvider>(
      create: (_) => ClassQuizzesProvider(
        classId: classId,
        watchQuizzes: WatchStudentQuizzesUseCase(
          QuizTakingRepositoryImpl(QuizTakingRemoteDataSource()),
        ),
      ),
      child: Scaffold(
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
                        const Text('Quiz Results',
                            style: AppTextStyles.pageTitle),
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
      ),
    );
  }
}

class _QuizzesList extends StatelessWidget {
  final String className;
  const _QuizzesList({required this.className});

  String _date(DateTime? d) {
    if (d == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ClassQuizzesProvider>(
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
              'No quizzes in this class yet',
              style: TextStyle(fontSize: 14, color: AppColors.secondaryText),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          itemCount: p.quizzes.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final quiz = p.quizzes[i];
            final active = quiz.status == QuizStatus.active;

            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => QuizResultsPage(
                    quiz: quiz,
                    className: className,
                  ),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.neutral.withOpacity(0.6),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.bar_chart_rounded,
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
                          const SizedBox(height: 3),
                          Text(
                            '${quiz.questions.length} Questions • '
                            '${quiz.durationMinutes} min'
                            '${quiz.createdAt == null ? '' : ' • ${_date(quiz.createdAt)}'}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: (active
                                ? AppColors.primaryGreen
                                : AppColors.secondaryText)
                            .withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        active ? 'Active' : 'Closed',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: active
                              ? AppColors.primaryGreen
                              : AppColors.secondaryText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.secondaryText,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}