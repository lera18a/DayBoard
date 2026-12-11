import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

const String appFontFamily = 'TikTokSans';

TextStyle _style(
  double size,
  FontWeight weight,
  double height, {
  Color color = AppColors.ink,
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
final TextTheme appTextTheme = TextTheme(
  displayLarge: _style(57, FontWeight.w600, 1.12),
  displayMedium: _style(45, FontWeight.w600, 1.16),
  displaySmall: _style(36, FontWeight.w600, 1.2),
  headlineLarge: _style(32, FontWeight.w600, 1.25),
  headlineMedium: _style(28, FontWeight.w600, 1.28),
  headlineSmall: _style(22, FontWeight.w600, 1.32),
  titleLarge: _style(18, FontWeight.w600, 1.35),
  titleMedium: _style(16, FontWeight.w600, 1.4),
  titleSmall: _style(14, FontWeight.w600, 1.4),
  bodyLarge: _style(16, FontWeight.w400, 1.5),
  bodyMedium: _style(14, FontWeight.w400, 1.45),
  bodySmall: _style(12, FontWeight.w400, 1.4, color: AppColors.muted),
  labelLarge: _style(14, FontWeight.w600, 1.3),
  labelMedium: _style(12, FontWeight.w500, 1.3, color: AppColors.muted),
  labelSmall: _style(11, FontWeight.w500, 1.3, color: AppColors.muted),
);
