import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/features/calendar/domain/calendar_month.dart';
import 'package:day_board/features/calendar/presentation/calendar_day_cell.dart';
import 'package:day_board/features/calendar/presentation/calendar_l10n.dart';
import 'package:material_ui/material_ui.dart';

class CalendarMonthGrid extends StatelessWidget {
  const CalendarMonthGrid({
    super.key,
    required this.month,
    required this.selectedDate,
    required this.today,
    required this.hasEvents,
    required this.onDaySelected,
    this.compact = false,
  });

  final CalendarMonth month;
  final DateOnly selectedDate;
  final DateOnly today;
  final bool Function(DateOnly date) hasEvents;
  final ValueChanged<DateOnly> onDaySelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final labels = weekdayLabels(locale);
    final days = month.gridDays;

    return Column(
      key: const Key('calendar-grid'),
      children: <Widget>[
        Row(
          children: labels
              .map(
                (label) => Expanded(
                  child: Center(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: context.appColors.muted,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
            childAspectRatio: compact ? 1.18 : 1,
          ),
          itemCount: days.length,
          itemBuilder: (context, index) {
            final date = days[index];
            return CalendarDayCell(
              date: date,
              isInMonth: month.contains(date),
              isSelected: date == selectedDate,
              isToday: date == today,
              hasEvents: hasEvents(date),
              onTap: () => onDaySelected(date),
            );
          },
        ),
      ],
    );
  }
}
