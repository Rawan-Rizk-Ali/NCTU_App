import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';

class ClassStatsCard extends StatelessWidget {
  final int studentsCount;
  final int sessionsCount;
  final String teacherName;

  const ClassStatsCard({
    super.key,
    required this.studentsCount,
    required this.sessionsCount,
    required this.teacherName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.neutral.withOpacity(0.6)),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _Stat(value: '$studentsCount', label: AppStrings.students),
            const _Divider(),
            _Stat(value: '$sessionsCount', label: AppStrings.sessions),
            const _Divider(),
            _Stat(
              value: teacherName.isEmpty ? AppStrings.notProvided : teacherName,
              label: AppStrings.teacher,
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTextStyles.statValue,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyles.statLabel),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, color: AppColors.neutral.withOpacity(0.7));
}