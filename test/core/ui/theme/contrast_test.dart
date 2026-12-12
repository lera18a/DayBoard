import 'dart:ui';

import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrastRatio(Color first, Color second) {
  final firstLuminance = first.computeLuminance();
  final secondLuminance = second.computeLuminance();
  final lighter = firstLuminance > secondLuminance
      ? firstLuminance
      : secondLuminance;
  final darker = firstLuminance > secondLuminance
      ? secondLuminance
      : firstLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  final pairs = <String, (Color, Color)>{
    'light ink on background': (AppColors.ink, AppColors.background),
    'light ink on soft surface': (AppColors.ink, AppColors.softSurface),
    'light primary on background': (AppColors.primary, AppColors.background),
    'light onPrimary on primary': (AppColors.onPrimary, AppColors.primary),
    'light primaryDark on soft surface': (
      AppColors.primaryDark,
      AppColors.softSurface,
    ),
    'light muted on background': (AppColors.muted, AppColors.background),
    'light muted on soft surface': (AppColors.muted, AppColors.softSurface),
    'light error on background': (AppColors.error, AppColors.background),
    'light success on background': (AppColors.success, AppColors.background),
    'light warning on background': (AppColors.warning, AppColors.background),
    'dark ink on background': (AppDarkColors.ink, AppDarkColors.background),
    'dark ink on soft surface': (
      AppDarkColors.ink,
      AppDarkColors.softSurface,
    ),
    'dark primary on background': (
      AppDarkColors.primary,
      AppDarkColors.background,
    ),
    'dark onPrimary on primary': (
      AppDarkColors.onPrimary,
      AppDarkColors.primary,
    ),
    'dark primaryDark on soft surface': (
      AppDarkColors.primaryDark,
      AppDarkColors.softSurface,
    ),
    'dark muted on background': (AppDarkColors.muted, AppDarkColors.background),
    'dark muted on soft surface': (
      AppDarkColors.muted,
      AppDarkColors.softSurface,
    ),
    'dark error on background': (AppDarkColors.error, AppDarkColors.background),
  };

  for (final entry in pairs.entries) {
    test('${entry.key} meets WCAG AA', () {
      final ratio = _contrastRatio(entry.value.$1, entry.value.$2);
      expect(ratio, greaterThanOrEqualTo(4.5));
    });
  }
}
