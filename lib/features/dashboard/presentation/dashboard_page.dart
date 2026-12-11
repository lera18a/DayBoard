import 'package:day_board/features/profile/presentation/profile_tiles_view.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('dashboard-page'),
      appBar: AppBar(title: Text(context.l10n.appName)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: const ProfileTilesView(),
            ),
          ),
        ),
      ),
    );
  }
}
