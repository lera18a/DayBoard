import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/network/json_http_client.dart';
import 'package:fpdart/fpdart.dart';

typedef JsonHandler =
    Future<Either<AppFailure, Map<String, dynamic>>> Function(
      Uri uri,
      Map<String, String>? headers,
    );

final class FakeJsonHttpClient implements JsonHttpClient {
  FakeJsonHttpClient(this.handler);

  final JsonHandler handler;
  int calls = 0;
  Uri? lastUri;
  Map<String, String>? lastHeaders;

  @override
  Future<Either<AppFailure, Map<String, dynamic>>> getJson(
    Uri uri, {
    Map<String, String>? headers,
    Duration? timeout,
  }) {
    calls += 1;
    lastUri = uri;
    lastHeaders = headers;
    return handler(uri, headers);
  }
}
