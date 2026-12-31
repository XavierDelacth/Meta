import 'day.dart';
import 'models.dart';
import 'pace.dart';

/// Consecutive marked days ending today, or yesterday if today is still open.
int streak(Set<Day> marks, Day today) {
  var day = marks.contains(today) ? today : today.addDays(-1);
  var n = 0;
  while (marks.contains(day)) {
    n++;
    day = day.addDays(-1);
  }
  return n;
}

class MonthWeight {
  const MonthWeight({
    required this.closingKg,
    required this.changeKg,
    required this.totalLost,
    required this.plannedTotal,
  });

  /// Last weigh-in of the month.
  final double? closingKg;

  /// Against the last weigh-in before the month; negative is a loss.
  final double? changeKg;
  final double? totalLost;
  final double plannedTotal;
}

MonthWeight monthWeight(AppData d, int month) {
  final first = Day(2027, month, 1);
  final last = Day.lastOfMonth(2027, month);
  double? closing;
  var before = d.startKg;
  for (final w in [...d.weighIns]..sort((a, b) => a.day.compareTo(b.day))) {
    if (w.day.isBefore(first)) before = w.kg;
    if (!w.day.isBefore(first) && !w.day.isAfter(last)) closing = w.kg;
  }
  return MonthWeight(
    closingKg: closing,
    changeKg: closing == null || before == null ? null : closing - before,
    totalLost: closing == null || d.startKg == null ? null : d.startKg! - closing,
    plannedTotal: plannedLoss(last),
  );
}

/// Whether each day had gym, and if that day included cardio.
Map<Day, bool> gymDays(AppData d) {
  final days = <Day, bool>{};
  for (final e in d.diary.where((e) => e.type == DiaryType.gym)) {
    days[e.day] = (days[e.day] ?? false) || (e.cardio ?? false);
  }
  return days;
}

({int gym, int cardio}) gymTotals(AppData d, int month) {
  final days = gymDays(d).entries.where((e) => e.key.year == 2027 && e.key.month == month);
  return (gym: days.length, cardio: days.where((e) => e.value).length);
}

bool inQuarter(Day d, int quarter) => d.year == 2027 && d.quarter == quarter;

({int pieces, double? average, Map<String, int> byType}) clothingReport(AppData d, int quarter) {
  final items =
      d.diary.where((e) => e.type == DiaryType.clothing && inQuarter(e.day, quarter)).toList();
  final ratings = [for (final e in items) ?e.rating];
  final byType = <String, int>{};
  for (final e in items) {
    final t = e.clothingType ?? 'other';
    byType[t] = (byType[t] ?? 0) + 1;
  }
  return (
    pieces: items.length,
    average: ratings.isEmpty ? null : ratings.reduce((a, b) => a + b) / ratings.length,
    byType: byType,
  );
}

Iterable<DiaryEntry> _gym(AppData d) =>
    d.diary.where((e) => e.type == DiaryType.gym && e.day.year == 2027);

int cardioMinutes(AppData d, int month) =>
    _gym(d).where((e) => e.day.month == month).fold(0, (s, e) => s + (e.minutes ?? 0));

/// Days each exercise was done in 2027, the most frequent first.
List<(String, int)> exerciseDays(AppData d) {
  final days = {for (final k in exerciseKeys) k: <Day>{}};
  for (final e in _gym(d)) {
    for (final x in e.exercises) {
      days[x]?.add(e.day);
    }
  }
  return [for (final e in days.entries) if (e.value.isNotEmpty) (e.key, e.value.length)]
    ..sort((a, b) {
      final byDays = b.$2.compareTo(a.$2);
      return byDays != 0 ? byDays : exerciseKeys.indexOf(a.$1).compareTo(exerciseKeys.indexOf(b.$1));
    });
}
