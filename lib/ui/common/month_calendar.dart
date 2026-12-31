import 'package:material_ui/material_ui.dart';

import '../../domain/day.dart';
import 'format.dart';
import 'scope.dart';
import 'themes.dart';

/// How one day of a calendar looks and reads.
class DayMark {
  const DayMark(this.label, {this.fill, this.icon});

  final String label;
  final Color? fill;
  final IconData? icon;
}

class MonthCalendar extends StatefulWidget {
  const MonthCalendar({super.key, required this.mark, this.onTap, this.onMonth});

  final DayMark Function(Day) mark;
  final ValueChanged<Day>? onTap;
  final ValueChanged<int>? onMonth;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  int? _month;

  void _go(int m) {
    setState(() => _month = m);
    widget.onMonth?.call(m);
  }

  @override
  Widget build(BuildContext context) {
    final today = context.today;
    final month = _month ?? (today.year < 2027 ? 1 : (today.year > 2027 ? 12 : today.month));
    final lang = context.lang;
    final first = Day(2027, month, 1);
    final days = Day.lastOfMonth(2027, month).day;
    final cells = <Day?>[
      for (var i = 1; i < first.weekday; i++) null,
      for (var i = 0; i < days; i++) first.addDays(i),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    return Material(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: month > 1 ? capital(fmtMonth(month - 1, lang)) : null,
                  onPressed: month > 1 ? () => _go(month - 1) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(capital(fmtMonth(month, lang)), textAlign: TextAlign.center, style: context.text.titleLarge),
                ),
                IconButton(
                  tooltip: month < 12 ? capital(fmtMonth(month + 1, lang)) : null,
                  onPressed: month < 12 ? () => _go(month + 1) : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Text(
                        capital(fmtWeekday(const Day(2027, 1, 4).addDays(i), lang)).substring(0, 1),
                        textAlign: TextAlign.center,
                        style: context.text.labelMedium?.copyWith(color: context.colors.muted),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            for (var w = 0; w < cells.length; w += 7)
              Row(children: [for (final d in cells.sublist(w, w + 7)) Expanded(child: _cell(context, d, today))]),
          ],
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, Day? d, Day today) {
    if (d == null) return const SizedBox(height: 44);
    final m = widget.mark(d);
    final future = d.isAfter(today);
    final on = Theme.of(context).colorScheme.onPrimary;
    final tap = widget.onTap == null || future ? null : () => widget.onTap!(d);
    return Semantics(
      label: '${fmtDay(d, context.lang)}, ${m.label}',
      button: tap != null,
      excludeSemantics: true,
      onTap: tap,
      child: InkResponse(
        radius: 24,
        onTap: tap,
        child: SizedBox(
          height: 44,
          child: Center(
            child: Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: m.fill,
                border: d == today ? Border.all(color: context.colors.ink, width: 2) : null,
              ),
              child: m.icon != null
                  ? Icon(m.icon, size: 18, color: on)
                  : Text(
                      '${d.day}',
                      textScaler: TextScaler.noScaling,
                      style: context.text.labelMedium?.copyWith(
                        color: m.fill != null ? on : (future ? context.colors.muted : context.colors.ink),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
