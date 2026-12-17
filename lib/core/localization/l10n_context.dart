import 'package:flutter/widgets.dart';
import 'package:nctu_app/l10n/app_localizations.dart';

extension AppL10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}