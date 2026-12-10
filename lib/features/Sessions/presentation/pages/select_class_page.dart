import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/features/Class%20Management/data/data_sources/classes_remote_data_source.dart';
import 'package:nctu_app/features/Class%20Management/data/repositories_impl/classes_repository_impl.dart';
import 'package:nctu_app/features/Class%20Management/domain/use_cases/watch_my_classes_usecase.dart';
import 'package:nctu_app/features/Class%20Management/presentation/providers/my_classes_provider.dart';
import 'package:nctu_app/features/Class%20Management/presentation/widgets/class_card.dart';
import 'package:provider/provider.dart';

import 'start_attendance_page.dart';

class SelectClassPage extends StatelessWidget {
  const SelectClassPage({super.key});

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
                      children: const [
                        Text('Start Attendance',
                            style: AppTextStyles.pageTitle),
                        SizedBox(height: 4),
                        Text('Choose a class', style: AppTextStyles.greeting),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Expanded(child: _ClassesList()),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClassesList extends StatelessWidget {
  const _ClassesList();

  @override
  Widget build(BuildContext context) {
    return Consumer<MyClassesProvider>(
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
                      foregroundColor: AppColors.primaryGreen),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (p.classes.isEmpty) {
          return const Center(
            child: Text(
              'Create a class first to start attendance',
              style: TextStyle(fontSize: 14, color: AppColors.secondaryText),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          itemCount: p.classes.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, i) {
            final item = p.classes[i];
            return ClassCard(
              key: ValueKey(item.id),
              name: item.name,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StartAttendancePage(classEntity: item),
                ),
              ),
            );
          },
        );
      },
    );
  }
}