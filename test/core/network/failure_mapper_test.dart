import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/network/failure_mapper.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _badResponse(int statusCode, {int? retryAfter}) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: statusCode,
      headers: retryAfter == null
          ? null
          : Headers.fromMap(<String, List<String>>{
              'retry-after': <String>['$retryAfter'],
            }),
    ),
  );
}

DioException _exception(DioExceptionType type) {
  return DioException(
    requestOptions: RequestOptions(path: '/test'),
    type: type,
  );
}

void main() {
  test('maps authorisation, payment and not-found statuses', () {
    expect(mapDioException(_badResponse(401)), isA<UnauthorizedFailure>());
    expect(mapDioException(_badResponse(402)), isA<PaymentRequiredFailure>());
    expect(mapDioException(_badResponse(403)), isA<PaymentRequiredFailure>());
    expect(mapDioException(_badResponse(404)), isA<NotFoundFailure>());
  });

  test('maps validation and server statuses', () {
    expect(mapDioException(_badResponse(400)), isA<InvalidInputFailure>());
    expect(mapDioException(_badResponse(422)), isA<InvalidInputFailure>());

    final server = mapDioException(_badResponse(503));
    expect(server, isA<ServerFailure>());
    expect((server as ServerFailure).statusCode, 503);
  });

  test('maps quota with and without retry-after', () {
    final quota = mapDioException(_badResponse(429, retryAfter: 42));
    expect(quota, isA<QuotaFailure>());
    expect((quota as QuotaFailure).retryAfterSeconds, 42);

    final fallback = mapDioException(_badResponse(429));
    expect((fallback as QuotaFailure).retryAfterSeconds, 60);
  });

  test('maps transport failures', () {
    expect(
      mapDioException(_exception(DioExceptionType.connectionTimeout)),
      isA<TimeoutFailure>(),
    );
    expect(
      mapDioException(_exception(DioExceptionType.receiveTimeout)),
      isA<TimeoutFailure>(),
    );
    expect(
      mapDioException(_exception(DioExceptionType.connectionError)),
      isA<NetworkFailure>(),
    );
    expect(
      mapDioException(_exception(DioExceptionType.unknown)),
      isA<NetworkFailure>(),
    );
    expect(
      mapDioException(_exception(DioExceptionType.cancel)),
      isA<UnknownFailure>(),
    );
  });
}
