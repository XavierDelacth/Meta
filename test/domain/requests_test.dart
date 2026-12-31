import 'package:flutter_test/flutter_test.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/requests.dart';
import 'package:minha_app/domain/seed.dart';

void main() {
  final seed = seedData();
  final ready = seed.copyWith(startKg: 120, englishStart: EnglishLevel.a1);
  List<String> ask(AppData d, Day day) =>
      [for (final r in pendingRequests(d, day)) '${r.kind.name}${r.goalId ?? r.number ?? ''}'];

  test('first day asks for the starting points', () {
    expect(ask(seed, const Day(2027, 1, 1)), ['startWeight', 'startEnglish']);
  });
  test('grades are asked from their date, unless postponed', () {
    expect(ask(ready, const Day(2027, 2, 27)), isNot(contains('gradephysics2')));
    expect(ask(ready, const Day(2027, 2, 28)), contains('gradephysics2'));
    final later = ready.copyWith(exams: {'physics2': const ExamRecord(askAgainOn: Day(2027, 3, 3))});
    expect(ask(later, const Day(2027, 3, 2)), isNot(contains('gradephysics2')));
    expect(ask(later, const Day(2027, 3, 3)), contains('gradephysics2'));
  });
  test('failed exam asks for the resit date, then its grade', () {
    AppData e(Day? d) => ready.copyWith(exams: {'physics2': ExamRecord(exam: 5, resitDate: d)});
    expect(ask(e(null), const Day(2027, 3, 1)), contains('resitDatephysics2'));
    expect(ask(e(const Day(2027, 3, 20)), const Day(2027, 3, 22)), isNot(contains('gradephysics2')));
    expect(ask(e(const Day(2027, 3, 20)), const Day(2027, 3, 23)), contains('gradephysics2'));
  });
  test('special exam grade is asked from 30 September', () {
    final d = ready.copyWith(exams: {'physics2': const ExamRecord(exam: 5, resit: 5)});
    expect(ask(d, const Day(2027, 9, 29)), isNot(contains('gradephysics2')));
    expect(ask(d, const Day(2027, 9, 30)), contains('gradephysics2'));
  });
  test('passed without a photo asks for it', () {
    final d = ready.copyWith(exams: {'physics2': const ExamRecord(exam: 12)});
    expect(ask(d, const Day(2027, 3, 1)), contains('examPhotophysics2'));
  });
  test('quarter and month close on their last day', () {
    expect(ask(ready, const Day(2027, 3, 30)), isNot(contains('quarter1')));
    expect(ask(ready, const Day(2027, 3, 31)), containsAll(['quarter1', 'monthWeight3']));
    expect(ask(ready, const Day(2027, 3, 31)), isNot(contains('monthWeight1')));
  });
  test('interviews: answer after 15 days, start date once accepted', () {
    AppData i(InterviewStatus s) => ready.copyWith(
        interviews: [Interview(id: 'x', company: 'BAI', day: const Day(2027, 4, 1), status: s)]);
    expect(ask(i(InterviewStatus.pending), const Day(2027, 4, 15)), isNot(contains('interviewAnswer')));
    expect(ask(i(InterviewStatus.pending), const Day(2027, 4, 16)), contains('interviewAnswer'));
    expect(ask(i(InterviewStatus.accepted), const Day(2027, 4, 2)), contains('jobStart'));
  });
  test('next dates are upcoming, unfinished and in order', () {
    final d = ready.copyWith(
      completions: {'angotic': const Completion(day: Day(2027, 6, 1), photo: 'p')},
      races: [const Race(id: 'r', name: 'BAI', day: Day(2027, 6, 5), km: 5)],
    );
    final n = upcoming(d, const Day(2027, 6, 1)).take(3).toList();
    expect(n.map((x) => x.name ?? x.goalId), ['BAI', 'spiderman', 'book2']);
  });
}
