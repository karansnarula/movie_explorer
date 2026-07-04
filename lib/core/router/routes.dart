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
