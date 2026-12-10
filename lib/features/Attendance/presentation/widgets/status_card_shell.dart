import 'package:flutter/material.dart';

/// غلاف مشترك لكروت الحالة (نجاح، رفض، ...) بلون واحد متدرّج
class StatusCardShell extends StatelessWidget {
  final Color color;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const StatusCardShell({
    super.key,
    required this.color,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 10, 16, 16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.10),
            color.withValues(alpha: 0.04),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: child,
    );
  }
}