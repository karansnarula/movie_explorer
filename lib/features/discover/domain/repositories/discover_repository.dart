import 'package:fpdart/fpdart.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/features/discover/domain/entities/movie_trailer.dart';

// Repository interfaces are the domain/data seam even when single-method:
// they keep DI binding and mocking uniform across features.
// ignore: one_member_abstracts
abstract interface class DiscoverRepository {
  Future<Either<Failure, List<MovieTrailer>>> getLatestTrailers();
}
