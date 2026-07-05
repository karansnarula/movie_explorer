import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_explorer/core/error/dio_error_mapper.dart';
import 'package:movie_explorer/core/error/failures.dart';

DioException _dioError(
  DioExceptionType type, {
  int? statusCode,
  Object? error,
}) {
  final requestOptions = RequestOptions(path: '/test');
  return DioException(
    requestOptions: requestOptions,
    type: type,
    error: error,
    response: statusCode == null
        ? null
        : Response<void>(
            requestOptions: requestOptions,
            statusCode: statusCode,
          ),
  );
}

void main() {
  group('mapDioError', () {
    test('maps all timeout variants to TimeoutFailure', () {
      const timeouts = [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.transformTimeout,
      ];
      for (final type in timeouts) {
        expect(mapDioError(_dioError(type)), isA<TimeoutFailure>());
      }
    });

    test('maps connection errors and bad certificates to NetworkFailure', () {
      expect(
        mapDioError(_dioError(DioExceptionType.connectionError)),
        isA<NetworkFailure>(),
      );
      expect(
        mapDioError(_dioError(DioExceptionType.badCertificate)),
        isA<NetworkFailure>(),
      );
    });

    test('maps HTTP status codes to specific failures', () {
      expect(
        mapDioError(_dioError(DioExceptionType.badResponse, statusCode: 401)),
        isA<UnauthorizedFailure>(),
      );
      expect(
        mapDioError(_dioError(DioExceptionType.badResponse, statusCode: 404)),
        isA<NotFoundFailure>(),
      );

      final serverFailure = mapDioError(
        _dioError(DioExceptionType.badResponse, statusCode: 500),
      );
      expect(serverFailure, isA<ServerFailure>());
      expect((serverFailure as ServerFailure).statusCode, 500);
    });

    test('maps unhandled statuses to ServerFailure preserving the code', () {
      final failure = mapDioError(
        _dioError(DioExceptionType.badResponse, statusCode: 429),
      );
      expect(failure, isA<ServerFailure>());
      expect((failure as ServerFailure).statusCode, 429);
    });

    test('maps unknown-with-SocketException to NetworkFailure', () {
      expect(
        mapDioError(
          _dioError(
            DioExceptionType.unknown,
            error: const SocketException('no route to host'),
          ),
        ),
        isA<NetworkFailure>(),
      );
    });

    test('maps cancel and plain unknown to UnknownFailure', () {
      expect(
        mapDioError(_dioError(DioExceptionType.cancel)),
        isA<UnknownFailure>(),
      );
      expect(
        mapDioError(_dioError(DioExceptionType.unknown)),
        isA<UnknownFailure>(),
      );
    });
  });
}
