import 'package:day_board/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('detects the Currents key', () {
    const config = AppConfig(currentsApiKey: 'news-key');

    expect(config.hasCurrentsKey, isTrue);
  });

  test('treats a whitespace-only Currents key as missing', () {
    const config = AppConfig(currentsApiKey: '  ');

    expect(config.hasCurrentsKey, isFalse);
  });

  test('defaults the horoscope backend to localhost:8082', () {
    const config = AppConfig(currentsApiKey: '');

    expect(config.horoscopeBackendUrl, 'http://localhost:8082');
  });

  test('accepts a custom horoscope backend URL', () {
    const config = AppConfig(
      currentsApiKey: '',
      horoscopeBackendUrl: 'http://localhost:9000',
    );

    expect(config.horoscopeBackendUrl, 'http://localhost:9000');
  });

  test('environment config is empty by default in tests', () {
    final config = AppConfig.fromEnvironment();

    expect(config.hasCurrentsKey, isFalse);
    expect(config.horoscopeBackendUrl, 'http://localhost:8082');
  });
}
