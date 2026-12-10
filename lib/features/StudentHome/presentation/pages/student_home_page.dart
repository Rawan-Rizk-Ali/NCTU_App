
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/routes/app_routes.dart';

import 'package:nctu_app/features/Authentication/domain/entities/student_entity.dart';
import 'package:nctu_app/features/Authentication/presentation/providers/auth_provider.dart';

import 'package:provider/provider.dart';

import '../widgets/student_header.dart';
import '../widgets/student_home_card.dart';
import '../widgets/student_bottom_nav.dart';

class StudentHomePage extends StatelessWidget {
  const StudentHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        final user = auth.user;

        if (user == null && auth.isLoading) {
          return const Scaffold(
            backgroundColor: AppColors.screenBackground,
            body: Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryGreen,
              ),
            ),
          );
        }

        if (user == null) {
          return _buildLoginRequired(context);
        }

        if (user is! StudentEntity) {
          return const Scaffold(
            backgroundColor: AppColors.screenBackground,
            body: Center(
              child: Text(AppStrings.student),
            ),
          );
        }

        return _StudentHomeContent(
          studentName: user.fullName,
        );
      },
    );
  }

  Widget _buildLoginRequired(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(50),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size: 55,
                color: AppColors.primaryGreen,
              ),
              const SizedBox(height: 14),
              const Text(AppStrings.signInToContinue),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.LoginScreen,
                    (route) => false,
                  );
                },
                child: const Text(AppStrings.login),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudentHomeContent extends StatelessWidget {
  final String studentName;

  const _StudentHomeContent({
    required this.studentName,
  });

  void _openClasses(BuildContext context) {
    Navigator.pushNamed(
      context,
      AppRoutes.studentClasses,
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName = studentName.trim().isEmpty
        ? AppStrings.student
        : studentName.trim();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        SystemNavigator.pop();
      },
      child: Scaffold(
        backgroundColor: AppColors.screenBackground,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 34, 22, 16),
            children: [
              StudentHeader(studentName: displayName),

              const SizedBox(height: 34),

              StudentHomeCard(
                icon: Icons.auto_stories_rounded,
                title: AppStrings.myClasses,
                subtitle: AppStrings.viewYourEnrolledClasses,
                onTap: () => _openClasses(context),
              ),

              const SizedBox(height: 14),

              StudentHomeCard(
                icon: Icons.edit_calendar_rounded,
                title: AppStrings.upcomingQuiz,
                subtitle: AppStrings.checkYourQuizSchedule,
                tint: const Color(0xFFE39A6B),
                onTap: () => _openClasses(context),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const StudentBottomNav(
          currentIndex: 0,
        ),
      ),
    );
  }
}
