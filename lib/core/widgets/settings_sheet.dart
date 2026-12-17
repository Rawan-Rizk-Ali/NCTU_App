import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/core/localization/l10n_context.dart';
import 'package:nctu_app/core/localization/locale_provider.dart';
import 'package:nctu_app/core/theme/theme_provider.dart';
import 'package:provider/provider.dart';

Future<void> showSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (_) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(
          top: BorderSide(color: c.neutral.withValues(alpha: 0.6)),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: c.neutral,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Icon(Icons.settings_outlined, size: 22, color: c.primaryGreen),
                const SizedBox(width: 10),
                Text(l10n.settings, style: context.text.pageTitle),
              ],
            ),
            const SizedBox(height: 24),

            // المظهر
            _SectionLabel(l10n.appearance),
            const SizedBox(height: 10),
            Selector<ThemeProvider, ThemeMode>(
              selector: (_, p) => p.mode,
              builder: (context, mode, _) => _Segmented<ThemeMode>(
                selected: mode,
                onChanged: context.read<ThemeProvider>().setMode,
                items: [
                  _SegmentItem(
                    ThemeMode.light,
                    l10n.themeLight,
                    Icons.light_mode_outlined,
                  ),
                  _SegmentItem(
                    ThemeMode.dark,
                    l10n.themeDark,
                    Icons.dark_mode_outlined,
                  ),
                  _SegmentItem(
                    ThemeMode.system,
                    l10n.themeSystem,
                    Icons.brightness_auto_outlined,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // اللغة (بأسمائها الأصلية)
            _SectionLabel(l10n.language),
            const SizedBox(height: 10),
            _Segmented<String>(
              selected: languageCode,
              onChanged: (code) =>
                  context.read<LocaleProvider>().setLocale(Locale(code)),
              items: const [
                _SegmentItem('en', 'English'),
                _SegmentItem('ar', 'العربية'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.6,
        color: context.colors.secondaryText,
      ),
    );
  }
}

class _SegmentItem<T> {
  final T value;
  final String label;
  final IconData? icon;

  const _SegmentItem(this.value, this.label, [this.icon]);
}

class _Segmented<T> extends StatelessWidget {
  final List<_SegmentItem<T>> items;
  final T selected;
  final ValueChanged<T> onChanged;

  const _Segmented({
    required this.items,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.screenBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.neutral.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: Semantics(
                button: true,
                selected: item.value == selected,
                label: item.label,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(item.value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: item.value == selected
                          ? c.primaryGreen
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (item.icon != null) ...[
                          Icon(
                            item.icon,
                            size: 17,
                            color: item.value == selected
                                ? c.surface
                                : c.secondaryText,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: item.value == selected
                                  ? c.surface
                                  : c.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}