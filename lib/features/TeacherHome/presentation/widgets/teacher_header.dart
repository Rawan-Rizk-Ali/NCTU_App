
import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';

class TeacherHeader extends StatelessWidget {
  final String greeting;
  final String name;
  final String roleLabel;
  final String gender;
  final ImageProvider? avatar;

  const TeacherHeader({
    super.key,
    required this.greeting,
    required this.name,
    required this.roleLabel,
    required this.gender,
    this.avatar,
  });

  @override
  Widget build(BuildContext context) {
    final isFemale = gender.toLowerCase() == 'female';

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.neutral,
            backgroundImage: avatar,
            child: avatar == null
                ? Icon(
                    isFemale ? Icons.face_3 : Icons.face_6,
                    size: 45,
                    color: AppColors.surface,
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting, style: AppTextStyles.greeting),
              Text(name, style: AppTextStyles.teacherName),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.neutral),
                ),
                child: Text(roleLabel, style: AppTextStyles.badge),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
