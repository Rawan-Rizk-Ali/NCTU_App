
import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/core/constant/app_color.dart';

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
    final colors = context.colors;

    final titleColor =
        isActive ? colors.onPrimary : colors.primaryText;

    final subtitleColor =
        isActive ? colors.onPrimary : colors.secondaryText;

    final iconColor =
        isActive ? colors.onPrimary : colors.primaryGreen;

    final iconBg = isActive
        ? colors.onPrimary.withOpacity(0.15)
        : colors.screenBackground;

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
            color: isActive
                ? colors.primaryGreen
                : colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isActive
                  ? colors.primaryGreen
                  : colors.neutral.withOpacity(0.6),
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: colors.primaryGreen.withOpacity(0.30),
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
                  builder: (_, color, __) =>
                      Icon(icon, color: color),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: _duration,
                      style: AppTextStyles.cardTitle.copyWith(
                        color: titleColor,
                      ),
                      child: Text(title),
                    ),
                    const SizedBox(height: 2),
                    AnimatedDefaultTextStyle(
                      duration: _duration,
                      style: AppTextStyles.cardSubtitle.copyWith(
                        color: subtitleColor,
                      ),
                      child: Text(subtitle),
                    ),
                  ],
                ),
              ),
              TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: subtitleColor),
                duration: _duration,
                builder: (_, color, __) => Icon(
                  Icons.chevron_right,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
