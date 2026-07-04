/// Typed accessor for compile-time configuration injected with
/// `--dart-define-from-file=config/dev.json` (template: `config/dev.json.example`).
///
/// This is the only place in the codebase allowed to call
/// [String.fromEnvironment] — everything else reads config through [Env] so
/// that configuration stays centralized, greppable, and trivially fakeable.
abstract final class Env {
  /// Environment name, e.g. `dev` / `ci` / `prod`.
  static const name = String.fromEnvironment('ENV', defaultValue: 'dev');

  /// Human-readable application name.
  static const appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'Movie Explorer',
  );

  /// TMDB REST API base URL.
  static const tmdbBaseUrl = String.fromEnvironment(
    'TMDB_BASE_URL',
    defaultValue: 'https://api.themoviedb.org/3',
  );

  /// TMDB API key. Intentionally has no default: an empty value means the app
  /// runs but API calls fail with 401 — see README for how to supply one.
  static const tmdbApiKey = String.fromEnvironment('TMDB_API_KEY');

  /// Base URL for TMDB images; size buckets are appended per use case.
  static const tmdbImageBaseUrl = String.fromEnvironment(
    'TMDB_IMAGE_BASE_URL',
    defaultValue: 'https://image.tmdb.org/t/p',
  );
}
