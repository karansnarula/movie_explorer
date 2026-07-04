import 'package:flutter/widgets.dart';
import 'package:movie_explorer/core/l10n/gen/app_localizations.dart';

export 'package:movie_explorer/core/l10n/gen/app_localizations.dart';

/// Shorthand for the generated localizations: `context.l10n.tabHome`.
extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
