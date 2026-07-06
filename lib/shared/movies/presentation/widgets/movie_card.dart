import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:movie_explorer/core/constants/image_sizes.dart';
import 'package:movie_explorer/core/theme/app_colors.dart';
import 'package:movie_explorer/core/theme/app_spacing.dart';
import 'package:movie_explorer/core/widgets/shimmer_box.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

/// Poster card used in every movie grid.
class MovieCard extends StatelessWidget {
  const MovieCard({required this.movie, this.onTap, super.key});

  final Movie movie;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The poster absorbs all slack height (it's cover-fitted), while
            // the text block below keeps its intrinsic height — so the card
            // can't overflow regardless of tile width or text scale.
            Expanded(child: _Poster(posterPath: movie.posterPath)),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: context.appColors.ratingStar,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        movie.rating.toStringAsFixed(1),
                        style: theme.textTheme.labelMedium,
                      ),
                      const Spacer(),
                      if (movie.releaseDate case final date?)
                        Text(
                          '${date.year}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster({required this.posterPath});

  final String? posterPath;

  @override
  Widget build(BuildContext context) {
    final url = tmdbImageUrl(posterPath, TmdbImageSize.poster);
    if (url == null) return const _PosterFallback();
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, _) =>
          const ShimmerBox(borderRadius: BorderRadius.zero),
      errorWidget: (context, _, _) => const _PosterFallback(),
    );
  }
}

class _PosterFallback extends StatelessWidget {
  const _PosterFallback();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Icon(Icons.movie_outlined, size: 48, color: scheme.outline),
    );
  }
}
