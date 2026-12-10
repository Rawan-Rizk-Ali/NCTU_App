import 'package:flutter/material.dart';
import 'app_color.dart';

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle greeting =
      TextStyle(fontSize: 13, color: AppColors.secondaryText);

  static const TextStyle teacherName = TextStyle(
      fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.primaryText);

  static const TextStyle badge =
      TextStyle(fontSize: 11, color: AppColors.secondaryText);

  static const TextStyle cardTitle = TextStyle(
      fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.primaryText);

  static const TextStyle cardSubtitle =
      TextStyle(fontSize: 12, color: AppColors.secondaryText);

  static const TextStyle navLabel = TextStyle(fontSize: 11);

  // ---- Forms ----
  static const TextStyle pageTitle = TextStyle(
      fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.primaryText);

  static const TextStyle fieldLabel = TextStyle(
      fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primaryText);

  static const TextStyle fieldText =
      TextStyle(fontSize: 14, color: AppColors.primaryText);

  static const TextStyle fieldHint =
      TextStyle(fontSize: 14, color: AppColors.secondaryText);

  static const TextStyle button = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.3,
      color: AppColors.surface);

  static const TextStyle footnote =
      TextStyle(fontSize: 12, height: 1.5, color: AppColors.secondaryText);

  static const TextStyle statValue = TextStyle(
      fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primaryText);

  static const TextStyle statLabel =
      TextStyle(fontSize: 12, color: AppColors.secondaryText);

  static const TextStyle joinCodeValue = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
      color: AppColors.primaryText);
}