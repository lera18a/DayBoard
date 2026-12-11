import 'package:day_board/app.dart';
import 'package:day_board/core/di/dependency_injector.dart';
import 'package:day_board/core/ui/theme/font_licenses.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  await initializeDateFormatting();
  final dependencies = await DependencyInjector.create();
  runApp(DayBoardApp(dependencies: dependencies));
}
