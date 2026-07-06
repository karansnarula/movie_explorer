import 'package:fpdart/fpdart.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/features/discover/domain/entities/movie_trailer.dart';
import 'package:movie_explorer/features/discover/domain/repositories/discover_repository.dart';

class GetLatestTrailers {
  const GetLatestTrailers(this._repository);

  final DiscoverRepository _repository;

  Future<Either<Failure, List<MovieTrailer>>> call() =>
      _repository.getLatestTrailers();
}
