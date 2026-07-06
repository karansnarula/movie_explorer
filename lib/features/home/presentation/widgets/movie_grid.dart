import 'package:flutter/material.dart';
import 'package:movie_explorer/core/theme/app_spacing.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';
import 'package:movie_explorer/shared/movies/presentation/widgets/movie_card.dart';

/// Responsive poster grid; column count adapts via max tile width instead of
/// a hardcoded cross-axis count.
class MovieGrid extends StatelessWidget {
  const MovieGrid({required this.movies, required this.onMovieTap, super.key});

  final List<Movie> movies;
  final ValueChanged<Movie> onMovieTap;

  /// Cell proportions for a 2:3 poster plus the text block underneath.
  static const gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 200,
    childAspectRatio: 0.56,
    crossAxisSpacing: AppSpacing.md,
    mainAxisSpacing: AppSpacing.md,
  );

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      // Scrollable even when content fits, so pull-to-refresh always works.
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      gridDelegate: gridDelegate,
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        return MovieCard(movie: movie, onTap: () => onMovieTap(movie));
      },
    );
  }
}
