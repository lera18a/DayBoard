import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/ui/format/app_date_format.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/features/habits/domain/habit.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showHabitDetailSheet(
  BuildContext context, {
  required Habit habit,
  required DateOnly selectedDate,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => HabitDetailSheet(
      habit: habit,
      selectedDate: selectedDate,
    ),
  );
}

class HabitDetailSheet extends StatelessWidget {
  const HabitDetailSheet({
    super.key,
    required this.habit,
    required this.selectedDate,
  });

  final Habit habit;
  final DateOnly selectedDate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final history = habit.historyEndingOn(selectedDate);
    final streak = habit.streakOn(selectedDate);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        key: const Key('habit-detail-sheet'),
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(habit.title, style: theme.textTheme.titleLarge),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: l10n.actionClose,
                  icon: Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${l10n.habitsStreakLabel}: ${l10n.habitsStreakDays(streak)}',
              key: const Key('habit-streak-label'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: context.appColors.muted,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.habitsHistoryTitle,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 10,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
                childAspectRatio: 1,
              ),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final entry = history[index];
                final tooltip =
                    '${formatDateLong(entry.date, locale)} · '
                    '${entry.completed ? l10n.habitsCompleted : l10n.habitsNotCompleted}';
                return Tooltip(
                  message: tooltip,
                  child: Container(
                    key: Key('habit-history-${entry.date.iso}'),
                    decoration: BoxDecoration(
                      color: entry.completed
                          ? context.appColors.primary
                          : context.appColors.softSurface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: entry.completed
                            ? context.appColors.primary
                            : context.appColors.border,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${entry.date.day}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: entry.completed
                            ? context.appColors.background
                            : context.appColors.muted,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
