import 'package:flutter_test/flutter_test.dart';
import 'package:minha_app/domain/day.dart';
import 'package:minha_app/domain/models.dart';
import 'package:minha_app/domain/progress.dart';

import 'helpers.dart';

void main() {
  testWidgets('a year lived through the app ends at 100%', (t) async {
    final a = await pumpApp(t, today: const Day(2027, 12, 31));
    final s = a.store;
    for (final g in s.data.goals) {
      switch (g.kind) {
        case GoalKind.course:
          s
            ..setGrade(g.id, ExamStage.exam, 8)
            ..setGrade(g.id, ExamStage.resit, 12)
            ..addExamPhoto(g.id, '${g.id}.jpg');
        case GoalKind.thesis:
          break; // Locked until both courses are passed.
        case GoalKind.weight:
          for (var m = 1; m <= 10; m++) {
            s.saveWeighIn(WeighIn(id: 'w$m', day: Day.lastOfMonth(2027, m), kg: 120.0 - 4 * m));
          }
        case GoalKind.english:
          s.setEnglishReview(4, const EnglishReview(level: EnglishLevel.b2, using: true));
        case GoalKind.quarterly:
          for (var q = 1; q <= 4; q++) {
            s.setQuarterScore(g.id, q, 100);
          }
        case GoalKind.habit:
          for (var i = 0; i < 365; i++) {
            s.toggleHabit(g.id, const Day(2027, 1, 1).addDays(i));
          }
        case GoalKind.job:
          s.saveInterview(const Interview(
            id: 'i',
            company: 'BAI',
            day: Day(2027, 4, 14),
            status: InterviewStatus.accepted,
            startedOn: Day(2027, 5, 3),
          ));
        case GoalKind.percent:
          s.setPercent(g.id, 100);
        case GoalKind.book:
          s.setBook(g.id, const BookProgress(read: 200, total: 200));
        case GoalKind.monthlyRace:
          for (var m = 1; m <= 12; m++) {
            s.saveRace(Race(id: 'r$m', name: 'Prova', day: Day(2027, m, 7), km: 5, photo: 'r$m.jpg'));
          }
        case GoalKind.photo:
          s.complete(g.id, const Day(2027, 12, 31), '${g.id}.jpg');
      }
    }
    s.setDefence(defence: const Day(2027, 11, 20), grade: 18);
    await t.pumpAndSettle();
    await tapText(t, 'Mais');
    await tapText(t, 'Balanço');
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Realizaste 100% do que prometeste para 2027.'), findsOneWidget);
  });
}
