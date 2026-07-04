import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/core/l10n/gen/app_localizations.dart';

/// Maps a [Failure] to localized, user-facing copy.
///
/// Lives outside `failures.dart` so the failure hierarchy itself stays pure
/// Dart with no dependency on generated localizations.
extension FailureMessage on Failure {
  String toMessage(AppLocalizations l10n) => switch (this) {
    NetworkFailure() => l10n.errorNoConnection,
    TimeoutFailure() => l10n.errorTimeout,
    UnauthorizedFailure() => l10n.errorUnauthorized,
    NotFoundFailure() => l10n.errorNotFound,
    ServerFailure() => l10n.errorServer,
    CacheFailure() => l10n.errorCache,
    UnknownFailure() => l10n.errorUnexpected,
  };
}
