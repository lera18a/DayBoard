import 'package:day_board/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses Vedika sandbox when no key is configured', () {
    const config = AppConfig(currentsApiKey: '', vedikaApiKey: '');

    expect(config.hasCurrentsKey, isFalse);
    expect(config.isVedikaDemo, isTrue);
    expect(config.vedikaBaseUrl, 'https://api.vedika.io/sandbox');
  });

  test('uses production Vedika when a key is configured', () {
    const config = AppConfig(
      currentsApiKey: 'news-key',
      vedikaApiKey: 'vedika-key',
    );

    expect(config.hasCurrentsKey, isTrue);
    expect(config.isVedikaDemo, isFalse);
    expect(config.vedikaBaseUrl, 'https://api.vedika.io');
  });

  test('treats whitespace-only keys as missing', () {
    const config = AppConfig(currentsApiKey: '  ', vedikaApiKey: '  ');

    expect(config.hasCurrentsKey, isFalse);
    expect(config.isVedikaDemo, isTrue);
  });

  test('environment config is demo by default in tests', () {
    final config = AppConfig.fromEnvironment();

    expect(config.isVedikaDemo, isTrue);
    expect(config.hasCurrentsKey, isFalse);
  });
}
