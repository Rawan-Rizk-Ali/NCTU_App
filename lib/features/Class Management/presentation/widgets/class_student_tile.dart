import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/features/Authentication/domain/entities/student_entity.dart';

class ClassStudentTile extends StatelessWidget {
  final StudentEntity student;
  final bool isRemoving;
  final VoidCallback onRemove;

  const ClassStudentTile({
    super.key,
    required this.student,
    required this.onRemove,
    this.isRemoving = false,
  });

  String get _initial =>
      student.fullName.isEmpty ? '?' : student.fullName[0].toUpperCase();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neutral.withOpacity(0.6)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primaryGreen.withOpacity(0.12),
            child: Text(
              _initial,
              style: const TextStyle(
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  student.universityId,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // ===== زرار المينص =====
          InkResponse(
            onTap: isRemoving ? null : onRemove,
            radius: 22,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.neutral.withOpacity(0.7),
              ),
              child: isRemoving
                  ? const Padding(
                      padding: EdgeInsets.all(7),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.danger,
                      ),
                    )
                  : const Icon(
                      Icons.remove_rounded,
                      size: 16,
                      color: AppColors.primaryText,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}