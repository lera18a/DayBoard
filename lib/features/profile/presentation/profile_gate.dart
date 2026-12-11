import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/features/dashboard/presentation/dashboard_page.dart';
import 'package:day_board/features/profile/presentation/profile_bloc.dart';
import 'package:day_board/features/profile/presentation/profile_onboarding_page.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class ProfileGate extends StatelessWidget {
  const ProfileGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state is ProfileLoading) {
          return const _ProfileLoadingScreen();
        }
        if (state is ProfileLoadFailure) {
          return _ProfileFailureScreen(failure: state.failure);
        }
        if (state is ProfileLoaded && state.profile != null) {
          return const DashboardPage();
        }
        if (state is ProfileLoaded) {
          return const ProfileOnboardingPage();
        }
        return const _ProfileLoadingScreen();
      },
    );
  }
}

class _ProfileLoadingScreen extends StatelessWidget {
  const _ProfileLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              context.l10n.appName,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

class _ProfileFailureScreen extends StatelessWidget {
  const _ProfileFailureScreen({required this.failure});

  final AppFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.cloud_off_outlined, size: 48),
                const SizedBox(height: 16),
                Text(
                  failure.localizedMessage(l10n),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () {
                    context.read<ProfileBloc>().add(const ProfileStarted());
                  },
                  child: Text(l10n.actionRetry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
