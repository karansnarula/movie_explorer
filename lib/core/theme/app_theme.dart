import 'package:flutter/material.dart';
import 'package:movie_explorer/core/theme/app_colors.dart';
import 'package:movie_explorer/core/theme/app_spacing.dart';

/// Material 3 theme pair seeded from the TMDB brand color.
abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: brightness,
    );

    return ThemeData(
      colorScheme: scheme,
      appBarTheme: const AppBarTheme(centerTitle: false),
      cardTheme: CardThemeData(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      extensions: [
        if (brightness == Brightness.light) AppColors.light else AppColors.dark,
      ],
    );
  }
}
