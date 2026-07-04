import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_explorer/core/router/app_shell.dart';
import 'package:movie_explorer/core/router/routes.dart';
import 'package:movie_explorer/features/detail/presentation/screens/detail_screen.dart';
import 'package:movie_explorer/features/discover/presentation/screens/discover_screen.dart';
import 'package:movie_explorer/features/home/presentation/screens/home_screen.dart';
import 'package:movie_explorer/features/settings/presentation/screens/settings_screen.dart';
import 'package:movie_explorer/features/watchlist/presentation/screens/watchlist_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

@riverpod
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoute.home.path,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoute.home.path,
                name: AppRoute.home.name,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoute.discover.path,
                name: AppRoute.discover.name,
                builder: (context, state) => const DiscoverScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoute.watchlist.path,
                name: AppRoute.watchlist.name,
                builder: (context, state) => const WatchlistScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoute.settings.path,
                name: AppRoute.settings.name,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      // Pushed on the root navigator so it covers the bottom bar.
      GoRoute(
        path: AppRoute.movieDetail.path,
        name: AppRoute.movieDetail.name,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => DetailScreen(
          movieId: int.parse(state.pathParameters['id']!),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
