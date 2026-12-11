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
    'ink on white': (AppColors.ink, AppColors.background),
    'ink on soft pink': (AppColors.ink, AppColors.pinkSurface),
    'primary on white': (AppColors.primary, AppColors.background),
    'white on primary': (AppColors.background, AppColors.primary),
    'dark primary on soft pink': (AppColors.primaryDark, AppColors.pinkSurface),
    'muted on white': (AppColors.muted, AppColors.background),
    'muted on soft pink': (AppColors.muted, AppColors.pinkSurface),
    'error on white': (AppColors.error, AppColors.background),
    'success on white': (AppColors.success, AppColors.background),
    'warning on white': (AppColors.warning, AppColors.background),
  };

  for (final entry in pairs.entries) {
    test('${entry.key} meets WCAG AA', () {
      final ratio = _contrastRatio(entry.value.$1, entry.value.$2);
      expect(ratio, greaterThanOrEqualTo(4.5));
    });
  }
}
