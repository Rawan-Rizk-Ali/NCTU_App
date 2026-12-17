import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/features/Class%20Management/data/data_sources/classes_remote_data_source.dart';
import 'package:nctu_app/features/Class%20Management/data/repositories_impl/classes_repository_impl.dart';
import 'package:nctu_app/features/Class%20Management/domain/use_cases/watch_my_classes_usecase.dart';
import 'package:nctu_app/features/Class%20Management/presentation/providers/my_classes_provider.dart';
import 'package:nctu_app/features/Class%20Management/presentation/widgets/class_card.dart';
import 'package:nctu_app/features/Class%20Management/presentation/widgets/empty_classes_view.dart';
import 'package:provider/provider.dart';

import 'class_quizzes_results_page.dart';

class SelectClassForResultsPage extends StatelessWidget {
  const SelectClassForResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MyClassesProvider>(
      create: (_) => MyClassesProvider(
        watchMyClasses: WatchMyClassesUseCase(
          ClassesRepositoryImpl(ClassesRemoteDataSource()),
        ),
      ),
      child: Scaffold(
        backgroundColor: AppColors.screenBackground,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerLeft,
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      AppStrings.quizResults,
                      style: AppTextStyles.pageTitle,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Choose a class to see its quiz results',
                      style: AppTextStyles.greeting,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              const Expanded(child: _ClassesBody()),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClassesBody extends StatelessWidget {
  const _ClassesBody();

  @override
  Widget build(BuildContext context) {
    return Consumer<MyClassesProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryGreen),
          );
        }

        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(provider.error!, style: AppTextStyles.cardTitle),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: provider.retry,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryGreen,
                  ),
                  child: const Text(AppStrings.retry),
                ),
              ],
            ),
          );
        }

        if (provider.classes.isEmpty) return const EmptyClassesView();

        final classes = provider.classes;
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          itemCount: classes.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final item = classes[index];
            return ClassCard(
              key: ValueKey(item.id),
              name: item.name,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ClassQuizzesResultsPage(
                    classId: item.id,
                    className: item.name,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}