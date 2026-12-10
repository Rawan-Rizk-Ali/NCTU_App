import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';

class ChoiceChipsRow<T> extends StatelessWidget {
  final List<T> items;
  final T selected;
  final String Function(T item) labelOf;
  final ValueChanged<T> onSelected;

  const ChoiceChipsRow({
    super.key,
    required this.items,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in items)
          GestureDetector(
            onTap: () => onSelected(item),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: item == selected
                    ? AppColors.primaryGreen
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: item == selected
                      ? AppColors.primaryGreen
                      : AppColors.neutral,
                ),
              ),
              child: Text(
                labelOf(item),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: item == selected
                      ? AppColors.onPrimary
                      : AppColors.primaryText,
                ),
              ),
            ),
          ),
      ],
    );
  }
}