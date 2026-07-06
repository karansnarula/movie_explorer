import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:movie_explorer/core/theme/app_spacing.dart';
import 'package:movie_explorer/core/widgets/shimmer_box.dart';
import 'package:movie_explorer/features/discover/domain/entities/movie_trailer.dart';

class TrailerCard extends StatelessWidget {
  const TrailerCard({required this.item, required this.onTap, super.key});

  final MovieTrailer item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                AspectRatio(
                  aspectRatio: AppAspectRatio.backdrop,
                  child: CachedNetworkImage(
                    imageUrl: item.trailer.thumbnailUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, _) =>
                        const ShimmerBox(borderRadius: BorderRadius.zero),
                    errorWidget: (context, _, _) =>
                        ColoredBox(color: scheme.surfaceContainerHighest),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.inverseSurface.withValues(alpha: 0.7),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      size: 32,
                      color: scheme.onInverseSurface,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    [
                      if (item.movie.releaseDate case final date?)
                        '${date.year}',
                      item.trailer.name,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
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
