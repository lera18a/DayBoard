import 'package:day_board/core/domain/date_only.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/features/calendar/presentation/calendar_l10n.dart';
import 'package:material_ui/material_ui.dart';

class CalendarDayCell extends StatelessWidget {
  const CalendarDayCell({
    super.key,
    required this.date,
    required this.isInMonth,
    required this.isSelected,
    required this.isToday,
    required this.hasEvents,
    required this.onTap,
  });

  final DateOnly date;
  final bool isInMonth;
  final bool isSelected;
  final bool isToday;
  final bool hasEvents;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final foreground = isSelected
        ? context.appColors.background
        : isInMonth
        ? context.appColors.ink
        : context.appColors.muted.withValues(alpha: 0.55);
    final background = isSelected ? context.appColors.primary : Colors.transparent;
    final borderColor = isToday && !isSelected
        ? context.appColors.primary
        : Colors.transparent;

    return Semantics(
      button: true,
      selected: isSelected,
      label: formatDayHeading(date, locale),
      child: Tooltip(
        message: formatDayHeading(date, locale),
        waitDuration: const Duration(milliseconds: 600),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: Key('calendar-day-${date.iso}'),
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor, width: 1.5),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    '${date.day}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: foreground,
                      fontWeight: isSelected || isToday
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 3),
                  SizedBox(
                    height: 5,
                    child: hasEvents
                        ? Container(
                            key: Key('calendar-event-dot-${date.iso}'),
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? context.appColors.background
                                  : context.appColors.primary,
                              shape: BoxShape.circle,
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
