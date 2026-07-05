import 'package:fpdart/fpdart.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/features/home/domain/repositories/home_repository.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

class GetTrendingMovies {
  const GetTrendingMovies(this._repository);

  final HomeRepository _repository;

  Future<Either<Failure, List<Movie>>> call() =>
      _repository.getTrendingMovies();
}
