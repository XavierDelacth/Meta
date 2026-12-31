import 'day.dart';
import 'insights.dart';
import 'models.dart';
import 'progress.dart';
import 'reminders.dart';

enum RequestKind {
  startWeight, startEnglish, grade, resitDate, examPhoto, monthWeight, quarter, interviewAnswer,
  jobStart, thesisGrade,
}

enum ThesisDate { tcc1Ends, tcc2Starts, tcc2Ends }

/// Something the app is waiting for the user to answer.
class PendingRequest {
  const PendingRequest(this.kind, {this.goalId, this.number, this.interview});

  final RequestKind kind;
  final String? goalId;

  /// Month, quarter, or 1 and 2 for TCC1 and TCC2.
  final int? number;
  final Interview? interview;
}

List<PendingRequest> pendingRequests(AppData d, Day today) {
  final out = <PendingRequest>[];
  if (d.startKg == null) out.add(const PendingRequest(RequestKind.startWeight));
  if (d.englishStart == null) out.add(const PendingRequest(RequestKind.startEnglish));

  for (final g in d.goals.where((g) => g.kind == GoalKind.course)) {
    final r = d.exams[g.id];
    final stage = examStage(r);
    if (stage == ExamStage.passed && r!.photos.isEmpty) {
      out.add(PendingRequest(RequestKind.examPhoto, goalId: g.id));
    }
    if (stage == ExamStage.resit && r!.resitDate == null) {
      out.add(PendingRequest(RequestKind.resitDate, goalId: g.id));
    }
    final from = switch (stage) {
      ExamStage.exam => r?.askAgainOn ?? g.due,
      ExamStage.resit => r!.askAgainOn ?? r.resitDate?.addDays(3),
      ExamStage.special => r!.askAgainOn ?? const Day(2027, 9, 30),
      _ => null,
    };
    if (from != null && !today.isBefore(from)) {
      out.add(PendingRequest(RequestKind.grade, goalId: g.id));
    }
  }

  for (final part in [1, 2]) {
    final from = d.thesis.askAgainOn(part) ?? d.thesis.endOf(part);
    if (d.thesis.gradeOf(part) == null && !today.isBefore(from)) {
      out.add(PendingRequest(RequestKind.thesisGrade, goalId: 'thesis', number: part));
    }
  }

  for (var q = 1; q <= 4; q++) {
    if (!today.isBefore(Day.lastOfMonth(2027, q * 3)) && !quarterDone(d, q)) {
      out.add(PendingRequest(RequestKind.quarter, number: q));
    }
  }

  // Only the latest closed month: older gaps can be filled from the weight page.
  final closed = [
    for (var m = 1; m <= 12; m++)
      if (!today.isBefore(Day.lastOfMonth(2027, m))) m,
  ];
  if (d.startKg != null && closed.isNotEmpty && monthWeight(d, closed.last).closingKg == null) {
    out.add(PendingRequest(RequestKind.monthWeight, number: closed.last));
  }

  for (final i in d.interviews) {
    if (i.status == InterviewStatus.pending && !today.isBefore(i.day.addDays(15))) {
      out.add(PendingRequest(RequestKind.interviewAnswer, interview: i));
    }
    if (i.status == InterviewStatus.accepted && i.startedOn == null) {
      out.add(PendingRequest(RequestKind.jobStart, interview: i));
    }
  }
  return out;
}

class DatedItem {
  const DatedItem(this.day, {this.goalId, this.name, this.phase});

  final Day day;
  final String? goalId;
  final String? name;

  final ThesisDate? phase;
}

/// Every date of the year, for the timeline.
List<DatedItem> yearDates(AppData d) => [
      for (final g in d.goals)
        if (g.due != null && g.kind != GoalKind.habit && g.kind != GoalKind.quarterly && g.kind != GoalKind.monthlyRace && g.kind != GoalKind.thesis)
          DatedItem(g.due!, goalId: g.id),
      DatedItem(d.thesis.phase1End, goalId: 'thesis', phase: ThesisDate.tcc1Ends),
      DatedItem(d.thesis.phase2Start, goalId: 'thesis', phase: ThesisDate.tcc2Starts),
      DatedItem(d.thesis.phase2End, goalId: 'thesis', phase: ThesisDate.tcc2Ends),
      if (d.thesis.defence != null) DatedItem(d.thesis.defence!, goalId: 'thesis'),
      for (final e in d.exams.entries)
        if (e.value.resitDate != null) DatedItem(e.value.resitDate!, goalId: e.key),
      for (final r in d.races) DatedItem(r.day, name: r.name),
      for (final i in d.interviews) DatedItem(i.day, name: i.company),
    ]..sort((a, b) => a.day.compareTo(b.day));

List<DatedItem> upcoming(AppData d, Day today) => [
      for (final x in yearDates(d))
        if (!x.day.isBefore(today) && (x.goalId == null || goalFraction(d, d.goal(x.goalId!)) < 1)) x,
    ];
