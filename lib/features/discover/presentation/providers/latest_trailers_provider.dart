import 'package:movie_explorer/features/discover/di.dart';
import 'package:movie_explorer/features/discover/domain/entities/movie_trailer.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'latest_trailers_provider.g.dart';

@riverpod
Future<List<MovieTrailer>> latestTrailers(Ref ref) async {
  final result = await ref.watch(getLatestTrailersProvider)();
  return result.fold((failure) => throw failure, (trailers) => trailers);
}
