import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:movie_explorer/core/error/dio_error_mapper.dart';
import 'package:movie_explorer/core/error/failures.dart';

/// Runs a remote call and folds its exceptions into the standard `Failure`s.
Future<Either<Failure, T>> guardRemote<T>(Future<T> Function() action) async {
  try {
    return right(await action());
  } on DioException catch (exception) {
    return left(mapDioError(exception));
  } on Exception {
    return left(const UnknownFailure());
  }
}

/// Same, for local database calls.
Future<Either<Failure, T>> guardCache<T>(Future<T> Function() action) async {
  try {
    return right(await action());
  } on Exception {
    return left(const CacheFailure());
  }
}
