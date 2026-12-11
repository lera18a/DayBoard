import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/core/ui/theme/app_theme.dart';
import 'package:day_board/core/ui/theme/app_typography.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('theme exposes the palette and TikTok Sans', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(body: SizedBox.shrink()),
      ),
    );

    final context = tester.element(find.byType(Scaffold));
    final theme = Theme.of(context);

    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
    expect(theme.textTheme.bodyMedium?.fontFamily, appFontFamily);
    expect(theme.textTheme.headlineMedium?.fontFamily, appFontFamily);
    expect(
      theme.textTheme.bodyMedium?.fontVariations?.single.axis,
      'wght',
    );
    expect(
      theme.textTheme.bodyMedium?.fontVariations?.single.value,
      400,
    );
    expect(
      theme.textTheme.headlineMedium?.fontVariations?.single.value,
      600,
    );
  });

  testWidgets('font and licence assets are bundled', (tester) async {
    final font = await rootBundle.load('assets/fonts/TikTokSans.ttf');
    final license = await rootBundle.loadString('assets/fonts/OFL.txt');

    expect(font.lengthInBytes, greaterThan(700000));
    expect(license, contains('SIL OPEN FONT LICENSE'));
  });
}
