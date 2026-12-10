import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';

/// ستايل موحّد لكل خانات الفورم (يستخدمه الـ TextField والـ Dropdown).
class ClassFormStyles {
  ClassFormStyles._();

  static OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  static InputDecoration decoration({String? hint}) => InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.fieldHint,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: _border(AppColors.neutral),
        focusedBorder: _border(AppColors.primaryGreen, 1.5),
        errorBorder: _border(AppColors.error),
        focusedErrorBorder: _border(AppColors.error, 1.5),
        errorStyle: const TextStyle(fontSize: 12, color: AppColors.error),
      );
}

class ClassFormField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final int maxLines;
  final TextInputAction textInputAction;

  const ClassFormField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.validator,
    this.maxLines = 1,
    this.textInputAction = TextInputAction.next,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.fieldLabel),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          maxLines: maxLines,
          minLines: maxLines,
          textInputAction: textInputAction,
          cursorColor: AppColors.primaryGreen,
          style: AppTextStyles.fieldText,
          decoration: ClassFormStyles.decoration(hint: hint),
        ),
      ],
    );
  }
}