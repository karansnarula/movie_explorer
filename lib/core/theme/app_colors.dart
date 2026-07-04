import 'package:flutter/material.dart';

/// Semantic colors that Material 3's seeded [ColorScheme] doesn't cover.
///
/// Everything else (surfaces, primaries, text) comes from the scheme — widgets
/// never reference `Colors.*` directly. Exposed as a [ThemeExtension] so each
/// color adapts to light/dark and is overridable in tests/goldens.
@immutable
final class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.ratingStar,
    required this.offlineBanner,
    required this.onOfflineBanner,
  });

  /// TMDB brand blue — seed for the whole [ColorScheme].
  static const seed = Color(0xFF01B4E4);

  static const light = AppColors(
    ratingStar: Color(0xFFF5A623),
    offlineBanner: Color(0xFFFFF1C6),
    onOfflineBanner: Color(0xFF5C4600),
  );

  static const dark = AppColors(
    ratingStar: Color(0xFFFFC94D),
    offlineBanner: Color(0xFF4A3B00),
    onOfflineBanner: Color(0xFFFFE08F),
  );

  /// Rating star / score accent.
  final Color ratingStar;

  /// Background of the "offline — showing cached data" banner.
  final Color offlineBanner;

  /// Foreground (text/icon) on [offlineBanner].
  final Color onOfflineBanner;

  @override
  AppColors copyWith({
    Color? ratingStar,
    Color? offlineBanner,
    Color? onOfflineBanner,
  }) => AppColors(
    ratingStar: ratingStar ?? this.ratingStar,
    offlineBanner: offlineBanner ?? this.offlineBanner,
    onOfflineBanner: onOfflineBanner ?? this.onOfflineBanner,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      ratingStar: Color.lerp(ratingStar, other.ratingStar, t)!,
      offlineBanner: Color.lerp(offlineBanner, other.offlineBanner, t)!,
      onOfflineBanner: Color.lerp(onOfflineBanner, other.onOfflineBanner, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  /// Shorthand: `context.appColors.ratingStar`.
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
