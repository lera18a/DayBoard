import 'package:day_board/features/habits/domain/habit.dart';
import 'package:day_board/features/habits/domain/habit_validation.dart';
import 'package:day_board/features/habits/presentation/habits_bloc.dart';
import 'package:day_board/features/habits/presentation/habits_l10n.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showHabitFormSheet(BuildContext context, {Habit? habit}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => HabitFormSheet(habit: habit),
  );
}

class HabitFormSheet extends StatefulWidget {
  const HabitFormSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<HabitFormSheet> {
  late final TextEditingController _controller;
  HabitValidationError? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.habit?.title ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final state = context.read<HabitsBloc>().state;
    if (state is! HabitsReady) {
      return;
    }
    final error = validateHabitTitle(
      _controller.text,
      state.habits,
      ignoreId: widget.habit?.id,
    );
    if (error != null) {
      setState(() {
        _error = error;
      });
      return;
    }

    final title = _controller.text.trim();
    if (widget.habit == null) {
      context.read<HabitsBloc>().add(HabitCreated(title));
    } else {
      context.read<HabitsBloc>().add(
        HabitRenamed(id: widget.habit!.id, title: title),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      widget.habit == null
                          ? l10n.habitsNew
                          : l10n.habitsEdit,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: l10n.actionClose,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('habit-name-field'),
                controller: _controller,
                autofocus: true,
                maxLength: maxHabitTitleLength,
                onChanged: (_) {
                  if (_error != null) {
                    setState(() {
                      _error = null;
                    });
                  }
                },
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  labelText: l10n.habitsName,
                  counterText: '',
                  errorText: _error?.message(l10n),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  const Spacer(),
                  FilledButton(
                    key: const Key('habit-save-button'),
                    onPressed: _save,
                    child: Text(l10n.actionSave),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
