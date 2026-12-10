import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:share_plus/share_plus.dart';

class JoinCodeCard extends StatelessWidget {
  final String code;
  final String className;

  const JoinCodeCard({
    super.key,
    required this.code,
    required this.className,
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

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.neutral.withOpacity(0.6)),
      ),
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
            icon: const Icon(Icons.ios_share_rounded, size: 16),
            label: const Text(AppStrings.share),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryGreen,
              side: const BorderSide(color: AppColors.primaryGreen),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }
}