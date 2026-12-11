import 'package:day_board/core/domain/app_failure.dart';
import 'package:dio/dio.dart';

/// Converts transport exceptions into domain failures.
///
/// No request headers, keys or response bodies are included in the failure
/// cause to keep personal data and secrets out of logs.
AppFailure mapDioException(DioException exception) {
  final response = exception.response;
  final statusCode = response?.statusCode;

  if (statusCode != null) {
    switch (statusCode) {
      case 400:
      case 422:
        return InvalidInputFailure(cause: exception);
      case 401:
        return UnauthorizedFailure(cause: exception);
      case 402:
      case 403:
        return PaymentRequiredFailure(cause: exception);
      case 404:
        return NotFoundFailure();
      case 408:
        return TimeoutFailure(cause: exception);
      case 429:
        return QuotaFailure(
          retryAfterSeconds: _retryAfterSeconds(response),
          cause: exception,
        );
      default:
        if (statusCode >= 500) {
          return ServerFailure(statusCode: statusCode, cause: exception);
        }
        return InvalidInputFailure(cause: exception);
    }
  }

  return switch (exception.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => TimeoutFailure(cause: exception),
    DioExceptionType.connectionError ||
    DioExceptionType.badCertificate => NetworkFailure(cause: exception),
    DioExceptionType.cancel => UnknownFailure(cause: exception),
    DioExceptionType.badResponse => UnavailableFailure(cause: exception),
    DioExceptionType.unknown => NetworkFailure(cause: exception),
  };
}

int _retryAfterSeconds(Response<dynamic>? response) {
  final raw = response?.headers.value('retry-after');
  final parsed = raw == null ? null : int.tryParse(raw.trim());
  return parsed != null && parsed > 0 ? parsed : 60;
}
