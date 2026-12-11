import 'dart:convert';

import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/network/failure_mapper.dart';
import 'package:day_board/core/network/json_http_client.dart';
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

/// Dio-backed [JsonHttpClient].
final class DioHttpClient implements JsonHttpClient {
  DioHttpClient({required AppConfig config, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: config.requestTimeout,
              receiveTimeout: config.requestTimeout,
              sendTimeout: config.requestTimeout,
              responseType: ResponseType.json,
            ),
          );

  final Dio _dio;

  @override
  Future<Either<AppFailure, Map<String, dynamic>>> getJson(
    Uri uri, {
    Map<String, String>? headers,
    Duration? timeout,
  }) async {
    try {
      final response = await _dio.getUri<dynamic>(
        uri,
        options: Options(
          headers: headers,
          receiveTimeout: timeout,
          sendTimeout: timeout,
        ),
      );
      final raw = response.data;
      final data = raw is String ? jsonDecode(raw) : raw;
      if (data is Map<String, dynamic>) {
        return Right(data);
      }
      if (data is Map) {
        return Right(Map<String, dynamic>.from(data));
      }
      return Left(
        UnavailableFailure(
          cause: StateError('Expected a JSON object, got ${data.runtimeType}'),
        ),
      );
    } on FormatException catch (error, stackTrace) {
      return Left(UnavailableFailure(cause: error, stackTrace: stackTrace));
    } on DioException catch (error) {
      return Left(mapDioException(error));
    } on Object catch (error, stackTrace) {
      return Left(UnknownFailure(cause: error, stackTrace: stackTrace));
    }
  }
}
