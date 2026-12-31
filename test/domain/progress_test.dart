import 'package:flutter_test/flutter_test.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/progress.dart';
import 'package:minha_app/domain/seed.dart';

const _day = Day(2027, 6, 1);
final _seed = seedData();

double _pts(AppData d, String id) => goalPoints(d, d.goal(id));

AppData _exam(ExamRecord r) => _seed.copyWith(exams: {'physics2': r});

AppData _bothPassed({Day? defence, double? grade, int? average}) => _seed.copyWith(
      exams: {
        'physics1': const ExamRecord(exam: 12),
        'physics2': const ExamRecord(exam: 12),
      },
      thesis: ThesisRecord(
        phase1End: _seed.thesis.phase1End,
        phase2Start: _seed.thesis.phase2Start,
        defence: defence,
        grade: grade,
        reviews: average == null
            ? const {}
            : {for (var q = 1; q <= 4; q++) q: ThesisReview(own: average)},
      ),
    );

/// Every goal of 2027 achieved in full.
AppData completeYear() {
  final d = _bothPassed(defence: const Day(2027, 11, 20), grade: 18);
  final year = {for (var i = 0; i < 365; i++) const Day(2027, 1, 1).addDays(i)};
  const full = {1: 100, 2: 100, 3: 100, 4: 100};
  return d.copyWith(
    exams: {
      'physics1': const ExamRecord(exam: 12, photos: ['a']),
      'physics2': const ExamRecord(exam: 12, photos: ['b']),
    },
    habits: {'pray_morning': year, 'pray_night': year, 'bible': year},
    startKg: 120,
    weighIns: [const WeighIn(id: 'w', day: Day(2027, 10, 31), kg: 80)],
    quarterScores: {'communication': full, 'dance': full, 'say_no': full, 'dress': full},
    englishStart: EnglishLevel.a1,
    englishReviews: {4: const EnglishReview(level: EnglishLevel.b2, using: true)},
    interviews: [
      const Interview(id: 'i', company: 'X', day: _day, status: InterviewStatus.accepted, startedOn: _day),
    ],
    races: [
      for (var m = 1; m <= 12; m++) Race(id: '$m', name: 'R', day: Day(2027, m, 5), km: 5, photo: 'p'),
    ],
    percents: {'excel': 100, 'oracle': 100},
    books: {for (var b = 1; b <= 4; b++) 'book$b': const BookProgress(read: 200, total: 200)},
    completions: {
      for (final g in d.goals.where((g) => g.kind == GoalKind.photo))
        g.id: const Completion(day: _day, photo: 'p'),
    },
  );
}

void main() {
  group('courses', () {
    test('9.5 passes; points need a photo', () {
      final bare = _exam(const ExamRecord(exam: 9.5));
      expect(examStage(bare.exams['physics2']), ExamStage.passed);
      expect(_pts(bare, 'physics2'), 0);
      expect(_pts(_exam(const ExamRecord(exam: 9.5, photos: ['a'])), 'physics2'), 7);
    });
    test('failing opens the next stage', () {
      expect(examStage(null), ExamStage.exam);
      expect(examStage(const ExamRecord(exam: 9.4)), ExamStage.resit);
      expect(examStage(const ExamRecord(exam: 5, resit: 5)), ExamStage.special);
      expect(examStage(const ExamRecord(exam: 5, resit: 5, special: 9.4)), ExamStage.failed);
    });
    test('resit is worth the full weight', () {
      expect(_pts(_exam(const ExamRecord(exam: 5, resit: 9.5, photos: ['a'])), 'physics2'), 7);
    });
    test('failing everything gives nothing', () {
      expect(_pts(_exam(const ExamRecord(exam: 5, resit: 5, special: 9.4, photos: ['a'])), 'physics2'), 0);
    });
  });

  group('thesis', () {
    test('defence needs both courses, photos or not', () {
      expect(defenceUnlocked(_exam(const ExamRecord(exam: 12))), isFalse);
      expect(defenceUnlocked(_bothPassed()), isTrue);
    });
    test('a locked defence is ignored but reviews still count', () {
      final d = _exam(const ExamRecord(exam: 12)).copyWith(
        thesis: ThesisRecord(
          phase1End: _seed.thesis.phase1End,
          phase2Start: _seed.thesis.phase2Start,
          defence: _day,
          grade: 18,
          reviews: const {1: ThesisReview(own: 8)},
        ),
      );
      expect(_pts(d, 'thesis'), closeTo(1.2, 1e-9));
    });
    test('missing feedback does not lower the average', () {
      AppData q1(ThesisReview r) => _seed.copyWith(thesis: _seed.thesis.copyWith(reviews: {1: r}));
      expect(_pts(q1(const ThesisReview(own: 8, tutor: 9, professor: 7)), 'thesis'), closeTo(1.2, 1e-9));
      expect(_pts(q1(const ThesisReview(own: 8)), 'thesis'), closeTo(1.2, 1e-9));
    });
    test('not defended keeps the reviews', () {
      expect(_pts(_bothPassed(average: 8), 'thesis'), closeTo(4.8, 1e-9));
    });
    test('defence grade', () {
      const day = Day(2027, 11, 20);
      expect(_pts(_bothPassed(defence: day, grade: 17.1), 'thesis'), 6);
      expect(_pts(_bothPassed(defence: day, grade: 17), 'thesis'), 4.5);
      expect(_pts(_bothPassed(defence: day, grade: 9.4), 'thesis'), 0);
      expect(_pts(_bothPassed(defence: day, grade: 15, average: 9), 'thesis'), closeTo(5.4, 1e-9));
    });
    test('a 2028 defence neither counts nor hurts', () {
      expect(_pts(_bothPassed(defence: const Day(2028, 1, 10), grade: 18, average: 8), 'thesis'), closeTo(4.8, 1e-9));
    });
    test('phase follows the dates', () {
      expect(thesisPhase(_seed, const Day(2027, 2, 28)), ThesisPhase.tcc1);
      expect(thesisPhase(_seed, const Day(2027, 3, 1)), ThesisPhase.tcc2);
    });
  });

  group('weight', () {
    double f(double kg) {
      final d = _seed.copyWith(startKg: 120, weighIns: [WeighIn(id: 'w', day: _day, kg: kg)]);
      return goalFraction(d, d.goal('weight'));
    }

    test('kilos lost over 40, between 0 and 1', () {
      expect(f(100), 0.5);
      expect(f(125), 0);
      expect(f(70), 1);
    });
    test('the latest weigh-in is chosen by day', () {
      final d = _seed.copyWith(startKg: 120, weighIns: [
        const WeighIn(id: 'b', day: Day(2027, 5, 1), kg: 110),
        const WeighIn(id: 'a', day: Day(2027, 2, 1), kg: 118),
      ]);
      expect(goalFraction(d, d.goal('weight')), 0.25);
    });
  });

  test('habits count days out of 365', () {
    final d = _seed.copyWith(habits: {
      'bible': {for (var i = 0; i < 73; i++) const Day(2027, 1, 1).addDays(i)},
    });
    expect(goalFraction(d, d.goal('bible')), closeTo(0.2, 1e-9));
  });
  test('quarter scores are worth a quarter each', () {
    final d = _seed.copyWith(quarterScores: {'communication': {1: 70, 2: 50}});
    expect(goalFraction(d, d.goal('communication')), closeTo(0.3, 1e-9));
  });
  test('english moves in level steps from the starting level', () {
    final d = _seed.copyWith(
      englishStart: EnglishLevel.a1,
      englishReviews: {
        1: const EnglishReview(level: EnglishLevel.a2, using: true),
        2: const EnglishReview(level: EnglishLevel.b1, using: true),
      },
    );
    expect(goalFraction(d, d.goal('english')), closeTo(2 / 3, 1e-9));
    expect(goalFraction(_seed, _seed.goal('english')), 0);
  });
  test('job counts from a 2027 start date', () {
    AppData job(Day? started, [InterviewStatus s = InterviewStatus.accepted]) => _seed.copyWith(
        interviews: [Interview(id: 'i', company: 'BAI', day: _day, status: s, startedOn: started)]);
    expect(_pts(job(_day), 'job'), 12);
    expect(_pts(job(null), 'job'), 0);
    expect(_pts(job(const Day(2028, 1, 3)), 'job'), 0);
    expect(_pts(job(_day, InterviewStatus.rejected), 'job'), 0);
  });
  test('books', () {
    AppData b(int read, int total) => _seed.copyWith(books: {'book1': BookProgress(read: read, total: total)});
    expect(goalFraction(b(150, 300), _seed.goal('book1')), 0.5);
    expect(goalFraction(b(0, 0), _seed.goal('book1')), 0);
  });
  test('a month counts once, with 5 km and a photo', () {
    final d = _seed.copyWith(races: [
      const Race(id: '1', name: 'A', day: Day(2027, 3, 1), km: 5, photo: 'a'),
      const Race(id: '2', name: 'B', day: Day(2027, 3, 9), km: 10, photo: 'b'),
      const Race(id: '3', name: 'C', day: Day(2027, 4, 9), km: 5),
      const Race(id: '4', name: 'D', day: Day(2027, 5, 9), km: 3, photo: 'd'),
    ]);
    expect(goalFraction(d, d.goal('monthly_race')), closeTo(1 / 12, 1e-9));
  });
  test('photo goals', () {
    expect(_pts(_seed, 'angotic'), 0);
    expect(_pts(_seed.copyWith(completions: {'angotic': const Completion(day: _day, photo: 'p')}), 'angotic'), 0.5);
  });
  test('a complete year is exactly 100%', () {
    expect(totalPercent(completeYear()), closeTo(100, 1e-9));
    expect(totalPercent(_seed), 0);
  });
  test('areas add up to the total', () {
    final d = _bothPassed(average: 8);
    expect(Area.values.fold(0.0, (s, a) => s + areaPercent(d, a)), closeTo(totalPercent(d), 1e-9));
  });
  test('closes after 15 January 2028', () {
    expect(isClosed(const Day(2028, 1, 15)), isFalse);
    expect(isClosed(const Day(2028, 1, 16)), isTrue);
  });
}
