import 'package:url_launcher/url_launcher.dart';

abstract interface class LinkLauncher {
  Future<bool> open(Uri uri);
}

final class UrlLinkLauncher implements LinkLauncher {
  const UrlLinkLauncher();

  @override
  Future<bool> open(Uri uri) {
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      return Future<bool>.value(false);
    }
    return launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
  }
}
