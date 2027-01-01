import 'challenges.dart';
import 'day.dart';
import 'models.dart';
import 'progress.dart';

enum ReminderText {
  monthBefore, halfMonthBefore, today, bookSoon, bookStarts, bookEnding, askGrade, report,
  quarterReview, weightClose, raceMissing, interviewTomorrow, interviewToday, interviewAnswer,
  backup, waterMissing, challengeAsk, challengeKept, challengeMissed, challengeOpen,
}

class Reminder {
  const Reminder({required this.at, required this.kind, required this.text, this.goalId, this.name, this.challenge});

  final DateTime at;
  final ReminderKind kind;
  final ReminderText text;
  final String? goalId;

  /// Race or company name, exactly as typed. Shown instead of the goal's.
  final String? name;
  final Challenge? challenge;
}

/// Android phones refuse more than about 500 pending alarms per app.
const maxReminders = 450;

/// Renewed at every opening and every record, so there is no need for the
/// whole year, which would not fit with the others.
const dailyDaysAhead = 60;
const _yearStart = Day(2027, 1, 1);
const _yearEnd = Day(2027, 12, 31);

/// Every reminder still to come, in order.
List<Reminder> buildReminders(AppData d, DateTime now) {
  final s = d.settings;
  final out = <Reminder>[];

  void add(Day day, ReminderKind kind, ReminderText text,
      {bool evening = false, String? goalId, String? name}) {
    if (s.disabledReminders.contains(kind)) return;
    if (day.isAfter(kind == ReminderKind.grade ? closingDay : _yearEnd)) return;
    final at = evening
        ? day.at(s.eveningHour, s.eveningMinute)
        : day.at(s.morningHour, s.morningMinute);
    if (at.isAfter(now)) out.add(Reminder(at: at, kind: kind, text: text, goalId: goalId, name: name));
  }

  void dated(Day day, ReminderKind kind, {String? goalId, String? name}) {
    add(day.addMonths(-1), kind, ReminderText.monthBefore, goalId: goalId, name: name);
    add(day.addDays(-15), kind, ReminderText.halfMonthBefore, goalId: goalId, name: name);
    add(day, kind, ReminderText.today, goalId: goalId, name: name);
  }

  for (final g in d.goals) {
    if (goalFraction(d, g) >= 1) continue;
    final due = g.due;
    switch (g.kind) {
      case GoalKind.course:
        _grades(d.exams[g.id], due, (day, text, {evening = false}) {
          add(day, ReminderKind.grade, text, evening: evening, goalId: g.id);
        });
      case GoalKind.thesis:
        for (final part in [1, 2]) {
          if (d.thesis.gradeOf(part) != null) continue;
          final end = d.thesis.endOf(part);
          final name = 'TCC$part';
          add(end.addMonths(-1), ReminderKind.datedGoal, ReminderText.monthBefore, goalId: g.id, name: name);
          add(end.addDays(-15), ReminderKind.datedGoal, ReminderText.halfMonthBefore, goalId: g.id, name: name);
          add(d.thesis.askAgainOn(part) ?? end, ReminderKind.grade, ReminderText.askGrade,
              evening: true, goalId: g.id, name: name);
        }
        final defence = d.thesis.defence;
        if (defence != null && d.thesis.grade == null) {
          dated(defence, ReminderKind.datedGoal, goalId: g.id);
        }
      case GoalKind.book:
        final start = g.start;
        if (start != null) {
          add(start.addDays(-15), ReminderKind.book, ReminderText.bookSoon, goalId: g.id);
          add(start, ReminderKind.book, ReminderText.bookStarts, goalId: g.id);
        }
        if (due != null) {
          add(due.addDays(-15), ReminderKind.book, ReminderText.bookEnding, goalId: g.id);
        }
      case GoalKind.photo || GoalKind.weight || GoalKind.job || GoalKind.percent || GoalKind.english:
        if (due != null) dated(due, ReminderKind.datedGoal, goalId: g.id);
      case GoalKind.habit || GoalKind.quarterly || GoalKind.monthlyRace:
        break;
    }
  }

  final today = Day.fromDateTime(now);
  var report = (d.lastActivity ?? _yearStart).addDays(3);
  if (report.isBefore(today)) {
    report = report.addDays((today.differenceInDays(report) / 3).ceil() * 3);
  }
  for (; !report.isAfter(_yearEnd); report = report.addDays(3)) {
    add(report, ReminderKind.report, ReminderText.report, evening: true);
  }

  for (var q = 1; q <= 4; q++) {
    if (quarterDone(d, q)) continue;
    add(Day.lastOfMonth(2027, q * 3), ReminderKind.quarter, ReminderText.quarterReview, evening: true);
  }

  for (var m = 1; m <= 12; m++) {
    final last = Day.lastOfMonth(2027, m);
    if (!d.weighIns.any((w) => w.day == last)) {
      add(last, ReminderKind.weight, ReminderText.weightClose, evening: true);
    }
    if (!d.races.any((r) => r.day.year == 2027 && r.day.month == m)) {
      add(Day(2027, m, 15), ReminderKind.race, ReminderText.raceMissing, evening: true);
    }
  }
  for (final r in d.races.where((r) => r.photo == null)) {
    dated(r.day, ReminderKind.race, goalId: 'monthly_race', name: r.name);
  }

  for (final i in d.interviews.where((i) => i.status == InterviewStatus.pending)) {
    add(i.day.addDays(-1), ReminderKind.interview, ReminderText.interviewTomorrow, evening: true, name: i.company);
    add(i.day, ReminderKind.interview, ReminderText.interviewToday, name: i.company);
    add(i.day.addDays(15), ReminderKind.interview, ReminderText.interviewAnswer, evening: true, name: i.company);
  }

  for (var day = const Day(2027, 1, 3); !day.isAfter(_yearEnd); day = day.addDays(7)) {
    add(day, ReminderKind.backup, ReminderText.backup, evening: true);
  }

  if (!s.disabledReminders.contains(ReminderKind.challenge)) {
    for (final c in d.challenges) {
      // The morning after the last day, even if that is already 2028.
      final at = c.end.addDays(1).at(s.morningHour, s.morningMinute);
      if (!at.isAfter(now)) continue;
      final text = switch (challengeResult(c)) {
        ChallengeState.kept => ReminderText.challengeKept,
        ChallengeState.missed => ReminderText.challengeMissed,
        _ => ReminderText.challengeOpen,
      };
      out.add(Reminder(at: at, kind: ReminderKind.challenge, text: text, name: c.name, challenge: c));
    }
  }

  out.sort(_byTime);
  final kept = out.take(maxReminders).toList();
  return (kept..addAll(_daily(d, now).take(maxReminders - kept.length)))..sort(_byTime);
}

int _byTime(Reminder a, Reminder b) => a.at.compareTo(b.at);

/// The questions of each coming day, the nearest first.
List<Reminder> _daily(AppData d, DateTime now) =>
    [..._water(d, now), for (final c in d.challenges) ..._questions(d, c, now)]..sort(_byTime);

/// 21:00 of each day of a challenge with no answer.
Iterable<Reminder> _questions(AppData d, Challenge c, DateTime now) sync* {
  if (d.settings.disabledReminders.contains(ReminderKind.challenge)) return;
  final today = Day.fromDateTime(now);
  final first = today.isBefore(c.start) ? c.start : today;
  for (var i = 0; i < dailyDaysAhead; i++) {
    final day = first.addDays(i);
    if (day.isAfter(c.end)) return;
    final at = day.at(21, 0);
    if (c.answers.containsKey(day) || !at.isAfter(now)) continue;
    yield Reminder(
        at: at, kind: ReminderKind.challenge, text: ReminderText.challengeAsk, name: c.name, challenge: c);
  }
}

/// 20:30 of each coming day with no water recorded.
Iterable<Reminder> _water(AppData d, DateTime now) sync* {
  if (d.settings.disabledReminders.contains(ReminderKind.water)) return;
  final today = Day.fromDateTime(now);
  final first = today.isBefore(_yearStart) ? _yearStart : today;
  for (var i = 0; i < dailyDaysAhead; i++) {
    final day = first.addDays(i);
    if (day.isAfter(_yearEnd)) return;
    final at = day.at(20, 30);
    if (d.water.containsKey(day) || !at.isAfter(now)) continue;
    yield Reminder(at: at, kind: ReminderKind.water, text: ReminderText.waterMissing);
  }
}

/// Whether every question of a quarter has been answered.
bool quarterDone(AppData d, int q) =>
    d.goals
        .where((g) => g.kind == GoalKind.quarterly)
        .every((g) => d.quarterScores[g.id]?.containsKey(q) ?? false) &&
    d.englishReviews.containsKey(q) &&
    d.thesis.reviews.containsKey(q);

void _grades(ExamRecord? r, Day? due, void Function(Day, ReminderText, {bool evening}) add) {
  final stage = examStage(r);
  if (stage == ExamStage.passed || stage == ExamStage.failed) return;
  final resit = stage == ExamStage.resit ? r!.resitDate : null;
  if (resit != null) {
    add(resit.addDays(-15), ReminderText.halfMonthBefore);
    add(resit, ReminderText.today);
  }
  if (r?.askAgainOn != null) {
    add(r!.askAgainOn!, ReminderText.askGrade, evening: true);
    return;
  }
  switch (stage) {
    case ExamStage.exam:
      if (due != null) add(due, ReminderText.askGrade, evening: true);
    case ExamStage.resit:
      if (resit != null) add(resit.addDays(3), ReminderText.askGrade, evening: true);
    default:
      for (var day = const Day(2027, 9, 30); !day.isAfter(const Day(2027, 10, 15)); day = day.addDays(3)) {
        add(day, ReminderText.askGrade, evening: true);
      }
  }
}
