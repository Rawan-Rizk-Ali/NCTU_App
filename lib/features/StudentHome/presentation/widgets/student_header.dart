
import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';

class StudentHeader extends StatelessWidget {
  final String studentName;

  const StudentHeader({
    super.key,
    required this.studentName,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final trimmed = studentName.trim();
    final initial = trimmed.isEmpty ? null : trimmed[0].toUpperCase();

    return Row(
      children: [
        // Avatar with soft ring
        Container(
          width: 78,
          height: 78,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: colors.primaryGreen.withOpacity(0.22),
              width: 1,
            ),
          ),
          child: Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFFE9D6),
                  Color(0xFFFFCFA6),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: initial == null
                ? Icon(
                    Icons.person_rounded,
                    size: 32,
                    color: colors.primaryText.withOpacity(0.5),
                  )
                : Text(
                    initial,
                    style: TextStyle(
                      color: colors.primaryText.withOpacity(0.5),
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),

        const SizedBox(width: 18),

        // Greeting + name
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${AppStrings.hello} 🌿',
                style: TextStyle(
                  fontSize: 12,
                  color: colors.secondaryText,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                studentName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: colors.primaryText,
                ),
              ),

              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: colors.primaryGreen.withOpacity(0.09),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  AppStrings.student,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
