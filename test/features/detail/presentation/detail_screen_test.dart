import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/core/l10n/gen/app_localizations.dart';
import 'package:movie_explorer/core/theme/app_theme.dart';
import 'package:movie_explorer/core/widgets/error_retry.dart';
import 'package:movie_explorer/features/detail/di.dart';
import 'package:movie_explorer/features/detail/domain/usecases/get_movie_detail_page.dart';
import 'package:movie_explorer/features/detail/presentation/screens/detail_screen.dart';
import 'package:movie_explorer/features/watchlist/di.dart';
import 'package:movie_explorer/features/watchlist/domain/usecases/watchlist_usecases.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

import '../../../helpers/fixtures.dart';

class MockGetMovieDetailPage extends Mock implements GetMovieDetailPage {}

class MockWatchIsInWatchlist extends Mock implements WatchIsInWatchlist {}

class MockAddToWatchlist extends Mock implements AddToWatchlist {}

class MockRemoveFromWatchlist extends Mock implements RemoveFromWatchlist {}

void main() {
  late MockGetMovieDetailPage useCase;
  late MockWatchIsInWatchlist watchIsIn;
  late MockAddToWatchlist add;
  late MockRemoveFromWatchlist remove;

  setUpAll(() => registerFallbackValue(buildMovie()));

  setUp(() {
    useCase = MockGetMovieDetailPage();
    watchIsIn = MockWatchIsInWatchlist();
    add = MockAddToWatchlist();
    remove = MockRemoveFromWatchlist();
    when(() => watchIsIn(any())).thenAnswer((_) => Stream.value(false));
    when(() => add(any())).thenAnswer((_) async => right(unit));
    when(() => remove(any())).thenAnswer((_) async => right(unit));
  });

  Widget buildSubject() => ProviderScope(
    retry: (retryCount, error) => null,
    overrides: [
      getMovieDetailPageProvider.overrideWithValue(useCase),
      watchIsInWatchlistProvider.overrideWithValue(watchIsIn),
      addToWatchlistProvider.overrideWithValue(add),
      removeFromWatchlistProvider.overrideWithValue(remove),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const DetailScreen(movieId: 1),
    ),
  );

  testWidgets('renders header, cast and similar sections', (tester) async {
    when(
      () => useCase(any()),
    ).thenAnswer((_) async => right(buildMovieDetailPage()));

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('Inception'), findsWidgets);

    // Slivers build lazily — scroll each section into the viewport.
    final vertical = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Cast'),
      150,
      scrollable: vertical,
    );
    expect(find.text('Leo DiCaprio'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Similar movies'),
      150,
      scrollable: vertical,
    );
    // Trailers list was empty, so its section never exists.
    expect(find.text('Trailers'), findsNothing);
  });

  testWidgets('FAB adds the movie to the watchlist', (tester) async {
    when(
      () => useCase(any()),
    ).thenAnswer((_) async => right(buildMovieDetailPage()));

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.bookmark_add_outlined), findsOneWidget);
    await tester.tap(find.byType(FloatingActionButton));

    final captured = verify(() => add(captureAny())).captured.single as Movie;
    expect(captured.id, 1);
  });

  testWidgets('shows a localized failure with retry', (tester) async {
    when(
      () => useCase(any()),
    ).thenAnswer((_) async => left(const NotFoundFailure()));

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.byType(ErrorRetry), findsOneWidget);

    when(
      () => useCase(any()),
    ).thenAnswer((_) async => right(buildMovieDetailPage()));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Cast'), findsOneWidget);
  });
}
