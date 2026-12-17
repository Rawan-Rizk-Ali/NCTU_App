
import 'package:flutter/material.dart';

import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/routes/app_routes.dart';

import 'package:nctu_app/features/StudentHome/presentation/pages/details_student.dart';

class StudentBottomNav extends StatelessWidget {
  final int currentIndex;

  const StudentBottomNav({
    super.key,
    required this.currentIndex,
  });

  void _onItemTap(BuildContext context, int index) {
    // Same selected page
    if (index == currentIndex) return;

    // Home
    if (index == 0) {
      Navigator.popUntil(
        context,
        (route) => route.settings.name == AppRoutes.studentHome,
      );
      return;
    }

    // My Classes
    if (index == 1) {
      Navigator.pushNamed(
        context,
        AppRoutes.studentClasses,
      );
      return;
    }

    // Profile
    if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const DetailsStudent(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(
            color: colors.neutral.withOpacity(0.5),
          ),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => _onItemTap(context, index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: colors.primaryGreen,
        unselectedItemColor: colors.secondaryText,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: AppStrings.home,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            label: AppStrings.myClasses,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: AppStrings.profile,
          ),
        ],
      ),
    );
  }
}
