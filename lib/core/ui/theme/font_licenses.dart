import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

bool _fontLicensesRegistered = false;

/// Registers the bundled TikTok Sans licence so it appears in the app's
/// licence page. Safe to call more than once.
void registerFontLicenses() {
  if (_fontLicensesRegistered) {
    return;
  }
  _fontLicensesRegistered = true;
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const <String>['TikTok Sans'], license);
  });
}
