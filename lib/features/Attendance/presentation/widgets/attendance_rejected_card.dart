import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';

/// Card shown when the student's last punch-in was outside the allowed area.
class AttendanceRejectedCard extends StatelessWidget {
  final VoidCallback onRetry;
  final String remainingLabel;

  const AttendanceRejectedCard({
    super.key,
    required this.onRetry,
    required this.remainingLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            AppColors.danger.withOpacity(0.08),
            AppColors.danger.withOpacity(0.03),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(color: AppColors.danger.withOpacity(0.22)),
      ),
      child: Column(
        children: [
          const _RejectedBadge(),
          const SizedBox(height: 2),
          const Text(
            'Outside the allowed area',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Move closer to the classroom and try again',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 12),

          // Time left
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.danger.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.timer_outlined,
                  size: 12,
                  color: AppColors.danger,
                ),
                const SizedBox(width: 4),
                Text(
                  remainingLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.danger,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Try Again',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Animated badge ─────────────────────────

class _RejectedBadge extends StatefulWidget {
  const _RejectedBadge();

  @override
  State<_RejectedBadge> createState() => _RejectedBadgeState();
}

class _RejectedBadgeState extends State<_RejectedBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 130,
      height: 130,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) => CustomPaint(
          painter: _RejectedPainter(t: _controller.value),
        ),
      ),
    );
  }
}

class _RejectedPainter extends CustomPainter {
  final double t;

  const _RejectedPainter({required this.t});

  double _seg(double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    // Gentle horizontal shake after the X is drawn
    final shakeT = _seg(0.62, 1.0);
    final shake = math.sin(shakeT * math.pi * 5) * (1 - shakeT) * 5;

    final c = size.center(Offset.zero) + Offset(shake, 0);
    const r = 34.0;

    // Soft fill
    final fillT = Curves.easeOut.transform(_seg(0.2, 0.6));
    canvas.drawCircle(
      c,
      r,
      Paint()..color = AppColors.danger.withOpacity(0.05 + 0.10 * fillT),
    );

    // Ring sweep
    final ringT = Curves.easeInOutCubic.transform(_seg(0, 0.45));
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      2 * math.pi * ringT,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..color = AppColors.danger,
    );

    // X: two strokes, one after the other
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..color = AppColors.danger;

    final d = r * 0.3;

    final first = Curves.easeOutCubic.transform(_seg(0.42, 0.62));
    if (first > 0) {
      final from = c + Offset(-d, -d);
      final to = c + Offset(d, d);
      canvas.drawLine(from, Offset.lerp(from, to, first)!, paint);
    }

    final second = Curves.easeOutCubic.transform(_seg(0.56, 0.76));
    if (second > 0) {
      final from = c + Offset(d, -d);
      final to = c + Offset(-d, d);
      canvas.drawLine(from, Offset.lerp(from, to, second)!, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RejectedPainter old) => old.t != t;
}