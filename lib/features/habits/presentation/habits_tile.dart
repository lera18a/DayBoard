import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/ui/format/app_date_format.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/core/ui/widgets/section_tile.dart';
import 'package:day_board/features/habits/domain/habit.dart';
import 'package:day_board/features/habits/presentation/habit_detail_sheet.dart';
import 'package:day_board/features/habits/presentation/habit_form_sheet.dart';
import 'package:day_board/features/habits/presentation/habit_row.dart';
import 'package:day_board/features/habits/presentation/habits_bloc.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class HabitsTile extends StatelessWidget {
  const HabitsTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionTile(
      key: const Key('habits-tile'),
      title: l10n.habitsTitle,
      icon: Icons.check_circle_outline,
      action: TextButton.icon(
        key: const Key('habits-add-button'),
        onPressed: () => showHabitFormSheet(context),
        icon: Icon(Icons.add, size: 18),
        label: Text(l10n.habitsAddShort),
      ),
      child: BlocBuilder<HabitsBloc, HabitsState>(
        builder: (context, state) {
          if (state is HabitsLoading) {
            return const SizedBox(
              height: 120,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (state is HabitsLoadFailure) {
            return Column(
              children: <Widget>[
                Text(
                  state.failure.localizedMessage(l10n),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    context.read<HabitsBloc>().add(const HabitsStarted());
                  },
                  child: Text(l10n.actionRetry),
                ),
              ],
            );
          }
          if (state is! HabitsReady) {
            return const SizedBox.shrink();
          }

          final bloc = context.read<HabitsBloc>();
          final locale = Localizations.localeOf(context);
          final today = DateOnly.today(bloc.clock.now());
          final isFuture = state.selectedDate.isAfter(today);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                formatDayHeading(state.selectedDate, locale),
                key: const Key('habits-day-title'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (isFuture) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  l10n.habitsFutureHint,
                  key: const Key('habits-future-hint'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 8),
              if (state.habits.isEmpty)
                _EmptyHabits(onAdd: () => showHabitFormSheet(context))
              else
                ...state.habits.map(
                  (habit) => HabitRow(
                    habit: habit,
                    selectedDate: state.selectedDate,
                    streak: habit.streakOn(state.selectedDate),
                    isFuture: isFuture,
                    onToggle: () {
                      bloc.add(
                        HabitToggled(
                          id: habit.id,
                          date: state.selectedDate,
                        ),
                      );
                    },
                    onHistory: () => showHabitDetailSheet(
                      context,
                      habit: habit,
                      selectedDate: state.selectedDate,
                    ),
                    onRename: () =>
                        showHabitFormSheet(context, habit: habit),
                    onDelete: () => _confirmDelete(context, habit),
                  ),
                ),
              if (state.saveFailure != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  state.saveFailure!.localizedMessage(l10n),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.habitsDelete),
        content: Text(l10n.habitsDeleteBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<HabitsBloc>().add(HabitDeleted(habit.id));
    }
  }
}

class _EmptyHabits extends StatelessWidget {
  const _EmptyHabits({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      key: const Key('habits-empty-state'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.softSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: <Widget>[
          Text(
            l10n.habitsEmpty,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: onAdd,
            icon: Icon(Icons.add, size: 18),
            label: Text(l10n.habitsAdd),
          ),
        ],
      ),
    );
  }
}
