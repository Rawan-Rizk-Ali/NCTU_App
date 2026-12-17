
import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/core/routes/app_routes.dart';
import 'package:nctu_app/features/Class%20Management/domain/use_cases/watch_class_usecase.dart';
import 'package:nctu_app/features/Class%20Management/presentation/pages/class_settings_page.dart';
import 'package:nctu_app/features/Sessions/presentation/pages/start_attendance_page.dart';
import 'package:provider/provider.dart';

import 'manage_students_page.dart';
import '../../data/data_sources/classes_remote_data_source.dart';
import '../../data/repositories_impl/classes_repository_impl.dart';
import '../../domain/entities/class_entity.dart';
import '../providers/class_details_provider.dart';
import '../widgets/class_stats_card.dart';
import '../widgets/details_action_tile.dart';
import '../widgets/join_code_card.dart';

class ClassDetailsPage extends StatelessWidget {
  final ClassEntity classEntity;
  final bool isStudent;

  const ClassDetailsPage({
    super.key,
    required this.classEntity,
    this.isStudent = false,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ClassDetailsProvider>(
      create: (_) => ClassDetailsProvider(
        initial: classEntity,
        watchClass: WatchClassUseCase(
          ClassesRepositoryImpl(ClassesRemoteDataSource()),
        ),
      ),
      child: _ClassDetailsView(isStudent: isStudent),
    );
  }
}

class _ClassDetailsView extends StatelessWidget {
  final bool isStudent;

  const _ClassDetailsView({
    required this.isStudent,
  });

  void _goBack(BuildContext context) {
    if (isStudent) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.studentHome,
        (route) => false,
      );
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PopScope(
      canPop: !isStudent,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        if (isStudent) {
          _goBack(context);
        }
      },
      child: Scaffold(
        backgroundColor: colors.screenBackground,
        body: SafeArea(
          child: Selector<ClassDetailsProvider, ClassEntity>(
            selector: (_, p) => p.classEntity,
            builder: (context, c, _) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => _goBack(context),
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20,
                        color: colors.primaryText,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: colors.neutral),
                        ),
                        child: Icon(
                          Icons.menu_book_rounded,
                          color: colors.primaryGreen,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.pageTitle.copyWith(
                                color: colors.primaryText,
                              ),
                            ),
                            if (c.level.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                c.level,
                                style: AppTextStyles.greeting.copyWith(
                                  color: colors.secondaryText,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  JoinCodeCard(
                    code: c.joinCode,
                    className: c.name,
                  ),

                  const SizedBox(height: 14),

                  ClassStatsCard(
                    studentsCount: c.studentsCount,
                    sessionsCount: c.sessionsCount,
                    teacherName: c.teacherName,
                  ),

                  if (c.description.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: colors.neutral.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.description,
                            style: AppTextStyles.fieldLabel.copyWith(
                              color: colors.primaryText,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            c.description,
                            style: AppTextStyles.cardSubtitle.copyWith(
                              color: colors.secondaryText,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 22),

                  DetailsActionTile(
                    icon: Icons.people_alt_outlined,
                    title: AppStrings.manageStudents,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ManageStudentsPage(
                          classEntity: c,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  DetailsActionTile(
                    icon: Icons.settings,
                    title: AppStrings.classSettings,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ClassSettingsPage(
                          classEntity: c,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  DetailsActionTile(
                    icon: Icons.fact_check_outlined,
                    title: AppStrings.startAttendance,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StartAttendancePage(
                          classEntity: c,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  DetailsActionTile(
                    icon: Icons.quiz_outlined,
                    title: AppStrings.createQuiz,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.createQuiz,
                      arguments: c,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
