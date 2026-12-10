import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';

class EmptyClassesView extends StatelessWidget {
  const EmptyClassesView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book_outlined,
                size: 56, color: AppColors.neutral),
            SizedBox(height: 16),
            Text(AppStrings.noClassesYet, style: AppTextStyles.cardTitle),
            SizedBox(height: 6),
            Text(
              AppStrings.createFirstClass,
              textAlign: TextAlign.center,
              style: AppTextStyles.footnote,
            ),
          ],
        ),
      ),
    );
  }
}