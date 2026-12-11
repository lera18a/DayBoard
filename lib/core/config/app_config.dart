/// Build-time configuration.
///
/// Keys are supplied with `--dart-define` and never committed. Tests and
/// callers can construct a config directly with explicit values.
final class AppConfig {
  const AppConfig({
    required this.currentsApiKey,
    required this.vedikaApiKey,
    this.currentsBaseUrl = 'https://api.currentsapi.services/v1',
    this.vedikaProductionBaseUrl = 'https://api.vedika.io',
    this.vedikaSandboxBaseUrl = 'https://api.vedika.io/sandbox',
    this.requestTimeout = const Duration(seconds: 15),
    this.newsPageSize = 20,
  });

  factory AppConfig.fromEnvironment() {
    return const AppConfig(
      currentsApiKey: String.fromEnvironment('CURRENTS_API_KEY'),
      vedikaApiKey: String.fromEnvironment('VEDIKA_API_KEY'),
    );
  }

  final String currentsApiKey;
  final String vedikaApiKey;
  final String currentsBaseUrl;
  final String vedikaProductionBaseUrl;
  final String vedikaSandboxBaseUrl;
  final Duration requestTimeout;
  final int newsPageSize;

  bool get hasCurrentsKey => currentsApiKey.trim().isNotEmpty;

  bool get isVedikaDemo => vedikaApiKey.trim().isEmpty;

  String get vedikaBaseUrl {
    return isVedikaDemo ? vedikaSandboxBaseUrl : vedikaProductionBaseUrl;
  }
}
