import 'package:flutter_test/flutter_test.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/reminders.dart';
import 'package:minha_app/domain/seed.dart';

final _seed = seedData();
final _jan1 = DateTime(2027, 1, 1, 7);

List<String> _at(AppData d, bool Function(Reminder) f, [DateTime? now]) => [
      for (final r in buildReminders(d, now ?? _jan1).where(f))
        '${Day.fromDateTime(r.at).iso.substring(5)} ${r.at.hour}:${r.at.minute.toString().padLeft(2, '0')}',
    ];
bool Function(Reminder) _goal(String id) => (r) => r.goalId == id;
bool Function(Reminder) _kind(ReminderKind k) => (r) => r.kind == k;

void main() {
  test('events: a month, 15 days and the day itself', () {
    expect(_at(_seed, _goal('angotic')), ['05-11 8:00', '05-27 8:00', '06-11 8:00']);
    expect(_at(_seed, _goal('sao_silvestre')), ['11-30 8:00', '12-16 8:00', '12-31 8:00']);
  });
  test('finished goals stay quiet', () {
    final d = _seed.copyWith(
      completions: {'angotic': const Completion(day: Day(2027, 1, 1), photo: 'p')},
      startKg: 120,
      weighIns: [const WeighIn(id: 'w', day: Day(2027, 1, 1), kg: 80)],
    );
    expect(_at(d, _goal('angotic')), isEmpty);
    expect(_at(d, _goal('weight')), isEmpty);
  });
  test('books', () {
    expect(_at(_seed, _goal('book2')), ['03-17 8:00', '04-01 8:00', '06-15 8:00']);
  });

  group('grades', () {
    AppData exam(ExamRecord r) => _seed.copyWith(exams: {'physics2': r});
    final p2 = _goal('physics2');
    test('asked at the end of February, or when postponed', () {
      expect(_at(_seed, p2), ['02-28 20:00']);
      expect(_at(exam(const ExamRecord(askAgainOn: Day(2027, 3, 3))), p2), ['03-03 20:00']);
    });
    test('resit follows its date', () {
      final now = DateTime(2027, 3, 1, 9);
      expect(_at(exam(const ExamRecord(exam: 5, resitDate: Day(2027, 3, 20))), p2, now),
          ['03-05 8:00', '03-20 8:00', '03-23 20:00']);
      expect(_at(exam(const ExamRecord(exam: 5)), p2, now), isEmpty);
    });
    test('special exam grade is asked every 3 days until 15 October', () {
      expect(_at(exam(const ExamRecord(exam: 5, resit: 5)), p2), [
        '09-30 20:00', '10-03 20:00', '10-06 20:00', '10-09 20:00', '10-12 20:00', '10-15 20:00',
      ]);
    });
    test('passed courses stay quiet', () {
      expect(_at(exam(const ExamRecord(exam: 12)), p2), isEmpty);
    });
  });

  test('defence date gives dated reminders', () {
    AppData t(Day? defence) => _seed.copyWith(
          thesis: ThesisRecord(phase1End: _seed.thesis.phase1End, phase2Start: _seed.thesis.phase2Start, defence: defence),
        );
    expect(_at(t(const Day(2027, 11, 20)), _goal('thesis')).skip(6), ['10-20 8:00', '11-05 8:00', '11-20 8:00']);
    // The end of TCC1 always warns.
    expect(_at(t(null), _goal('thesis')), ['01-28 8:00', '02-13 8:00', '02-28 20:00', '06-30 8:00', '07-16 8:00', '07-31 20:00']);
  });

  test('report every 3 days, counted from the last record', () {
    final from10 = _at(_seed.copyWith(lastActivity: const Day(2027, 1, 10)), _kind(ReminderKind.report), DateTime(2027, 1, 10, 9));
    expect(from10.take(3), ['01-13 20:00', '01-16 20:00', '01-19 20:00']);
    expect(_at(_seed, _kind(ReminderKind.report)).first, '01-04 20:00');
  });
  test('an old last record keeps the 3-day rhythm', () {
    final d = _seed.copyWith(lastActivity: const Day(2027, 1, 10));
    expect(_at(d, _kind(ReminderKind.report), DateTime(2027, 1, 14, 9)).first, '01-16 20:00');
  });

  test('quarter review, skipped once complete', () {
    expect(_at(_seed, _kind(ReminderKind.quarter)), ['03-31 20:00', '06-30 20:00', '09-30 20:00', '12-31 20:00']);
    const q = {1: 50};
    final done = _seed.copyWith(
      quarterScores: {'communication': q, 'dance': q, 'say_no': q, 'dress': q},
      englishReviews: {1: const EnglishReview(level: EnglishLevel.a2, using: true)},
      thesis: _seed.thesis.copyWith(reviews: {1: const ThesisReview(own: 8)}),
    );
    expect(_at(done, _kind(ReminderKind.quarter)).first, '06-30 20:00');
  });
  test('weight closes each month end', () {
    final w = _at(_seed, _kind(ReminderKind.weight));
    expect(w.length, 12);
    expect(w[1], '02-28 20:00');
    final done = _seed.copyWith(weighIns: [const WeighIn(id: 'w', day: Day(2027, 1, 31), kg: 100)]);
    expect(_at(done, _kind(ReminderKind.weight)).first, '02-28 20:00');
  });
  test('month without a race warns on day 15; a race brings its own dates', () {
    expect(_at(_seed, _kind(ReminderKind.race)).length, 12);
    final d = _seed.copyWith(races: [const Race(id: 'r', name: 'BAI', day: Day(2027, 4, 20), km: 5)]);
    final all = _at(d, _kind(ReminderKind.race));
    expect(all, isNot(contains('04-15 20:00')));
    expect(all, containsAll(['03-20 8:00', '04-05 8:00', '04-20 8:00']));
  });
  test('interviews', () {
    AppData i(InterviewStatus s) => _seed.copyWith(
        interviews: [Interview(id: 'i', company: 'BAI', day: const Day(2027, 4, 14), status: s)]);
    expect(_at(i(InterviewStatus.pending), _kind(ReminderKind.interview)), ['04-13 20:00', '04-14 8:00', '04-29 20:00']);
    expect(_at(i(InterviewStatus.rejected), _kind(ReminderKind.interview)), isEmpty);
    expect(_at(i(InterviewStatus.accepted), _kind(ReminderKind.interview)), isEmpty);
  });
  test('backup every Sunday', () {
    final b = _at(_seed, _kind(ReminderKind.backup));
    expect(b.first, '01-03 20:00');
    expect(b.length, 52);
  });
  test('switched-off kinds and changed hours', () {
    final d = _seed.copyWith(
      settings: const Settings(eveningHour: 21, eveningMinute: 30, disabledReminders: {ReminderKind.backup}),
    );
    expect(_at(d, _kind(ReminderKind.backup)), isEmpty);
    expect(_at(d, _kind(ReminderKind.report)).first, '01-04 21:30');
  });
  test('first opened in June: nothing in the past, sorted, within the phone limit', () {
    final now = DateTime(2027, 6, 1, 12);
    final all = buildReminders(_seed, now);
    expect(all.every((r) => r.at.isAfter(now)), isTrue);
    expect(all.length, lessThanOrEqualTo(450));
    for (var i = 1; i < all.length; i++) {
      expect(all[i].at.isBefore(all[i - 1].at), isFalse);
    }
  });
  test('nothing after 2027 except postponed grades', () {
    final now = DateTime(2027, 12, 31, 23);
    expect(buildReminders(_seed, now), isEmpty);
    final d = _seed.copyWith(exams: {
      'physics2': const ExamRecord(exam: 5, resit: 5, askAgainOn: Day(2028, 1, 3)),
    });
    expect(_at(d, (_) => true, now), ['01-03 20:00']);
  });
}
