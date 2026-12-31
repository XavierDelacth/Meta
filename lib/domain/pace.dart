import 'day.dart';
import 'models.dart';
import 'progress.dart';

const _yearStart = Day(2027, 1, 1);

/// Share of [g] that should be done by the end of [today], 0..1.
double expectedFraction(Goal g, Day today) {
  if (today.isBefore(_yearStart)) return 0;
  final due = g.due ?? const Day(2027, 12, 31);
  switch (g.kind) {
    case GoalKind.course || GoalKind.job || GoalKind.photo:
      return today.isBefore(due) ? 0 : 1;
    case GoalKind.weight:
      return plannedLoss(today) / targetLossKg;
    case GoalKind.quarterly || GoalKind.thesis:
      return [3, 6, 9, 12].where((m) => !today.isBefore(Day.lastOfMonth(2027, m))).length / 4;
    case GoalKind.monthlyRace:
      return _monthsEnded(today) / 12;
    case GoalKind.english || GoalKind.habit || GoalKind.percent || GoalKind.book:
      final start = g.start ?? _yearStart;
      if (today.isBefore(start)) return 0;
      if (!today.isBefore(due)) return 1;
      return (today.differenceInDays(start) + 1) / (due.differenceInDays(start) + 1);
  }
}

int _monthsEnded(Day today) => [
      for (var m = 1; m <= 12; m++)
        if (!today.isBefore(Day.lastOfMonth(2027, m))) m,
    ].length;

double expectedPercent(AppData d, Day today) =>
    d.goals.fold(0.0, (s, g) => s + expectedFraction(g, today) * g.weight / 100);

/// Kilos the plan expects to be lost by [day]: 4 a month until October.
double plannedLoss(Day day) {
  if (day.isBefore(_yearStart)) return 0;
  if (!day.isBefore(const Day(2027, 10, 31))) return targetLossKg;
  return 4 * (day.month - 1 + day.day / Day.lastOfMonth(2027, day.month).day);
}
