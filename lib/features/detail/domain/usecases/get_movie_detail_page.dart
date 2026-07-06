import 'package:fpdart/fpdart.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/features/detail/domain/entities/movie_detail_page.dart';
import 'package:movie_explorer/features/detail/domain/repositories/detail_repository.dart';

class GetMovieDetailPage {
  const GetMovieDetailPage(this._repository);

  final DetailRepository _repository;

  /// Fetches all four sections in parallel. Only the detail itself is
  /// required — a failed cast/trailers/similar call degrades to an empty
  /// section instead of failing the whole page.
  Future<Either<Failure, MovieDetailPage>> call(int movieId) async {
    final (detail, credits, trailers, similar) = await (
      _repository.getMovieDetail(movieId),
      _repository.getCredits(movieId),
      _repository.getTrailers(movieId),
      _repository.getSimilar(movieId),
    ).wait;

    return detail.map(
      (movieDetail) => MovieDetailPage(
        detail: movieDetail,
        cast: credits.getOrElse((_) => const []),
        trailers: trailers.getOrElse((_) => const []),
        similar: similar.getOrElse((_) => const []),
      ),
    );
  }
}
