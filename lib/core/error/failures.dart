/// Domain-level failure hierarchy.
///
/// Pure Dart — safe to reference from any layer. Failures carry no
/// user-facing text; the presentation layer maps each type to a localized
/// message (see `failure_messages.dart`), which keeps error copy out of the
/// domain and fully localizable.
///
/// Implements [Exception] so notifiers can `throw` a failure to surface it
/// through Riverpod's `AsyncError` without tripping `only_throw_errors`.
sealed class Failure implements Exception {
  const Failure();
}

/// Device is offline (or the host is unreachable) and no fallback exists.
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// A request exceeded its connect/send/receive time limit.
final class TimeoutFailure extends Failure {
  const TimeoutFailure();
}

/// TMDB rejected the API key (HTTP 401).
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure();
}

/// The requested resource does not exist (HTTP 404).
final class NotFoundFailure extends Failure {
  const NotFoundFailure();
}

/// TMDB returned an unexpected response (5xx or unhandled 4xx).
final class ServerFailure extends Failure {
  const ServerFailure({this.statusCode});

  /// HTTP status code, when the failure originated from a response.
  final int? statusCode;
}

/// The local database could not be read or written.
final class CacheFailure extends Failure {
  const CacheFailure();
}

/// Anything not covered by the cases above.
final class UnknownFailure extends Failure {
  const UnknownFailure();
}
