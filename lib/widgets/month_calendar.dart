import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_only.dart';
import '../utils/formatters.dart';
import 'neumorphic.dart';

/// Kalender bulanan ringkas dengan gaya neumorphism.
class MonthCalendar extends StatefulWidget {
  const MonthCalendar({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
    this.firstDate,
    this.lastDate,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  static const List<String> _weekdayLabels = <String>[
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  late DateTime _displayedMonth;

  DateTime get _today => dateOnly(DateTime.now());

  DateTime get _firstDate => dateOnly(widget.firstDate ?? _today);

  DateTime get _lastDate => dateOnly(
    widget.lastDate ?? DateTime(_today.year + 1, _today.month, _today.day),
  );

  @override
  void initState() {
    super.initState();
    _displayedMonth = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
    );
  }

  @override
  void didUpdateWidget(covariant MonthCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate.year != widget.selectedDate.year ||
        oldWidget.selectedDate.month != widget.selectedDate.month) {
      _displayedMonth = DateTime(
        widget.selectedDate.year,
        widget.selectedDate.month,
      );
    }
  }

  bool get _canGoPrevious {
    final DateTime firstMonth = DateTime(_firstDate.year, _firstDate.month);
    return _displayedMonth.isAfter(firstMonth);
  }

  bool get _canGoNext {
    final DateTime lastMonth = DateTime(_lastDate.year, _lastDate.month);
    return _displayedMonth.isBefore(lastMonth);
  }

  void _changeMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + delta,
      );
    });
  }

  bool _isEnabled(DateTime date) {
    final DateTime value = dateOnly(date);
    return !value.isBefore(_firstDate) && !value.isAfter(_lastDate);
  }

  @override
  Widget build(BuildContext context) {
    final int daysInMonth = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + 1,
      0,
    ).day;
    final int firstWeekday = DateTime(
      _displayedMonth.year,
      _displayedMonth.month,
      1,
    ).weekday;
    final int leadingBlanks = firstWeekday - 1;
    final int totalCells = leadingBlanks + daysInMonth;
    final int rows = (totalCells / 7).ceil();

    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            NeumorphicIconButton(
              icon: Icons.chevron_left_rounded,
              size: 32,
              iconSize: 18,
              onPressed: _canGoPrevious ? () => _changeMonth(-1) : null,
            ),
            Expanded(
              child: Center(
                child: Text(
                  AppDateFormatters.monthYear(_displayedMonth),
                  style: AppTextStyles.cardTitle.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            NeumorphicIconButton(
              icon: Icons.chevron_right_rounded,
              size: 32,
              iconSize: 18,
              onPressed: _canGoNext ? () => _changeMonth(1) : null,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: _weekdayLabels
              .map(
                (String label) => Expanded(
                  child: Center(
                    child: Text(
                      label,
                      style: AppTextStyles.small.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 6),
        Column(
          children: List<Widget>.generate(rows, (int row) {
            return Row(
              children: List<Widget>.generate(7, (int column) {
                final int cellIndex = row * 7 + column;
                final int day = cellIndex - leadingBlanks + 1;
                if (day < 1 || day > daysInMonth) {
                  return const Expanded(child: SizedBox(height: 42));
                }
                final DateTime date = DateTime(
                  _displayedMonth.year,
                  _displayedMonth.month,
                  day,
                );
                final bool selected = dateOnly(widget.selectedDate) == date;
                final bool enabled = _isEnabled(date);
                final bool isToday = date == _today;
                return Expanded(
                  child: SizedBox(
                    height: 42,
                    child: Center(
                      child: GestureDetector(
                        onTap: enabled
                            ? () => widget.onDateChanged(date)
                            : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOutCubic,
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(11),
                            boxShadow: selected
                                ? <BoxShadow>[
                                    BoxShadow(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.28,
                                      ),
                                      offset: const Offset(0, 4),
                                      blurRadius: 8,
                                      spreadRadius: -2,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Text(
                            '$day',
                            style: AppTextStyles.slot.copyWith(
                              fontSize: 12.5,
                              color: selected
                                  ? AppColors.white
                                  : enabled
                                  ? (isToday
                                        ? AppColors.primary
                                        : AppColors.textPrimary)
                                  : AppColors.disabledText,
                              fontWeight: selected || isToday
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            );
          }),
        ),
      ],
    );
  }
}
