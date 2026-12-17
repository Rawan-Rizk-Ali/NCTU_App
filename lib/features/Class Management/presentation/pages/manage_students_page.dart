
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

  const ManageStudentsPage({
    super.key,
    required this.classEntity,
  });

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
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.screenBackground,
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
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20,
                        color: colors.primaryText,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Manage Students',
                        style: AppTextStyles.pageTitle.copyWith(
                          color: colors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        className,
                        style: AppTextStyles.greeting.copyWith(
                          color: colors.secondaryText,
                        ),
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
                style: TextStyle(color: colors.primaryText),
                decoration: InputDecoration(
                  hintText: 'Search student...',
                  hintStyle: TextStyle(
                    fontSize: 14,
                    color: colors.secondaryText,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: colors.secondaryText,
                  ),
                  filled: true,
                  fillColor: colors.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: colors.neutral,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: colors.primaryGreen,
                    ),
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
    final colors = context.colors;
    final provider = context.read<ManageStudentsProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: Text(
          'Remove student?',
          style: TextStyle(color: colors.primaryText),
        ),
        content: Text(
          'Remove ${student.fullName} from this class?',
          style: TextStyle(color: colors.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Cancel',
              style: TextStyle(color: colors.secondaryText),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Remove',
              style: TextStyle(color: colors.danger),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final ok = await provider.removeStudent(student.uid);

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Student removed'
              : (provider.error ?? 'Something went wrong'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Consumer<ManageStudentsProvider>(
      builder: (context, p, _) {
        if (p.isLoading) {
          return Center(
            child: CircularProgressIndicator(
              color: colors.primaryGreen,
            ),
          );
        }

        if (p.error != null && p.totalCount == 0) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  p.error!,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: colors.primaryText,
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: p.retry,
                  style: TextButton.styleFrom(
                    foregroundColor: colors.primaryGreen,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (p.totalCount == 0) {
          return Center(
            child: Text(
              'No students have joined yet',
              style: TextStyle(
                fontSize: 14,
                color: colors.secondaryText,
              ),
            ),
          );
        }

        final list = p.filtered;

        if (list.isEmpty) {
          return Center(
            child: Text(
              'No students found',
              style: TextStyle(
                fontSize: 14,
                color: colors.secondaryText,
              ),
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
