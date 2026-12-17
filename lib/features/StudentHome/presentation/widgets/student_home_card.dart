
import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';

class StudentHomeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  /// Optional accent color
  final Color? tint;

  const StudentHomeCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final effectiveTint = tint ?? colors.primaryGreen;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        splashColor: effectiveTint.withOpacity(0.06),
        highlightColor: effectiveTint.withOpacity(0.04),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: colors.neutral.withOpacity(0.45),
            ),
          ),
          child: Row(
            children: [
              _IconBubble(
                icon: icon,
                tint: effectiveTint,
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colors.primaryText,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.35,
                        color: colors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Tiny arrow bubble
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: effectiveTint.withOpacity(0.09),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 11,
                  color: effectiveTint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconBubble extends StatelessWidget {
  final IconData icon;
  final Color tint;

  const _IconBubble({
    required this.icon,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main rounded bubble
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(19),
              gradient: LinearGradient(
                colors: [
                  tint.withOpacity(0.20),
                  tint.withOpacity(0.07),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(
              icon,
              size: 26,
              color: tint,
            ),
          ),

          // Little decorative dots
          Positioned(
            top: -3,
            right: -3,
            child: Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                color: tint.withOpacity(0.28),
                shape: BoxShape.circle,
                border: Border.all(
                  color: colors.surface,
                  width: 2,
                ),
              ),
            ),
          ),

          Positioned(
            bottom: -2,
            left: -2,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: tint.withOpacity(0.18),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
