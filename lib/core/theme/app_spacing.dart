/// Design tokens — the single source for layout dimensions.
///
/// Widgets must not hardcode padding/spacing/radius values; referencing these
/// tokens keeps the UI on a consistent 4-pt rhythm and makes global tuning a
/// one-line change.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
}

/// Aspect ratios matching TMDB artwork proportions.
abstract final class AppAspectRatio {
  /// Poster artwork (w500) — TMDB posters are 2:3.
  static const double poster = 2 / 3;

  /// Backdrop artwork (w780) — TMDB backdrops are 16:9.
  static const double backdrop = 16 / 9;
}
