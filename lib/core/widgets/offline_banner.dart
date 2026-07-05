import 'package:flutter/material.dart';
import 'package:movie_explorer/core/l10n/l10n.dart';
import 'package:movie_explorer/core/theme/app_colors.dart';
import 'package:movie_explorer/core/theme/app_spacing.dart';

/// Slim banner shown while the device is offline and content comes from the
/// local cache.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ColoredBox(
      color: colors.offlineBanner,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off, size: 16, color: colors.onOfflineBanner),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                context.l10n.offlineBanner,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onOfflineBanner,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
