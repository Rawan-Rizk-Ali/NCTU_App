
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/routes/app_routes.dart';
import 'package:nctu_app/l10n/app_localizations.dart';

import 'package:nctu_app/features/Class%20Management/domain/entities/class_entity.dart';

import '../providers/student_classes_provider.dart';

class StudentClassesPage extends StatelessWidget {
  const StudentClassesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StudentClassesProvider(),
      child: const _StudentClassesView(),
    );
  }
}

class _StudentClassesView extends StatelessWidget {
  const _StudentClassesView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.screenBackground,

      appBar: AppBar(
        backgroundColor: colors.screenBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(
          color: colors.primaryText,
        ),
        title: Text(
          l10n.myClasses,
          style: TextStyle(
            color: colors.primaryText,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: Consumer<StudentClassesProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return Center(
              child: CircularProgressIndicator(
                color: colors.primaryGreen,
              ),
            );
          }

          if (provider.errorMessage != null) {
            return _buildError(context, provider);
          }

          return RefreshIndicator(
            color: colors.primaryGreen,
            onRefresh: provider.refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                20,
                18,
                20,
                100,
              ),
              children: [
                Text(
                  l10n.yourEnrolledClasses,
                  style: TextStyle(
                    color: colors.primaryText,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  l10n.allCoursesInOnePlace,
                  style: TextStyle(
                    color: colors.secondaryText,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 24),

                if (provider.classes.isEmpty)
                  const _EmptyClassesView()
                else
                  ...provider.classes.map(
                    (classEntity) => Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: _ClassCard(
                        classEntity: classEntity,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.studentClassDetails,
                            arguments: classEntity,
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(
            context,
            AppRoutes.joinClass,
          );
        },
        backgroundColor: colors.primaryGreen,
        foregroundColor: colors.onPrimary,
        elevation: 2,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.joinNewClass),
      ),
    );
  }

  Widget _buildError(
    BuildContext context,
    StudentClassesProvider provider,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: colors.secondaryText,
            ),

            const SizedBox(height: 15),

            Text(
              provider.errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.primaryText,
              ),
            ),

            const SizedBox(height: 18),

            ElevatedButton(
              onPressed: provider.refresh,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primaryGreen,
                foregroundColor: colors.onPrimary,
              ),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyClassesView extends StatelessWidget {
  const _EmptyClassesView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 65),
      child: Column(
        children: [
          Container(
            width: 105,
            height: 105,
            decoration: BoxDecoration(
              color: colors.iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.school_outlined,
              size: 55,
              color: colors.primaryGreen,
            ),
          ),

          const SizedBox(height: 22),

          Text(
            l10n.noClassesYet,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              color: colors.primaryText,
            ),
          ),

          const SizedBox(height: 9),

          Text(
            l10n.haveNotJoinedClasses,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: colors.secondaryText,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            l10n.joinUsingCode,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: colors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  final ClassEntity classEntity;
  final VoidCallback onTap;

  const _ClassCard({
    required this.classEntity,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colors.neutral.withOpacity(0.45),
            ),
            boxShadow: [
              BoxShadow(
                color: colors.primaryText.withOpacity(0.035),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 49,
                    height: 49,
                    decoration: BoxDecoration(
                      color: colors.iconBackground,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.menu_book_rounded,
                      color: colors.primaryGreen,
                      size: 26,
                    ),
                  ),

                  const Spacer(),

                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 15,
                    color: colors.secondaryText,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Text(
                classEntity.name,
                style: TextStyle(
                  color: colors.primaryText,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                classEntity.level,
                style: TextStyle(
                  color: colors.secondaryText,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 14),

              Divider(
                color: colors.neutral.withOpacity(0.45),
                height: 1,
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Icon(
                    Icons.person_outline_rounded,
                    size: 17,
                    color: colors.primaryGreen,
                  ),

                  const SizedBox(width: 6),

                  Expanded(
                    child: Text(
                      classEntity.teacherName.isEmpty
                          ? l10n.teacherName
                          : classEntity.teacherName,
                      style: TextStyle(
                        color: colors.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ),

                  Text(
                    '${classEntity.sessionsCount} ${l10n.sessions}',
                    style: TextStyle(
                      color: colors.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
