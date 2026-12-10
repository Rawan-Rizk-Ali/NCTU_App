
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/core/routes/app_routes.dart';

class TeacherBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const TeacherBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  void _onItemTap(BuildContext context, int index) {
    if (index == currentIndex) return;

    // Update selected tab
    onTap(index);

    // Home
    if (index == 0) {
      Navigator.popUntil(
        context,
        (route) => route.settings.name == AppRoutes.teacherHome,
      );
      return;
    }

    // My Classes
    if (index == 1) {
      Navigator.pushNamed(
        context,
        AppRoutes.myClasses,
      );
      return;
    }

    // Attendance History
    if (index == 2) {
      final teacherId = FirebaseAuth.instance.currentUser?.uid;

      if (teacherId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please login first.'),
          ),
        );
        return;
      }

      Navigator.pushNamed(
        context,
        AppRoutes.attendanceHistory,
        arguments: teacherId,
      );
      return;
    }

    // Teacher Profile
    if (index == 3) {
      Navigator.pushNamed(
        context,
        AppRoutes.TeacherProfilePage,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(
            color: AppColors.neutral,
          ),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => _onItemTap(context, index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: AppColors.primaryGreen,
        unselectedItemColor: AppColors.secondaryText,
        selectedLabelStyle: AppTextStyles.navLabel,
        unselectedLabelStyle: AppTextStyles.navLabel,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: AppStrings.home,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            label: AppStrings.classes,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: AppStrings.history,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: AppStrings.profile,
          ),
        ],
      ),
    );
  }
}
