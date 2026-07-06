import 'package:movie_explorer/features/detail/di.dart';
import 'package:movie_explorer/features/detail/domain/entities/movie_detail_page.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'movie_detail_page_provider.g.dart';

@riverpod
Future<MovieDetailPage> movieDetailPage(Ref ref, int movieId) async {
  final result = await ref.watch(getMovieDetailPageProvider)(movieId);
  return result.fold((failure) => throw failure, (page) => page);
}
