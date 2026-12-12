/// Build-time configuration.
///
/// Keys are supplied with `--dart-define` and never committed. Tests and
/// callers can construct a config directly with explicit values.
final class AppConfig {
  const AppConfig({
    required this.currentsApiKey,
    this.horoscopeBackendUrl = 'http://localhost:8082',
    this.currentsBaseUrl = 'https://api.currentsapi.services/v1',
    this.requestTimeout = const Duration(seconds: 15),
    this.newsPageSize = 20,
  });

  factory AppConfig.fromEnvironment() {
    return const AppConfig(
      currentsApiKey: String.fromEnvironment('CURRENTS_API_KEY'),
      horoscopeBackendUrl: String.fromEnvironment(
        'HOROSCOPE_BACKEND_URL',
        defaultValue: 'http://localhost:8082',
      ),
    );
  }

  final String currentsApiKey;
  final String horoscopeBackendUrl;
  final String currentsBaseUrl;
  final Duration requestTimeout;
  final int newsPageSize;

  bool get hasCurrentsKey => currentsApiKey.trim().isNotEmpty;
}
