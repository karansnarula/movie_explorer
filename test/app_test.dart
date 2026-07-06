import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:movie_explorer/app.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/core/network/network_info.dart';
import 'package:movie_explorer/features/home/di.dart';
import 'package:movie_explorer/features/home/domain/usecases/get_trending_movies.dart';
import 'package:movie_explorer/features/home/domain/usecases/search_movies.dart';
import 'package:movie_explorer/features/settings/presentation/providers/settings_providers.dart';
import 'package:movie_explorer/features/settings/presentation/screens/settings_screen.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

/// Boot smoke test: stubs the home feature's edges (network/connectivity)
/// so the full app pumps without touching real plugins.
class _StubGetTrendingMovies extends Fake implements GetTrendingMovies {
  @override
  Future<Either<Failure, List<Movie>>> call() async => right(const []);
}

class _StubSearchMovies extends Fake implements SearchMovies {
  @override
  Future<Either<Failure, List<Movie>>> call(String query) async =>
      right(const []);
}

void main() {
  testWidgets('boots to the four-tab shell and switches tabs', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          getTrendingMoviesProvider.overrideWithValue(
            _StubGetTrendingMovies(),
          ),
          searchMoviesProvider.overrideWithValue(_StubSearchMovies()),
          isOnlineProvider.overrideWith((ref) => Stream.value(true)),
          initialSettingsProvider.overrideWithValue(
            (themeMode: ThemeMode.system, locale: null),
          ),
        ],
        child: const MovieExplorerApp(),
      ),
    );
    await tester.pumpAndSettle();

    final navigationBar = tester.widget<NavigationBar>(
      find.byType(NavigationBar),
    );
    expect(navigationBar.destinations, hasLength(4));

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
  });
}
