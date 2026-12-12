import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

const String appFontFamily = 'TikTokSans';

TextStyle _style(
  double size,
  FontWeight weight,
  double height, {
  required Color color,
}) {
  return TextStyle(
    fontFamily: appFontFamily,
    fontSize: size,
    fontWeight: weight,
    height: height,
    color: color,
    fontVariations: <FontVariation>[
      FontVariation('wght', weight.value.toDouble()),
    ],
  );
}

/// Typography scale built on the bundled TikTok Sans variable font.
TextTheme appTextTheme(AppPalette palette) {
  final ink = palette.ink;
  final muted = palette.muted;
  return TextTheme(
    displayLarge: _style(57, FontWeight.w600, 1.12, color: ink),
    displayMedium: _style(45, FontWeight.w600, 1.16, color: ink),
    displaySmall: _style(36, FontWeight.w600, 1.2, color: ink),
    headlineLarge: _style(32, FontWeight.w600, 1.25, color: ink),
    headlineMedium: _style(28, FontWeight.w600, 1.28, color: ink),
    headlineSmall: _style(22, FontWeight.w600, 1.32, color: ink),
    titleLarge: _style(18, FontWeight.w600, 1.35, color: ink),
    titleMedium: _style(16, FontWeight.w600, 1.4, color: ink),
    titleSmall: _style(14, FontWeight.w600, 1.4, color: ink),
    bodyLarge: _style(16, FontWeight.w400, 1.5, color: ink),
    bodyMedium: _style(14, FontWeight.w400, 1.45, color: ink),
    bodySmall: _style(12, FontWeight.w400, 1.4, color: muted),
    labelLarge: _style(14, FontWeight.w600, 1.3, color: ink),
    labelMedium: _style(12, FontWeight.w500, 1.3, color: muted),
    labelSmall: _style(11, FontWeight.w500, 1.3, color: muted),
  );
}
