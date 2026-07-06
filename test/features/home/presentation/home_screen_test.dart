import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/core/l10n/gen/app_localizations.dart';
import 'package:movie_explorer/core/network/network_info.dart';
import 'package:movie_explorer/core/theme/app_theme.dart';
import 'package:movie_explorer/core/widgets/empty_state.dart';
import 'package:movie_explorer/core/widgets/error_retry.dart';
import 'package:movie_explorer/core/widgets/offline_banner.dart';
import 'package:movie_explorer/features/home/di.dart';
import 'package:movie_explorer/features/home/domain/usecases/get_trending_movies.dart';
import 'package:movie_explorer/features/home/domain/usecases/search_movies.dart';
import 'package:movie_explorer/features/home/presentation/providers/movie_search_provider.dart';
import 'package:movie_explorer/features/home/presentation/screens/home_screen.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';
import 'package:movie_explorer/shared/movies/presentation/widgets/movie_card.dart';

import '../../../helpers/fixtures.dart';

class MockGetTrendingMovies extends Mock implements GetTrendingMovies {}

class MockSearchMovies extends Mock implements SearchMovies {}

void main() {
  late MockGetTrendingMovies getTrending;
  late MockSearchMovies search;

  setUp(() {
    getTrending = MockGetTrendingMovies();
    search = MockSearchMovies();
  });

  Widget buildSubject({bool isOnline = true}) => ProviderScope(
    retry: (retryCount, error) => null,
    overrides: [
      getTrendingMoviesProvider.overrideWithValue(getTrending),
      searchMoviesProvider.overrideWithValue(search),
      searchDebounceDurationProvider.overrideWithValue(Duration.zero),
      isOnlineProvider.overrideWith((ref) => Stream.value(isOnline)),
    ],
    child: MaterialApp(
      // The real theme matters: MovieCard reads the AppColors extension,
      // which the default ThemeData doesn't carry.
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomeScreen(),
    ),
  );

  // Poster-less movies keep CachedNetworkImage (and thus real HTTP) out of
  // widget tests — the fallback icon renders instead.
  Movie movieWithoutPoster({String title = 'Inception'}) =>
      buildMovie(title: title, posterPath: null);

  group('trending', () {
    testWidgets('renders movie cards on success', (tester) async {
      when(() => getTrending()).thenAnswer(
        (_) async => right([movieWithoutPoster(title: 'Dune: Part Two')]),
      );

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.byType(MovieCard), findsOneWidget);
      expect(find.text('Dune: Part Two'), findsOneWidget);
    });

    testWidgets('shows a localized error with a working retry', (tester) async {
      when(
        () => getTrending(),
      ).thenAnswer((_) async => left(const UnauthorizedFailure()));

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.byType(ErrorRetry), findsOneWidget);
      expect(find.text('Invalid or missing TMDB API key'), findsOneWidget);

      when(() => getTrending()).thenAnswer(
        (_) async => right([movieWithoutPoster()]),
      );
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.byType(MovieCard), findsOneWidget);
      verify(() => getTrending()).called(2);
    });

    testWidgets('shows the offline banner when connectivity is down', (
      tester,
    ) async {
      when(
        () => getTrending(),
      ).thenAnswer((_) async => right([movieWithoutPoster()]));

      await tester.pumpWidget(buildSubject(isOnline: false));
      await tester.pumpAndSettle();

      expect(find.byType(OfflineBanner), findsOneWidget);
    });
  });

  group('search', () {
    setUp(() {
      when(
        () => getTrending(),
      ).thenAnswer((_) async => right([movieWithoutPoster()]));
    });

    testWidgets('typing replaces trending with search results', (tester) async {
      when(() => search(any())).thenAnswer(
        (_) async => right([movieWithoutPoster(title: 'Batman Begins')]),
      );

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'batman');
      await tester.pumpAndSettle();

      expect(find.text('Batman Begins'), findsOneWidget);
      verify(() => search('batman')).called(1);
    });

    testWidgets('shows the no-results empty state', (tester) async {
      when(() => search(any())).thenAnswer((_) async => right(const []));

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'zzzzz');
      await tester.pumpAndSettle();

      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.text('No results for “zzzzz”'), findsOneWidget);
    });

    testWidgets('clearing the query brings trending back', (tester) async {
      when(() => search(any())).thenAnswer((_) async => right(const []));

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'zzzzz');
      await tester.pumpAndSettle();
      expect(find.byType(EmptyState), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.byType(MovieCard), findsOneWidget);
    });
  });
}
