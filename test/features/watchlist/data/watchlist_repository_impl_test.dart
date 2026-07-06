import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_explorer/features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'package:movie_explorer/shared/database/app_database.dart';

import '../../../helpers/fixtures.dart';

void main() {
  late AppDatabase database;
  late WatchlistRepositoryImpl repository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    // Ticks one second per call so addedAt ordering is deterministic.
    var tick = DateTime(2026, 7, 6);
    repository = WatchlistRepositoryImpl(
      database.watchlistDao,
      now: () => tick = tick.add(const Duration(seconds: 1)),
    );
  });

  tearDown(() => database.close());

  test('add → watchAll emits the movie, newest first', () async {
    final first = buildMovie(title: 'First');
    final second = buildMovie(id: 2, title: 'Second');

    await repository.add(first);
    await repository.add(second);

    final movies = await repository.watchAll().first;
    expect(movies.map((m) => m.title), ['Second', 'First']);
  });

  test('add is idempotent per movie id', () async {
    await repository.add(buildMovie());
    await repository.add(buildMovie(title: 'Updated'));

    final movies = await repository.watchAll().first;
    expect(movies, hasLength(1));
    expect(movies.single.title, 'Updated');
  });

  test('watchContains tracks membership reactively', () async {
    expect(await repository.watchContains(1).first, isFalse);

    await repository.add(buildMovie());
    expect(await repository.watchContains(1).first, isTrue);

    await repository.remove(1);
    expect(await repository.watchContains(1).first, isFalse);
  });

  test('clear empties the list', () async {
    await repository.add(buildMovie());
    await repository.add(buildMovie(id: 2));

    final result = await repository.clear();

    expect(result.isRight(), isTrue);
    expect(await repository.watchAll().first, isEmpty);
  });
}
