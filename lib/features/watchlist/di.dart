import 'package:movie_explorer/features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'package:movie_explorer/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:movie_explorer/features/watchlist/domain/usecases/watchlist_usecases.dart';
import 'package:movie_explorer/shared/database/database_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'di.g.dart';

@riverpod
WatchlistRepository watchlistRepository(Ref ref) =>
    WatchlistRepositoryImpl(ref.watch(appDatabaseProvider).watchlistDao);

@riverpod
WatchWatchlist watchWatchlist(Ref ref) =>
    WatchWatchlist(ref.watch(watchlistRepositoryProvider));

@riverpod
WatchIsInWatchlist watchIsInWatchlist(Ref ref) =>
    WatchIsInWatchlist(ref.watch(watchlistRepositoryProvider));

@riverpod
AddToWatchlist addToWatchlist(Ref ref) =>
    AddToWatchlist(ref.watch(watchlistRepositoryProvider));

@riverpod
RemoveFromWatchlist removeFromWatchlist(Ref ref) =>
    RemoveFromWatchlist(ref.watch(watchlistRepositoryProvider));

@riverpod
ClearWatchlist clearWatchlist(Ref ref) =>
    ClearWatchlist(ref.watch(watchlistRepositoryProvider));
