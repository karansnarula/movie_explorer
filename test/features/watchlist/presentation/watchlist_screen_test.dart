import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_explorer/core/l10n/gen/app_localizations.dart';
import 'package:movie_explorer/core/theme/app_theme.dart';
import 'package:movie_explorer/core/widgets/empty_state.dart';
import 'package:movie_explorer/features/watchlist/di.dart';
import 'package:movie_explorer/features/watchlist/domain/usecases/watchlist_usecases.dart';
import 'package:movie_explorer/features/watchlist/presentation/screens/watchlist_screen.dart';

import '../../../helpers/fixtures.dart';

class MockWatchWatchlist extends Mock implements WatchWatchlist {}

class MockAddToWatchlist extends Mock implements AddToWatchlist {}

class MockRemoveFromWatchlist extends Mock implements RemoveFromWatchlist {}

void main() {
  late MockWatchWatchlist watchWatchlist;
  late MockAddToWatchlist add;
  late MockRemoveFromWatchlist remove;

  setUpAll(() => registerFallbackValue(buildMovie()));

  setUp(() {
    watchWatchlist = MockWatchWatchlist();
    add = MockAddToWatchlist();
    remove = MockRemoveFromWatchlist();
    when(() => add(any())).thenAnswer((_) async => right(unit));
    when(() => remove(any())).thenAnswer((_) async => right(unit));
  });

  Widget buildSubject() => ProviderScope(
    retry: (retryCount, error) => null,
    overrides: [
      watchWatchlistProvider.overrideWithValue(watchWatchlist),
      addToWatchlistProvider.overrideWithValue(add),
      removeFromWatchlistProvider.overrideWithValue(remove),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const WatchlistScreen(),
    ),
  );

  testWidgets('shows the empty state when nothing is saved', (tester) async {
    when(() => watchWatchlist()).thenAnswer((_) => Stream.value(const []));

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text('Your watchlist is empty'), findsOneWidget);
  });

  testWidgets('lists saved movies', (tester) async {
    when(() => watchWatchlist()).thenAnswer(
      (_) => Stream.value([
        buildMovie(posterPath: null),
        buildMovie(id: 2, title: 'Interstellar', posterPath: null),
      ]),
    );

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('Inception'), findsOneWidget);
    expect(find.text('Interstellar'), findsOneWidget);
  });

  testWidgets('swipe removes with an undo snackbar', (tester) async {
    final movie = buildMovie(posterPath: null);
    when(() => watchWatchlist()).thenAnswer((_) => Stream.value([movie]));

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.drag(find.text('Inception'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    verify(() => remove(1)).called(1);
    expect(find.text('Removed from watchlist'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    verify(() => add(movie)).called(1);
  });
}
