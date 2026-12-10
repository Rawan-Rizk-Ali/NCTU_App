
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/routes/app_routes.dart';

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
    return Scaffold(
      backgroundColor: AppColors.screenBackground,

      appBar: AppBar(
        backgroundColor: AppColors.screenBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(
          color: AppColors.primaryText,
        ),
        title: const Text(
          'My Classes',
          style: TextStyle(
            color: AppColors.primaryText,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: Consumer<StudentClassesProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryGreen,
              ),
            );
          }

          if (provider.errorMessage != null) {
            return _buildError(context, provider);
          }

          return RefreshIndicator(
            color: AppColors.primaryGreen,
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
                const Text(
                  'Your Enrolled Classes',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'All your courses in one place.',
                  style: TextStyle(
                    color: AppColors.secondaryText,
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
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: AppColors.surface,
        elevation: 2,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Join New Class'),
      ),
    );
  }

  Widget _buildError(
    BuildContext context,
    StudentClassesProvider provider,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: AppColors.secondaryText,
            ),
            const SizedBox(height: 15),
            Text(
              provider.errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: provider.refresh,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: AppColors.surface,
              ),
              child: const Text('Try Again'),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 65),
      child: Column(
        children: [
          Container(
            width: 105,
            height: 105,
            decoration: const BoxDecoration(
              color: AppColors.iconBackground,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.school_outlined,
              size: 55,
              color: AppColors.primaryGreen,
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'No Classes Yet',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),

          const SizedBox(height: 9),

          const Text(
            'You have not joined any classes yet.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.secondaryText,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Join a class using the code provided by your doctor.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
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
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.neutral.withOpacity(0.45),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryText.withOpacity(0.035),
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
                      color: AppColors.iconBackground,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: AppColors.primaryGreen,
                      size: 26,
                    ),
                  ),

                  const Spacer(),

                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 15,
                    color: AppColors.secondaryText,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Text(
                classEntity.name,
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                classEntity.level,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 14),

              Divider(
                color: AppColors.neutral.withOpacity(0.45),
                height: 1,
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  const Icon(
                    Icons.person_outline_rounded,
                    size: 17,
                    color: AppColors.primaryGreen,
                  ),

                  const SizedBox(width: 6),

                  Expanded(
                    child: Text(
                      classEntity.teacherName.isEmpty
                          ? 'Teacher'
                          : classEntity.teacherName,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ),

                  Text(
                    '${classEntity.sessionsCount} Sessions',
                    style: const TextStyle(
                      color: AppColors.secondaryText,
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
