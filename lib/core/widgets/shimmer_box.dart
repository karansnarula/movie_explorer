import 'package:flutter/material.dart';
import 'package:movie_explorer/core/theme/app_spacing.dart';
import 'package:shimmer/shimmer.dart';

/// Rounded-rect shimmer primitive; skeleton layouts compose these instead of
/// each screen re-implementing its own loading placeholder.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({this.width, this.height, this.borderRadius, super.key});

  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Shimmer.fromColors(
      baseColor: scheme.surfaceContainerHighest,
      highlightColor: scheme.surfaceContainerLow,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: borderRadius ?? BorderRadius.circular(AppRadius.sm),
        ),
      ),
    );
  }
}
