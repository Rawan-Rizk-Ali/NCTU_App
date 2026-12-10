import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:share_plus/share_plus.dart';

/// كارت واحد: الـ Join Code + زرار Share فوق، وتحتهم Students / Sessions / Teacher.
class ClassInfoCard extends StatelessWidget {
  final String code;
  final String className;
  final int studentsCount;
  final int sessionsCount;
  final String teacherName;

  const ClassInfoCard({
    super.key,
    required this.code,
    required this.className,
    required this.studentsCount,
    required this.sessionsCount,
    required this.teacherName,
  });

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.joinCodeCopied)),
    );
  }

  Future<void> _share() {
    return SharePlus.instance.share(
      ShareParams(
        text: 'Join my class "$className" on ClassTrack.\n'
            '${AppStrings.joinCode}: $code',
      ),
    );
  }

  String get _teacherLabel {
    if (teacherName.isEmpty) return AppStrings.notProvided;
    return teacherName.startsWith(AppStrings.doctorPrefix)
        ? teacherName
        : '${AppStrings.doctorPrefix} $teacherName';
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = AppColors.neutral.withOpacity(0.6);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _copy(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(AppStrings.joinCode,
                            style: AppTextStyles.statLabel),
                        const SizedBox(height: 4),
                        Text(code, style: AppTextStyles.joinCodeValue),
                      ],
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _share,
                  icon: const Icon(Icons.ios_share_rounded, size: 15),
                  label: const Text(AppStrings.share),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.screenBackground,
                    foregroundColor: AppColors.primaryText,
                    side: const BorderSide(color: AppColors.neutral),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w500),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: borderColor),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _Stat(value: '$studentsCount', label: AppStrings.students),
                  _VerticalDivider(color: borderColor),
                  _Stat(value: '$sessionsCount', label: AppStrings.sessions),
                  _VerticalDivider(color: borderColor),
                  _Stat(value: _teacherLabel, label: AppStrings.teacher),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTextStyles.statValue,
            ),
          ),
          const SizedBox(height: 3),
          Text(label, style: AppTextStyles.statLabel),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  final Color color;
  const _VerticalDivider({required this.color});

  @override
  Widget build(BuildContext context) => Container(width: 1, color: color);
}