import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_explorer/core/l10n/l10n.dart';
import 'package:movie_explorer/core/router/app_router.dart';
import 'package:movie_explorer/core/theme/app_theme.dart';
import 'package:movie_explorer/features/settings/presentation/providers/settings_providers.dart';

class MovieExplorerApp extends ConsumerWidget {
  const MovieExplorerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(themeModeSettingProvider),
      // null = follow the system locale.
      locale: ref.watch(localeSettingProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    );
  }
}
