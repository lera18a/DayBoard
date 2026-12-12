import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/features/habits/domain/habit.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class HabitRow extends StatelessWidget {
  const HabitRow({
    super.key,
    required this.habit,
    required this.selectedDate,
    required this.streak,
    required this.isFuture,
    required this.onToggle,
    required this.onHistory,
    required this.onRename,
    required this.onDelete,
  });

  final Habit habit;
  final DateOnly selectedDate;
  final int streak;
  final bool isFuture;
  final VoidCallback onToggle;
  final VoidCallback onHistory;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final completed = habit.isCompleted(selectedDate);
    final theme = Theme.of(context);

    return Container(
      key: Key('habit-row-${habit.id}'),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.appColors.border)),
      ),
      child: Row(
        children: <Widget>[
          Checkbox(
            key: Key('habit-checkbox-${habit.id}'),
            value: completed,
            onChanged: isFuture ? null : (_) => onToggle(),
            semanticLabel: completed
                ? l10n.habitsCompleted
                : l10n.habitsNotCompleted,
          ),
          Expanded(
            child: InkWell(
              onTap: onHistory,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  habit.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: isFuture ? context.appColors.muted : context.appColors.ink,
                  ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: context.appColors.softSurface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: context.appColors.border),
            ),
            child: Text(
              l10n.habitsStreakDays(streak),
              style: theme.textTheme.labelMedium,
            ),
          ),
          PopupMenuButton<String>(
            key: Key('habit-menu-${habit.id}'),
            onSelected: (value) {
              switch (value) {
                case 'history':
                  onHistory();
                case 'rename':
                  onRename();
                case 'delete':
                  onDelete();
              }
            },
            itemBuilder: (context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'history',
                child: Text(l10n.habitsMenuHistory),
              ),
              PopupMenuItem<String>(
                value: 'rename',
                child: Text(l10n.habitsMenuRename),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                child: Text(l10n.habitsDelete),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
