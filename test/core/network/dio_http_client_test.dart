import 'dart:typed_data';

import 'package:day_board/core/config/app_config.dart';
import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/network/dio_http_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.onFetch);

  final Future<ResponseBody> Function(RequestOptions options) onFetch;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return onFetch(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  const config = AppConfig(currentsApiKey: 'key', vedikaApiKey: 'key');

  DioHttpClient client(Future<ResponseBody> Function(RequestOptions) onFetch) {
    final dio = Dio()..httpClientAdapter = _FakeAdapter(onFetch);
    return DioHttpClient(config: config, dio: dio);
  }

  test('returns a JSON object and forwards headers', () async {
    var seenUri = '';
    String? seenAuthorization;

    final http = client((options) async {
      seenUri = options.uri.toString();
      seenAuthorization = options.headers['Authorization'] as String?;
      return ResponseBody.fromString('{"status":"ok","value":1}', 200);
    });

    final result = await http.getJson(
      Uri.parse('https://example.com/v1/latest-news?language=ru'),
      headers: <String, String>{'Authorization': 'Bearer test'},
    );

    expect(seenUri, 'https://example.com/v1/latest-news?language=ru');
    expect(seenAuthorization, 'Bearer test');
    result.fold(
      (failure) => fail('Expected success, got $failure'),
      (data) => expect(data['value'], 1),
    );
  });

  test('maps an error status through the failure mapper', () async {
    final http = client((options) async {
      return ResponseBody.fromString('{"error":"unauthorized"}', 401);
    });

    final result = await http.getJson(Uri.parse('https://example.com/v1/news'));

    result.fold(
      (failure) => expect(failure, isA<UnauthorizedFailure>()),
      (data) => fail('Expected a failure, got $data'),
    );
  });

  test('rejects a non-object JSON response', () async {
    final http = client((options) async {
      return ResponseBody.fromString('[1,2,3]', 200);
    });

    final result = await http.getJson(Uri.parse('https://example.com/v1/news'));

    result.fold(
      (failure) => expect(failure, isA<UnavailableFailure>()),
      (data) => fail('Expected a failure, got $data'),
    );
  });
}
