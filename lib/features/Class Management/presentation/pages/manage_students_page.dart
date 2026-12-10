import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/features/Authentication/domain/entities/student_entity.dart';
import 'package:provider/provider.dart';

import '../../data/data_sources/classes_remote_data_source.dart';
import '../../data/repositories_impl/classes_repository_impl.dart';
import '../../domain/entities/class_entity.dart';
import '../../domain/use_cases/remove_students_usecase.dart';
import '../../domain/use_cases/watch_class_students_usecase.dart';
import '../providers/manage_students_provider.dart';
import '../widgets/class_student_tile.dart';

class ManageStudentsPage extends StatelessWidget {
  final ClassEntity classEntity;
  const ManageStudentsPage({super.key, required this.classEntity});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ManageStudentsProvider>(
      create: (_) {
        final repo = ClassesRepositoryImpl(ClassesRemoteDataSource());
        return ManageStudentsProvider(
          classId: classEntity.id,
          watchStudents: WatchClassStudentsUseCase(repo),
          removeStudents: RemoveStudentsUseCase(repo),
        );
      },
      child: _ManageStudentsView(className: classEntity.name),
    );
  }
}

class _ManageStudentsView extends StatelessWidget {
  final String className;
  const _ManageStudentsView({required this.className});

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
                      const Text('Manage Students',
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                onChanged: context.read<ManageStudentsProvider>().setQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search student...',
                  hintStyle: const TextStyle(
                      fontSize: 14, color: AppColors.secondaryText),
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppColors.secondaryText),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.6),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: AppColors.primaryGreen.withOpacity(0.2)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.primaryGreen),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Expanded(child: _StudentsList()),
          ],
        ),
      ),
    );
  }
}

class _StudentsList extends StatelessWidget {
  const _StudentsList();

  Future<void> _confirmRemove(
    BuildContext context,
    StudentEntity student,
  ) async {
    final provider = context.read<ManageStudentsProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Remove student?'),
        content: Text('Remove ${student.fullName} from this class?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.secondaryText)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final ok = await provider.removeStudent(student.uid);
    messenger.showSnackBar(
      SnackBar(
        content: Text(ok
            ? 'Student removed'
            : (provider.error ?? 'Something went wrong')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ManageStudentsProvider>(
      builder: (context, p, _) {
        if (p.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryGreen),
          );
        }

        if (p.error != null && p.totalCount == 0) {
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

        if (p.totalCount == 0) {
          return const Center(
            child: Text(
              'No students have joined yet',
              style: TextStyle(fontSize: 14, color: AppColors.secondaryText),
            ),
          );
        }

        final list = p.filtered;
        if (list.isEmpty) {
          return const Center(
            child: Text(
              'No students found',
              style: TextStyle(fontSize: 14, color: AppColors.secondaryText),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final s = list[i];
            return ClassStudentTile(
              key: ValueKey(s.uid),
              student: s,
              isRemoving: p.isRemoving(s.uid),
              onRemove: () => _confirmRemove(context, s),
            );
          },
        );
      },
    );
  }
}