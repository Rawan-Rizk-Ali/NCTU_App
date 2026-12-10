
import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/features/Authentication/presentation/pages/student_sign_up_screen.dart';
import 'package:nctu_app/features/Authentication/presentation/pages/teacher_sign_up_screen.dart';


class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const SizedBox(height: 55),

              // Logo
              const Icon(
                Icons.school,
                size: 80,
                color: AppColors.primaryGreen,
              ),
              const SizedBox(height: 35),
              const Text(
                'Choose Your Role',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Select how you want to use the app',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.secondaryText,
                ),
              ),

              const SizedBox(height: 45),

              // Teacher Card
              _RoleCard(
                icon: Icons.person_outline,
                title: 'Teacher',
                description:
                    'Manage classes, start sessions, view results',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TeacherSignUpScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 33),

              // Student Card
              _RoleCard(
                icon: Icons.school_outlined,
                title: 'Student',
                description:
                    'Join classes, punch in, answer quizzes',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StudentSignUpScreen(),
                    ),
                  );
                },
              ),

              const Spacer(),

              Icon(
                Icons.local_florist_outlined,
                size: 75,
                color: AppColors.primaryGreen.withOpacity(0.15),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF7EF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFDCD5C5),
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 70,
              width: 55,
              decoration: BoxDecoration(
                color: const Color(0xFFEAE5D8),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                size: 30,
                color: AppColors.primaryGreen,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryText,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 17,
              color: AppColors.primaryGreen,
            ),
          ],
        ),
      ),
    );
  }
}
