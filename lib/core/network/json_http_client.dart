import 'package:day_board/core/domain/app_failure.dart';
import 'package:fpdart/fpdart.dart';

/// Transport-agnostic JSON GET contract used by API clients.
abstract interface class JsonHttpClient {
  Future<Either<AppFailure, Map<String, dynamic>>> getJson(
    Uri uri, {
    Map<String, String>? headers,
    Duration? timeout,
  });
}
