import 'dart:io';

import 'package:dio/dio.dart';
import 'package:movie_explorer/core/error/failures.dart';

/// Translates a [DioException] into a typed [Failure] by exception type and
/// HTTP status. The single funnel for network error classification — data
/// sources must never leak raw Dio errors (or `e.toString()`) past this point.
Failure mapDioError(DioException exception) => switch (exception.type) {
  DioExceptionType.connectionTimeout ||
  DioExceptionType.sendTimeout ||
  DioExceptionType.receiveTimeout ||
  DioExceptionType.transformTimeout => const TimeoutFailure(),
  DioExceptionType.connectionError ||
  DioExceptionType.badCertificate => const NetworkFailure(),
  DioExceptionType.badResponse => _fromStatusCode(
    exception.response?.statusCode,
  ),
  DioExceptionType.cancel => const UnknownFailure(),
  DioExceptionType.unknown when exception.error is SocketException =>
    const NetworkFailure(),
  DioExceptionType.unknown => const UnknownFailure(),
};

Failure _fromStatusCode(int? statusCode) => switch (statusCode) {
  401 => const UnauthorizedFailure(),
  404 => const NotFoundFailure(),
  _ => ServerFailure(statusCode: statusCode),
};
