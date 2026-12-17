import 'package:flutter/material.dart';
import 'app_color.dart';

/// القديم: ألوانه ثابتة، وبيفضل شغّال لحد ما كل الشاشات تتحوّل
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

/// الجديد: الألوان بتتغيّر مع الثيم (فاتح / دارك)
/// الاستخدام: context.text.cardTitle
class AppTextSet {
  final AppPalette c;
  const AppTextSet(this.c);

  TextStyle get greeting => TextStyle(fontSize: 13, color: c.secondaryText);

  TextStyle get teacherName => TextStyle(
      fontSize: 20, fontWeight: FontWeight.w700, color: c.primaryText);

  TextStyle get badge => TextStyle(fontSize: 11, color: c.secondaryText);

  TextStyle get cardTitle => TextStyle(
      fontSize: 15, fontWeight: FontWeight.w600, color: c.primaryText);

  TextStyle get cardSubtitle => TextStyle(fontSize: 12, color: c.secondaryText);

  TextStyle get navLabel => const TextStyle(fontSize: 11);

  // ---- Forms ----
  TextStyle get pageTitle => TextStyle(
      fontSize: 20, fontWeight: FontWeight.w700, color: c.primaryText);

  TextStyle get fieldLabel => TextStyle(
      fontSize: 13, fontWeight: FontWeight.w600, color: c.primaryText);

  TextStyle get fieldText => TextStyle(fontSize: 14, color: c.primaryText);

  TextStyle get fieldHint => TextStyle(fontSize: 14, color: c.secondaryText);

  TextStyle get button => TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.3,
      color: c.surface);

  TextStyle get footnote =>
      TextStyle(fontSize: 12, height: 1.5, color: c.secondaryText);

  TextStyle get statValue => TextStyle(
      fontSize: 16, fontWeight: FontWeight.w700, color: c.primaryText);

  TextStyle get statLabel => TextStyle(fontSize: 12, color: c.secondaryText);

  TextStyle get joinCodeValue => TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
      color: c.primaryText);
}

/// بتخلّي `context.text.xxx` شغّالة في أي ملف بيعمل import للملف ده
extension AppTextContext on BuildContext {
  AppTextSet get text => AppTextSet(colors);
}