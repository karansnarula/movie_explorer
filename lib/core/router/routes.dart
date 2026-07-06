import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Route table. Navigate by name (`context.goNamed(AppRoute.home.name)`)
/// so paths stay an implementation detail of the router.
enum AppRoute {
  home('/home'),
  discover('/discover'),
  watchlist('/watchlist'),
  settings('/settings'),
  movieDetail('/movie/:id');

  const AppRoute(this.path);

  /// Path template as registered with GoRouter.
  final String path;
}

extension AppNavigation on BuildContext {
  void pushMovieDetail(int movieId) => unawaited(
    pushNamed(AppRoute.movieDetail.name, pathParameters: {'id': '$movieId'}),
  );
}
