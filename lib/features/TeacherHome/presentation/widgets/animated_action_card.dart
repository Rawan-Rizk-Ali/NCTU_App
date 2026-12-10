import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';


class AnimatedActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const AnimatedActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  static const _duration = Duration(milliseconds: 280);
  static const _curve = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context) {
    final titleColor = isActive ? AppColors.surface : AppColors.primaryText;
    final subtitleColor = isActive ? AppColors.neutral : AppColors.secondaryText;
    final iconColor = isActive ? AppColors.surface : AppColors.primaryGreen;
    final iconBg = isActive
        ? AppColors.surface.withOpacity(0.15)
        : AppColors.screenBackground;

    return AnimatedScale(
      scale: isActive ? 1.04 : 1.0,
      duration: _duration,
      curve: _curve,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: _duration,
          curve: _curve,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primaryGreen : AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isActive
                  ? AppColors.primaryGreen
                  : AppColors.neutral.withOpacity(0.6),
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: AppColors.primaryGreen.withOpacity(0.30),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : const [],
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: _duration,
                curve: _curve,
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: iconColor),
                  duration: _duration,
                  builder: (_, color, __) => Icon(icon, color: color),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: _duration,
                      style: AppTextStyles.cardTitle.copyWith(color: titleColor),
                      child: Text(title),
                    ),
                    const SizedBox(height: 2),
                    AnimatedDefaultTextStyle(
                      duration: _duration,
                      style: AppTextStyles.cardSubtitle
                          .copyWith(color: subtitleColor),
                      child: Text(subtitle),
                    ),
                  ],
                ),
              ),
              TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: subtitleColor),
                duration: _duration,
                builder: (_, color, __) =>
                    Icon(Icons.chevron_right, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}