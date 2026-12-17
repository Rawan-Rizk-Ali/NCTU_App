import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/localization/l10n_context.dart';

import 'settings_sheet.dart';

/// أيقونة الإعدادات: حطيها في أي شاشة
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Tooltip(
      message: context.l10n.settings,
      child: Material(
        color: c.surface,
        shape: CircleBorder(
          side: BorderSide(color: c.neutral.withValues(alpha: 0.6)),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => showSettingsSheet(context),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              Icons.settings_outlined,
              size: 20,
              color: c.primaryText,
            ),
          ),
        ),
      ),
    );
  }
}